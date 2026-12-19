#!/bin/sh
# Testes do comando milestone-conferir, com um gh simulado no PATH.
# Uso: sh testes/unitarios/testar-milestone-conferir.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/milestone-conferir"
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# gh simulado, só com a API REST:
#   #1 fechada por commit (PR com Closes), #2 fechada à mão (sem PR), #3 fechada à mão mas citada por PR mesclado,
#   #4 fechada à mão e citada só por PR não mesclado, #5 não planejada, #6 é um PR (fora da conferência)
cat >"$falso/gh" <<'GH'
#!/bin/sh
echo "$*" >>"$(dirname "$0")/chamadas"
case "$1 $2" in
  "repo view") echo dono/repo ;;
  "api repos/dono/repo/milestones?state=all&per_page=100")
    printf '%s\n' '[{"number":7,"title":"v2.7.0 · Tema"},{"number":8,"title":"v2.8.0 · Outro"}]' ;;
  "api repos/dono/repo/issues?milestone=7&state=closed&per_page=100")
    printf '%s\n' '[{"number":1,"title":"com PR","state_reason":"completed"},{"number":2,"title":"fechada à mão","state_reason":"completed"},{"number":3,"title":"citada por PR","state_reason":"completed"},{"number":4,"title":"PR aberto","state_reason":"completed"},{"number":5,"title":"cancelada","state_reason":"not_planned"},{"number":6,"title":"é um PR","state_reason":null,"pull_request":{}}]' ;;
  "api repos/dono/repo/issues?milestone=8&state=closed&per_page=100") echo '[]' ;;
  "api repos/dono/repo/issues/1/timeline?per_page=100") echo '[{"event":"closed","commit_id":"abc"}]' ;;
  "api repos/dono/repo/issues/2/timeline?per_page=100") echo '[{"event":"closed","commit_id":null}]' ;;
  "api repos/dono/repo/issues/3/timeline?per_page=100") echo '[{"event":"closed","commit_id":null},{"event":"cross-referenced","source":{"issue":{"pull_request":{"merged_at":"2026-12-18T10:00:00Z"}}}}]' ;;
  "api repos/dono/repo/issues/4/timeline?per_page=100") echo '[{"event":"closed","commit_id":null},{"event":"cross-referenced","source":{"issue":{"pull_request":{"merged_at":null}}}}]' ;;
  *) exit 1 ;;
esac
GH
chmod +x "$falso/gh"
PATH="$falso:$PATH"
export PATH

saida=$(sh "$cmd" --milestone "v2.7.0 · Tema" 2>/dev/null)
confere "$?" 1 "sai com 1 quando há tarefa fechada sem PR"
confere "$(printf '%s\n' "$saida" | tr '\n' '|')" "#2 fechada à mão|#4 PR aberto|" "lista só as tarefas sem PR (com PR, citada por PR mesclado, cancelada e PR ficam de fora)"

saida=$(sh "$cmd" --milestone v2.7.0 2>/dev/null)
confere "$(printf '%s\n' "$saida" | head -1)" "#2 fechada à mão" "aceita só a versão no lugar do título"

sh "$cmd" --milestone "v2.8.0 · Outro" >/dev/null 2>&1
confere "$?" 0 "sai com 0 sem tarefas fechadas"

sh "$cmd" --milestone "v2.7.0 · Tema" --repo dono/repo >/dev/null 2>&1
confere "$?" 1 "aceita --repo"
confere "$(grep -c 'repo view' "$falso/chamadas")" 3 "só pergunta o repositório nas 3 execuções sem --repo"

grep -q graphql "$falso/chamadas"
confere "$?" 1 "não usa o GraphQL"

erro=$(sh "$cmd" --milestone v9.9.9 2>&1)
confere "$?" 2 "recusa milestone que não existe"
confere "$erro" "erro: milestone não encontrada: v9.9.9" "mensagem em português para milestone que não existe"

sh "$cmd" >/dev/null 2>&1
confere "$?" 2 "exige --milestone"
sh "$cmd" --outra >/dev/null 2>&1
confere "$?" 2 "recusa opção desconhecida"

# Sem o jq, falha aberto: avisa e não bloqueia
sem_jq=$(mktemp -d)
for f in sh cat dirname printf; do ln -s "$(command -v "$f")" "$sem_jq/$f" 2>/dev/null; done
ln -s "$falso/gh" "$sem_jq/gh"
aviso=$(PATH="$sem_jq" "$sem_jq/sh" "$cmd" --milestone v2.7.0 2>&1)
confere "$?" 0 "sem o jq, sai com 0"
confere "$aviso" "aviso: jq não encontrado; conferência das tarefas sem PR pulada" "sem o jq, avisa em português"
rm -rf "$sem_jq"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
