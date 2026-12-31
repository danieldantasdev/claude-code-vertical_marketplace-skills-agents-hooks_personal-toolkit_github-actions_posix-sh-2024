#!/bin/sh
# Testes do bloco da skill github-mesclar-pr que diz se o PR é o último da milestone: extrai o bloco
# do SKILL.md e o roda com um gh de mentira. Errar para o lado do "é o último" publica a versão antes da hora.
# Uso: sh testes/unitarios/testar-ultimo-pr-da-milestone.sh
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
skill="$raiz/codigos-fontes/plugins/base/skills/github-mesclar-pr/SKILL.md"
command -v jq >/dev/null 2>&1 || { echo "aviso: jq não encontrado; teste pulado"; exit 0; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0

# o primeiro bloco sh do passo que fecha a versão
sed -n '/^[0-9]*\. \*\*Fechar a versão no último PR/,/^## /p' "$skill" |
  awk '/^ *```sh$/ { dentro = 1; next } /^ *```$/ { if (dentro) exit } dentro' >"$tmp/bloco.sh"
grep -q 'closingIssuesReferences' "$tmp/bloco.sh" || { echo "FALHA bloco do último PR não encontrado na skill"; exit 1; }

mkdir "$tmp/bin"
cat >"$tmp/bin/gh" <<'FIM'
#!/bin/sh
# aplica o --jq de verdade sobre a resposta simulada
filtro=""; chamada="$*"
while [ $# -gt 0 ]; do [ "$1" = --jq ] && filtro=$2; shift; done
case $FALHA:$chamada in "fecha:pr view"* | "abertas:api "*"repos/dono/repo/issues"*) echo "gh simulado: falhou" >&2; exit 1 ;; esac
case $chamada in
  "pr view 9 "*) cat "$RESPOSTAS/fecha" ;;
  "api repos/dono/repo/pulls/9 "*) printf '{"milestone":{"number":5}}' ;;
  "api repos/dono/repo/issues?milestone=5&state=open&per_page=100 "*) cat "$RESPOSTAS/abertas" ;;
  "api --paginate repos/dono/repo/issues?milestone=5&state=open&per_page=100 "*) cat "$RESPOSTAS/abertas" "$RESPOSTAS/segunda" ;;
  *) echo "gh simulado: chamada inesperada: $chamada" >&2; exit 1 ;;
esac | jq -r "$filtro"
# a primeira página já saiu quando a segunda falha
case $FALHA:$chamada in "segunda:api --paginate "*) exit 1 ;; esac
FIM
chmod +x "$tmp/bin/gh"

# caso ESPERADO FECHA ABERTAS FALHA DESCRIÇÃO [SEGUNDA], com as tarefas da segunda página em SEGUNDA (o PR 9 também está na lista da milestone, como na API)
caso() {
  printf '%s ' "$2" | jq -Rc '{closingIssuesReferences: [splits(" +") | select(. != "") | {number: tonumber}]}' >"$tmp/fecha"
  printf '%s ' "$3" | jq -Rc '[splits(" +") | select(. != "") | {number: tonumber}] + [{number: 9, pull_request: {}}]' >"$tmp/abertas"
  printf '%s ' "${6:-}" | jq -Rc '[splits(" +") | select(. != "") | {number: tonumber}]' >"$tmp/segunda"
  FALHA=$4
  RESPOSTAS=$tmp
  export FALHA RESPOSTAS
  saida=$(PATH="$tmp/bin:$PATH" pr=9 dono_repo=dono/repo sh "$tmp/bloco.sh" 2>/dev/null) || saida="saiu com erro"
  case $saida in "$1"*) printf 'ok    %s\n' "$5" ;;
    *) printf 'FALHA %s: %s\n' "$5" "$saida"; falhas=$((falhas + 1)) ;; esac
}

sim="é o último PR"; nao="não é o último PR"
caso "$sim" "12" "12" "" "fecha a única tarefa aberta"
caso "$sim" "12 3" "3 12" "" "a última sub-issue fecha também a issue-mãe"
caso "$nao" "" "3" "" "PR da spec: a issue-mãe é a única aberta e ele não a fecha"
caso "$nao" "12" "3 12" "" "falta fechar a issue-mãe"
caso "$nao" "12" "12 13" "" "há outra tarefa aberta"
caso "$nao" "1" "12" "" "o número parecido não conta (1 e 12)"
caso "$nao" "40" "" "" "a tarefa que ele fecha é de outra milestone"
caso "$nao" "12" "12" "" "há outra tarefa aberta na segunda página" "13"
caso "$sim" "12 13" "12" "" "fecha também a tarefa da segunda página" "13"
caso "$nao" "12" "12" abertas "a lista de tarefas não respondeu"
caso "$nao" "12" "12" segunda "a segunda página de tarefas não respondeu"
caso "$nao" "12" "12" fecha "a lista do que o PR fecha não respondeu"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
