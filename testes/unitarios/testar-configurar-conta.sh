#!/bin/sh
# Testes do configurar-conta.sh, com um gh simulado no PATH: cria os campos que faltam, com as opções na
# ordem, e não recria nem mexe nas opções dos que já existem.
# Uso: sh testes/unitarios/testar-configurar-conta.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/conta/configurar-conta.sh"
command -v jq >/dev/null 2>&1 || { echo "aviso: jq não encontrado; teste pulado"; exit 0; }
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado "%s", obtido "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

cat >"$falso/gh" <<'GH'
#!/bin/sh
d=$(dirname "$0")
case "$*" in
  *"{viewer{id issueTypes"*) cat "$d/conta.json" ;;
  *) printf '%s\n' "$*" >>"$d/chamadas" ;;
esac
GH
chmod +x "$falso/gh"
PATH="$falso:$PATH"
export PATH
conta() { printf '{"data":{"viewer":{"id":"U_1","issueTypes":{"nodes":[]},"issueFields":{"nodes":[%s]}}}}\n' "$1" >"$falso/conta.json"; rm -f "$falso/chamadas"; }
chamada() { grep "$1" "$falso/chamadas" | grep -F "name:\"$2\",description"; }
opcoes() { chamada createIssueField "$1" | grep -o '{name:"[^"]*"' | sed 's/{name:"//; s/"//' | tr '\n' ' '; }

conta ''
sh "$cmd" >/dev/null 2>&1
confere "$?" 0 "conta vazia: sai com 0"
confere "$(opcoes "Modelo sugerido")" "Fable Opus Sonnet Haiku " "cria o Modelo sugerido só com as famílias, sem versão"
confere "$(opcoes "Esforço de raciocínio")" "Máximo Extra Alto Médio Baixo " "cria o Esforço de raciocínio com os cinco níveis"
confere "$(opcoes "Esforço")" "Alto Médio Baixo " "o Esforço, que mede o tamanho, continua com três"
confere "$(grep createIssueField "$falso/chamadas" | grep -vc 'visibility:ALL')" 0 "todo campo nasce com visibilidade pública"
longas=$(sed -n 's/.*IssueField(.*,description:"\([^"]*\)".*/\1/p' "$falso/chamadas" | jq -Rr 'select(length > 100)')
confere "$(grep -c 'IssueField(.*,description:"' "$falso/chamadas") $longas" "7 " "a descrição de cada campo cabe no limite de 100 caracteres do GitHub"

conta '{"id":"F_m","name":"Modelo sugerido"},{"id":"F_r","name":"Esforço de raciocínio"}'
sh "$cmd" >/dev/null 2>&1
confere "$(chamada createIssueField "Modelo sugerido")$(chamada createIssueField "Esforço de raciocínio")" "" "campo que já existe não é criado de novo"
confere "$(chamada updateIssueField "Modelo sugerido" | grep -c 'options:')" 0 "nem tem as opções trocadas"
confere "$(grep updateIssueField "$falso/chamadas" | grep -vc 'visibility:ALL')" 0 "campo que já existe também fica com visibilidade pública"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
