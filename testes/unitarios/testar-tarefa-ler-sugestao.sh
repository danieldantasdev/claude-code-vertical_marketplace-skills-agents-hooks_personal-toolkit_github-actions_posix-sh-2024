#!/bin/sh
# Testes do comando tarefa-ler-sugestao, com um gh falso que devolve a tarefa do caso.
# Uso: sh testes/unitarios/testar-tarefa-ler-sugestao.sh
set -u
raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/tarefa-ler-sugestao"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
mkdir "$tmp/bin"
cat >"$tmp/bin/gh" <<'GH'
#!/bin/sh
printf '%s\n' "$*" >>"$REGISTRO"
echo "hint: use gh event listen" >&2
[ -s "$RESPOSTA" ] || exit 1
cat "$RESPOSTA"
GH
chmod +x "$tmp/bin/gh"
PATH="$tmp/bin:$PATH" REGISTRO="$tmp/registro" RESPOSTA="$tmp/resposta"
export PATH REGISTRO RESPOSTA

# modelo, esforço e descritivo do caso; campo vazio não entra na resposta
tarefa() {
  jq -n --arg m "$1" --arg e "$2" --arg b "$3" '{body: $b, issue_field_values: ([["Prioridade", "Alta"], ["Modelo sugerido", $m], ["Esforço", "Alto"], ["Esforço de raciocínio", $e]] | map(select(.[1] != "") | {issue_field_name: .[0], single_select_option: {name: .[1]}}))}' >"$RESPOSTA"
}
ler() { s=0; o=$(sh "$cmd" --issue "${1:-7}" 2>/dev/null) || s=$?; printf '%s|%s' "$o" "$s"; }

for par in Baixo:low Médio:medium Alto:high Extra:xhigh Máximo:max; do
  tarefa Fable "${par%%:*}" ""
  confere "$(ler)" "fable ${par#*:}|0" "esforço ${par%%:*}"
done
for modelo in Opus Sonnet Haiku; do
  tarefa "$modelo" Médio ""
  confere "$(ler)" "$(printf '%s' "$modelo" | tr '[:upper:]' '[:lower:]') medium|0" "modelo $modelo"
done
linha='**Modelo sugerido:** Sonnet, esforço de raciocínio médio. Motivo: erro de causa conhecida, com esforço alto.'
tarefa Opus Alto "$linha"
confere "$(ler)" "opus high|0" "o campo vale mais que o descritivo"
tarefa "" "" "$linha

## Objetivo"
confere "$(ler)" "sonnet medium|0" "sem o campo, vale a linha do descritivo"
tarefa "" "" "## Objetivo
Usar o Opus com esforço alto."
confere "$(ler)" "- -|3" "sem campo e sem a linha, não inventa sugestão do texto"
tarefa Opus "" ""
confere "$(ler)" "opus -|3" "só o modelo: a outra parte sai como -"
tarefa Outro Médio ""
confere "$(ler)" "- medium|3" "modelo que a conta não tem sai como -"
printf '{"body":null}\n' >"$RESPOSTA"
confere "$(ler)" "- -|3" "tarefa sem descritivo e sem campos"
: >"$RESPOSTA"
confere "$(ler)" "|1" "tarefa que não se consegue ler: erro, nunca sugestão vazia"
tarefa Opus Médio ""
: >"$REGISTRO"
ler https://github.com/dono/repo/issues/12 >/dev/null
confere "$(cat "$REGISTRO")" "api repos/dono/repo/issues/12" "a URL diz o repositório e o número"
confere "$(ler abc)" "|1" "número inválido"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
