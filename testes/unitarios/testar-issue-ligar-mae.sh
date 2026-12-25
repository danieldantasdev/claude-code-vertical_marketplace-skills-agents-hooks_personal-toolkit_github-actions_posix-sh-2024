#!/bin/sh
# Testes do comando issue-ligar-mae, com um gh falso que guarda o estado: a ligação só aparece depois do
# POST, e o corpo da issue-mãe só muda depois do PATCH.
# Uso: sh testes/unitarios/testar-issue-ligar-mae.sh
set -u
raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/issue-ligar-mae"
command -v jq >/dev/null 2>&1 || { echo "aviso: jq não encontrado; teste pulado"; exit 0; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"
  else printf 'FALHA %s\n  esperado: %s\n  obtido:   %s\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
mkdir "$tmp/bin"
cat >"$tmp/bin/gh" <<'GH'
#!/bin/sh
echo "hint: use gh event listen" >&2
chamada="$*"
case $chamada in *" repos/$REPO/"*) ;; *) printf 'outro repositório: %s\n' "$chamada" >>"$E/inesperadas"; exit 1 ;; esac
if [ -n "$FALHA" ]; then case $chamada in *"$FALHA"*) echo "gh: Forbidden (HTTP 403)" >&2; exit 1 ;; esac; fi
[ "$1" = --paginate ] && shift
pai=null; [ -s "$E/pai" ] && pai="\"https://api.github.com/repos/dono/repo/issues/$(cat "$E/pai")\""
case $chamada in
  "api --paginate repos/"*"/issues?state=open&per_page=100") cat "$E/abertas" ;;
  "api --paginate repos/"*"/pulls?state=open&per_page=100") cat "$E/prs" ;;
  "api repos/"*"/issues/40") printf '{"id":4000,"parent_issue_url":%s}\n' "$pai" ;;
  "api repos/"*"/issues/12") if [ -e "$E/nulo" ]; then echo '{"state":"open","body":null}'; else jq -Rs --arg s "$ESTADO" '{state: $s, body: .}' "$E/corpo"; fi ;;
  "api -X POST repos/"*"/issues/12/sub_issues -F sub_issue_id=4000") [ -n "$IGNORA" ] || printf 12 >"$E/pai" ;;
  "api -X PATCH repos/"*"/issues/12 -F body=@"*) [ -n "$IGNORA_LISTA" ] || { cat "${chamada##*body=@}" >"$E/corpo"; rm -f "$E/nulo"; }; echo x >>"$E/gravou" ;;
  *) printf 'inesperada: %s\n' "$chamada" >>"$E/inesperadas"; exit 1 ;;
esac
GH
chmod +x "$tmp/bin/gh"
PATH="$tmp/bin:$PATH" E=$tmp FALHA="" ESTADO=open IGNORA="" IGNORA_LISTA="" REPO="{owner}/{repo}"
export REPO PATH E FALHA ESTADO IGNORA IGNORA_LISTA
rodar() { s=0; o=$(sh "$cmd" "$@" 2>"$tmp/erro") || s=$?; printf '%s|%s' "$o" "$s"; }

mae='{"number":12,"title":"feature: entrega","milestone":{"title":"v2"},"sub_issues_summary":{"total":2}}'
nada="nenhuma issue-mãe aberta|0"
lista() { printf '%s' "$2" >"$tmp/abertas"; confere "$(rodar --listar)" "$1" "$3"; }
lista "#12 feature: entrega (v2)|0" "[$mae,{\"number\":13,\"title\":\"filha\",\"sub_issues_summary\":{\"total\":0}}]" "só a issue com sub-issues é issue-mãe"
lista "#12 feature: entrega (v2)
#16 outra (sem milestone)|0" "[$mae][{\"number\":16,\"title\":\"outra\",\"milestone\":null,\"sub_issues_summary\":{\"total\":1}}]" "duas páginas de resposta"
lista "$nada" "[]" "repositório sem tarefa aberta"
lista "$nada" '[{"number":17,"title":"PR","pull_request":{},"sub_issues_summary":{"total":2}}]' "PR não é issue-mãe"
FALHA="issues?state"; lista "|1" "[$mae]" "consulta que falha não vira \"nenhuma\""; FALHA=""

echo '[]' >"$tmp/prs"
prepara() { cat >"$tmp/corpo"; rm -f "$tmp/pai" "$tmp/gravou" "$tmp/nulo"; }
ligada="#40 ligada à issue-mãe #12|0"
# liga CORPO_ESPERADO DESCRIÇÃO (o corpo atual da issue-mãe vem da entrada)
liga() {
  prepara
  confere "$(rodar --issue 40 --mae 12) pai=$(cat "$tmp/pai" 2>/dev/null)" "$ligada pai=12" "$2: ligada"
  printf '%s\n' "$1" >"$tmp/esperado"
  if cmp -s "$tmp/corpo" "$tmp/esperado"; then printf 'ok    %s\n' "$2"
  else printf 'FALHA %s\n' "$2"; diff "$tmp/esperado" "$tmp/corpo"; falhas=$((falhas + 1)); fi
}
liga '**Modelo sugerido:** Opus

## O que fazer
- [x] #13
- [ ] #14
- [ ] #40

## Critério de pronto
- [ ] tudo fechado' "o item entra no fim da lista, e o resto não muda" <<'FIM'
**Modelo sugerido:** Opus

## O que fazer
- [x] #13
- [ ] #14

## Critério de pronto
- [ ] tudo fechado
FIM
liga '## O que fazer
- [ ] #400
- [ ] #40' "número parecido não conta (40 e 400)" <<'FIM'
## O que fazer
- [ ] #400
FIM
liga '## O que fazer
- [ ] #14
  depende da #13
  - [ ] parte
- [ ] #40

fim' "item com continuação e item aninhado não são partidos" <<'FIM'
## O que fazer
- [ ] #14
  depende da #13
  - [ ] parte

fim
FIM
liga '## O que fazer
- [ ] #14
  depende da #13
- [ ] #40' "continuação no último item" <<'FIM'
## O que fazer
- [ ] #14
  depende da #13
FIM
liga '## O que fazer
- [ ] #13
- [ ] #40

## Critério de pronto
- [ ] #40 fechada' "o número em outra seção não conta" <<'FIM'
## O que fazer
- [ ] #13

## Critério de pronto
- [ ] #40 fechada
FIM
liga '## O que fazer
* [ ] #13
- [ ] #40

fim' "lista com asterisco" <<'FIM'
## O que fazer
* [ ] #13

fim
FIM
liga '## O que fazer
* [x] #40' "item com asterisco que já está na lista" <<'FIM'
## O que fazer
* [x] #40
FIM
liga '## O que fazer
Depois da #40.

- [ ] #40

## Critério de pronto
fim' "seção só com texto" <<'FIM'
## O que fazer
Depois da #40.

## Critério de pronto
fim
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
printf '## O que fazer\r\n- [ ] #13\r\n' >"$tmp/crlf"
liga '## O que fazer
- [ ] #13
- [ ] #40' "corpo com CRLF" <"$tmp/crlf"
prepara </dev/null; : >"$tmp/nulo"
confere "$(rodar --issue 40 --mae 12) $(cat "$tmp/corpo")" "$ligada ## O que fazer
- [ ] #40" "issue-mãe sem corpo"

comum() { printf '## O que fazer\n- [ ] #13\n' | prepara; }
comum; rodar --issue 40 --mae 12 >/dev/null
REPO=dono/repo
confere "$(rodar --issue https://github.com/dono/repo/issues/40 --mae 12) $(grep -c '#40' "$tmp/corpo") $(wc -l <"$tmp/gravou" | tr -d ' ')" "$ligada 1 1" "rodar de novo, pela URL, não repete nem grava"
REPO="{owner}/{repo}"

# falha DESCRIÇÃO TRECHO_DO_ERRO (o estado já está preparado): sai com 1, sem dizer que ligou
falha() {
  confere "$(rodar --issue 40 --mae 12)" "|1" "$1"
  grep -qF "$2" "$tmp/erro" || { printf 'FALHA %s: a mensagem não diz "%s"\n' "$1" "$2"; falhas=$((falhas + 1)); }
}
comum; FALHA="-X POST"; falha "ligação que falha" "issue-mãe #12; rode de novo (Forbidden (HTTP 403))"
confere "$(grep -c '#40' "$tmp/corpo")" "0" "sem a ligação, o item não entra na lista"
comum; FALHA="-X PATCH"; falha "gravação da lista que falha" "rode de novo"; FALHA=""
confere "$(rodar --issue 40 --mae 12) $(grep -c '#40' "$tmp/corpo")" "$ligada 1" "rodar de novo completa o que faltou"
comum; FALHA="issues/12"; falha "issue-mãe que não se consegue ler" "não consegui ler a issue-mãe"
comum; FALHA="issues/40"; falha "tarefa que não se consegue ler" "não consegui ler a tarefa"; FALHA=""
comum; IGNORA=1; falha "ligação aceita que não aparece" "não mostra"; IGNORA=""
comum; IGNORA_LISTA=1; falha "lista aceita que não aparece" "não aparece na lista"; IGNORA_LISTA=""
comum; ESTADO=closed; falha "issue-mãe fechada" "não está aberta"; ESTADO=open
comum; printf 9 >"$tmp/pai"; falha "tarefa que já tem outra issue-mãe" "já é sub-issue da #9"
confere "$(rodar --issue 12 --mae 12)" "|1" "a issue não é mãe dela mesma"
confere "$(rodar --issue 40)" "|1" "falta a --mae"
for errado in "" abc 4x https://github.com/dono/repo/pull/40; do
  confere "$(rodar --issue "$errado" --mae 12) $(grep -c 'precisa do número' "$tmp/erro")" "|1 1" "--issue inválido: '$errado'"
done
confere "$(rodar --listar --issue 40)" "|1" "--listar não aceita outra opção"

# avisa ESPERADO CORPO_DO_PR DESCRIÇÃO
avisa() {
  comum; jq -n --arg b "$2" '[{number: 50, body: $b}, {number: 51, body: null}]' >"$tmp/prs"
  confere "$(rodar --issue 40 --mae 12) $(grep -c 'aviso: PR aberto.*#50' "$tmp/erro")" "$ligada $1" "$3"
}
avisa 1 "Closes #40
Closes #12" "PR aberto que fecharia a issue-mãe é avisado"
avisa 1 "Fixes: #12" "a outra palavra que o GitHub aceita, com dois-pontos"
avisa 1 "resolved #12" "a terceira palavra que o GitHub aceita"
avisa 0 "Closes #123" "PR que fecha número parecido não é avisado (12 e 123)"
avisa 0 "Refs #12" "PR que só cita a issue-mãe não é avisado"
FALHA="pulls?"; comum; rodar --issue 40 --mae 12 >/dev/null
confere "$(grep -c 'não consegui ver se algum PR' "$tmp/erro")" "1" "PRs que não foram lidos são avisados"; FALHA=""
confere "$(cat "$tmp/inesperadas" 2>/dev/null)" "" "nenhuma chamada inesperada ao GitHub"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
