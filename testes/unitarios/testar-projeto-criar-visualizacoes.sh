#!/bin/sh
# Testes do comando projeto-criar-visualizacoes, com um gh simulado no PATH: as colunas dos campos de
# issue da conta que faltam no Project e a ordem das colunas da Tabela.
# Uso: sh testes/unitarios/testar-projeto-criar-visualizacoes.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/projeto-criar-visualizacoes"
command -v jq >/dev/null 2>&1 || { echo "aviso: jq não encontrado; teste pulado"; exit 0; }
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado "%s", obtido "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# gh simulado: o Project guarda as colunas em colunas.json, e adicionar um campo o acrescenta lá.
# GH_FALHA=conta recusa a leitura dos campos da conta; GH_FALHA=C_mod recusa adicionar esse campo;
# GH_FALHA=primeira recusa só a primeira tentativa. Sem --limit, a lista traz no máximo 30 colunas, como o gh.
cat >"$falso/gh" <<'GH'
#!/bin/sh
d=$(dirname "$0")
case "$*" in
  "project field-list "*"--limit 100"*) cat "$d/colunas.json" ;;
  "project field-list "*) jq '.fields |= .[:30]' "$d/colunas.json" ;;
  "api graphql --input -") cat >>"$d/visualizacoes" ;;
  "api graphql "*createProjectV2IssueField*)
    id=${4#*issueFieldId:\"}; id=${id%%\"*}
    [ "${GH_FALHA:-}" != "$id" ] || exit 1
    if [ "${GH_FALHA:-}" = primeira ] && [ ! -f "$d/tentou" ]; then : >"$d/tentou"; exit 1; fi
    printf '%s\n' "$id" >>"$d/adicionados"
    jq --arg i "$id" --slurpfile c "$d/conta.json" \
      '.fields += [$c[0].data.viewer.issueFields.nodes[] | select(.id == $i) | {id: ("P" + .id), name}]' "$d/colunas.json" >"$d/t" && mv "$d/t" "$d/colunas.json" ;;
  "api graphql "*"viewer{issueFields"*) [ "${GH_FALHA:-}" != conta ] || exit 1; cat "$d/conta.json" ;;
  "api graphql "*"projectV2(number:8)"*) printf '%s\n' '{"id":"PVT_8","views":{"nodes":[{"id":"V1","name":"Tabela","layout":"TABLE_LAYOUT"},{"id":"V2","name":"Quadro","layout":"BOARD_LAYOUT"},{"id":"V3","name":"Linha do tempo","layout":"ROADMAP_LAYOUT"}]}}' ;;
  *) printf 'chamada inesperada: %s\n' "$*" >&2; exit 1 ;;
esac
GH
printf '#!/bin/sh\nexit 0\n' >"$falso/sleep"
chmod +x "$falso/gh" "$falso/sleep"
PATH="$falso:$PATH"
export PATH

printf '%s\n' '{"data":{"viewer":{"issueFields":{"nodes":[{"id":"C_esf","name":"Esforço"},{"id":"C_mod","name":"Modelo sugerido"},{"id":"C_rac","name":"Esforço de raciocínio"},{}]}}}}' >"$falso/conta.json"
prepara() {
  rm -f "$falso/adicionados" "$falso/visualizacoes" "$falso/tentou"
  printf '%s\n' '{"fields":[{"id":"P1","name":"Title"},{"id":"PC_esf","name":"Esforço"},{"id":"P9","name":"Labels"}]}' >"$falso/colunas.json"
  GH_FALHA=""; export GH_FALHA
}
rodar() { sh "$cmd" --projeto 8 --dono dono >"$falso/saida" 2>"$falso/avisos"; codigo=$?; }
adicionados() { [ ! -f "$falso/adicionados" ] || tr '\n' ' ' <"$falso/adicionados"; }
tabela() { jq -rs '[.[] | select(.variables.v == "V1")][0].variables.c | join(" ")' "$falso/visualizacoes"; }

prepara; rodar
confere "$codigo $(adicionados)" "0 C_mod C_rac " "Project antigo ganha só as colunas que faltam"
confere "$(tabela)" "P1 PC_esf PC_mod PC_rac P9" "a Tabela mostra as colunas novas, logo depois do Esforço"
rm -f "$falso/adicionados" "$falso/visualizacoes"; rodar
confere "$codigo $(adicionados)" "0 " "rodar de novo não adiciona nada"
confere "$(tabela)" "P1 PC_esf PC_mod PC_rac P9" "rodar de novo mantém a Tabela"

prepara; GH_FALHA=C_mod; rodar
confere "$codigo $(adicionados)" "0 C_rac " "uma coluna recusada não impede a outra"
confere "$(cat "$falso/avisos")" "aviso: não consegui adicionar o campo de issue Modelo sugerido ao Project" "a recusada vira aviso com o nome do campo"
confere "$(tabela)" "P1 PC_esf PC_rac P9" "a Tabela sai sem a coluna recusada"

prepara; GH_FALHA=primeira; rodar
confere "$(adicionados)$(cat "$falso/avisos")" "C_mod C_rac " "recusa passageira: tenta de novo e adiciona, sem aviso"

prepara
jq '.fields = [range(30) | {id: "X\(.)", name: "Extra \(.)"}] + .fields + [{id: "PC_mod", name: "Modelo sugerido"}]' "$falso/colunas.json" >"$falso/t" && mv "$falso/t" "$falso/colunas.json"
rodar
confere "$(adicionados)" "C_rac " "Project com mais de 30 colunas: enxerga as que já tem"
confere "$(tabela)" "P1 PC_esf PC_mod PC_rac P9" "e a Tabela sai completa"

prepara; GH_FALHA=conta; rodar
confere "$codigo $(adicionados)" "0 " "sem ler a conta, não adiciona nada"
confere "$(cat "$falso/avisos")" "aviso: não consegui ler os campos de issue da conta" "e avisa"
confere "$(tabela)" "P1 PC_esf P9" "a Tabela ainda é ajustada"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
