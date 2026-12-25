#!/bin/sh
# Testes dos dois blocos da skill github-criar-tarefa que procuram a issue-mãe aberta e ligam a ela a
# tarefa nova: extrai cada bloco do SKILL.md e o roda com um gh de mentira.
# Uso: sh testes/unitarios/testar-ligar-tarefa-a-mae.sh
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
skill="$raiz/codigos-fontes/plugins/base/skills/github-criar-tarefa/SKILL.md"
command -v jq >/dev/null 2>&1 || { echo "aviso: jq não encontrado; teste pulado"; exit 0; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0

# bloco NOME: o primeiro bloco sh do passo que começa com esse nome
bloco() {
  awk -v nome="**$1**" '
    /^[0-9]+\. / { passo = index($0, nome) > 0 }
    passo && /^ *```sh$/ { dentro = 1; next }
    dentro && /^ *```$/ { exit }
    dentro { sub(/^   /, ""); print }' "$skill"
}
bloco "Procurar a issue-mãe" >"$tmp/procurar.sh"
bloco "Ligar à issue-mãe" >"$tmp/ligar.sh"
grep -q 'parent_issue_url' "$tmp/procurar.sh" || { echo "FALHA bloco que procura a issue-mãe não encontrado na skill"; exit 1; }
grep -q 'sub_issue_id' "$tmp/ligar.sh" || { echo "FALHA bloco que liga à issue-mãe não encontrado na skill"; exit 1; }

mkdir "$tmp/bin"
cat >"$tmp/bin/gh" <<'FIM'
#!/bin/sh
# aplica o --jq de verdade sobre a resposta simulada e anota o que foi gravado
filtro=.; chamada="$*"; arquivo=""
while [ $# -gt 0 ]; do
  [ "$1" = --jq ] && filtro=$2
  case $1 in body=@*) arquivo=${1#body=@} ;; esac
  shift
done
if [ -n "$FALHA" ]; then case $chamada in *"$FALHA"*) echo "gh simulado: falhou" >&2; exit 1 ;; esac; fi
case $chamada in
  "repo view "*) echo '{"nameWithOwner":"dono/repo"}' ;;
  "api repos/dono/repo/milestones?"*) echo '[{"number":4,"title":"v1.0.0 · Outra"},{"number":5,"title":"v1.1.0 · Tema"}]' ;;
  "api --paginate repos/dono/repo/issues?milestone=5&state=all&per_page=100 "*) cat "$RESPOSTAS/milestone" ;;
  "api repos/dono/repo/issues/16 "*) echo '{"number":16,"state":"open","title":"feature: outra"}' ;;
  "api repos/dono/repo/issues/40 "*) echo '{"id":4000}' ;;
  "api -X POST repos/dono/repo/issues/12/sub_issues -F sub_issue_id=4000"*) printf "ligada\n" >"$RESPOSTAS/ligada"; echo '{}' ;;
  "api -X PATCH repos/dono/repo/issues/12 "*) cat "$arquivo" >"$RESPOSTAS/gravado"; echo '{}' ;;
  "api repos/dono/repo/issues/12 "*) jq -Rs --arg s "$ESTADO" '{number: 12, state: $s, title: "feature: entrega", body: .}' "$RESPOSTAS/corpo" ;;
  "api repos/dono/repo/issues/40/parent "*) echo '{"number":12}' ;;
  *) echo "gh simulado: chamada inesperada: $chamada" >&2; exit 1 ;;
esac | jq -r "$filtro"
FIM
chmod +x "$tmp/bin/gh"
RESPOSTAS=$tmp; FALHA=""; ESTADO=open
export RESPOSTAS FALHA ESTADO
printf 'corpo\n' >"$tmp/corpo"

confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"
  else printf 'FALHA %s\n  esperado: %s\n  obtido:   %s\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# procura ESPERADO ISSUES DESCRIÇÃO
procura() {
  printf '%s' "$2" >"$tmp/milestone"
  saida=$(PATH="$tmp/bin:$PATH" milestone="v1.1.0 · Tema" sh "$tmp/procurar.sh" 2>/dev/null) || saida="saiu com erro: $saida"
  confere "$saida" "$1" "$3"
}
mae='{"number":12,"parent_issue_url":null,"sub_issues_summary":{"total":2}}'
filha='{"number":13,"parent_issue_url":"https://api.github.com/repos/dono/repo/issues/12","sub_issues_summary":{"total":0}}'
solta='{"number":14,"parent_issue_url":null,"sub_issues_summary":{"total":0}}'
de_fora='{"number":15,"parent_issue_url":"https://api.github.com/repos/dono/outro/issues/12","sub_issues_summary":{"total":0}}'
achou="#12 feature: entrega"
outra='{"number":16,"parent_issue_url":null,"sub_issues_summary":{"total":1}}'
nada="nenhuma issue-mãe aberta"; falhou="consulta falhou"
procura "$achou" "[$mae,$filha,$solta]" "a issue-mãe da milestone aparece uma vez só"
procura "$achou" "[$filha]" "a issue-mãe de outra milestone aparece pela sub-issue"
procura "$achou
#16 feature: outra" "[$outra,$mae]" "duas issues-mãe abertas aparecem as duas"
procura "$nada" "[$solta]" "tarefa sem ligação não é issue-mãe"
procura "$nada" "[]" "milestone vazia"
procura "$nada" "[$de_fora]" "a issue-mãe de outro repositório não é confundida com a de mesmo número"
procura "$nada" '[{"number":12,"pull_request":{},"sub_issues_summary":{"total":2}}]' "PR não é issue-mãe"
ESTADO=closed; procura "$nada" "[$mae,$filha]" "a issue-mãe fechada não aparece"; ESTADO=open
FALHA="issues?milestone"; procura "$falhou" "[$mae]" "consulta da milestone que falha não vira \"nenhuma\""
FALHA="milestones?"; procura "$falhou" "[$mae]" "consulta das milestones que falha não vira \"nenhuma\""
FALHA="issues/12 "; procura "$falhou" "[$mae]" "consulta da issue-mãe que falha não vira \"nenhuma\""
procura "$falhou" "[$mae,$outra]" "uma issue-mãe que não respondeu não some da lista"
FALHA=""

# liga ESPERADO DESCRIÇÃO (o corpo atual da issue-mãe vem da entrada)
liga() {
  cat >"$tmp/corpo"; rm -f "$tmp/gravado" "$tmp/ligada"
  saida=$(PATH="$tmp/bin:$PATH" repo=dono/repo mae=12 numero=40 sh "$tmp/ligar.sh" 2>/dev/null) || saida="saiu com erro"
  confere "$saida $(cat "$tmp/ligada" 2>/dev/null || printf solta)" "12 ligada" "$2: ligada como sub-issue"
  confere "$(cat "$tmp/gravado" 2>/dev/null || printf 'nada gravado')" "$1" "$2"
  printf '%s\n' "$1" >"$tmp/esperado"
  confere "$(wc -c <"$tmp/gravado")" "$(wc -c <"$tmp/esperado")" "$2: sem linha em branco a mais no fim"
}
liga '**Modelo sugerido:** Opus

## O que fazer
- [x] #13
- [ ] #14
- [ ] #40

## Critério de pronto
- [ ] tudo fechado' "o item entra no fim da lista, e o resto do corpo não muda" <<'FIM'
**Modelo sugerido:** Opus

## O que fazer
- [x] #13
- [ ] #14

## Critério de pronto
- [ ] tudo fechado
FIM
liga '## O que fazer
- [x] #40
- [ ] #14' "item que já está na lista não se repete" <<'FIM'
## O que fazer
- [x] #40
- [ ] #14
FIM
liga '## O que fazer
- [ ] #400
- [ ] #40' "número parecido não conta (40 e 400)" <<'FIM'
## O que fazer
- [ ] #400
FIM
liga '## O que fazer
- [ ] #40

## Critério de pronto
fim' "lista vazia" <<'FIM'
## O que fazer

## Critério de pronto
fim
FIM
liga '## Objetivo
antiga

## O que fazer
- [ ] #40' "corpo sem a seção" <<'FIM'
## Objetivo
antiga
FIM

printf '## O que fazer\n- [ ] #13\n' >"$tmp/corpo"; rm -f "$tmp/gravado"
FALHA="issues/12 --jq .body"; PATH="$tmp/bin:$PATH" repo=dono/repo mae=12 numero=40 sh "$tmp/ligar.sh" >/dev/null 2>&1 || true
confere "$(cat "$tmp/gravado" 2>/dev/null || printf 'nada gravado')" "nada gravado" "corpo que não foi lido não é gravado por cima"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
