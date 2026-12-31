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
printf '%s\n' "$*" >>"$(dirname "$0")/chamadas"
# Como o gh: sem --paginate vem só a primeira página; com ele, a segunda vem em seguida, em outro array.
# FALHAR=trecho: a consulta cuja URL contém o trecho sai com erro, sem resposta
paginas=""
if [ "${2:-}" = --paginate ]; then paginas=sim; a=$1; u=$3; set -- "$a" "$u"; fi
if [ -n "${FALHAR:-}" ]; then case "${2:-}" in *"$FALHAR"*) exit 1 ;; esac; fi
# INVALIDA=trecho: a consulta cuja URL contém o trecho responde o que não é JSON, com saída 0
if [ -n "${INVALIDA:-}" ]; then case "${2:-}" in *"$INVALIDA"*) echo '<html>'; exit 0 ;; esac; fi
# FALHAR_EXATA e INVALIDA_EXATA fazem o mesmo só com a URL inteira
[ "${2:-}" != "${FALHAR_EXATA:-nenhuma}" ] || exit 1
[ "${2:-}" != "${INVALIDA_EXATA:-nenhuma}" ] || { echo '<html>'; exit 0; }
segunda() {
  [ -n "$paginas" ] || return 0
  case $1 in
    "repos/dono/repo/milestones?state=all&per_page=100") echo '[{"number":136,"title":"v2.47.1 · Segunda página"},{"number":999,"title":"v2.7.0 · Tema"}]' ;;
    "repos/dono/repo/issues?milestone=136&state=closed&per_page=100") echo '[{"number":2,"title":"da segunda página","state_reason":"completed"},{"number":16,"title":"PR na segunda página","state_reason":"completed"},{"number":17,"title":"absorção na segunda página","state_reason":"completed"}]' ;;
    "repos/dono/repo/issues/16/timeline?per_page=100") echo '[{"event":"closed","commit_id":"abc"}]' ;;
    "repos/dono/repo/issues/17/comments?per_page=100") echo '[{"body":"Absorvida pela tarefa #8"}]' ;;
  esac
}
case "$1 $2" in
  "api repos/dono/repo/issues?milestone=136&state=closed&per_page=100") echo '[]'; segunda "$2" ;;
  "api repos/dono/repo/issues/16/timeline?per_page=100" | "api repos/dono/repo/issues/17/timeline?per_page=100") echo '[{"event":"closed","commit_id":null}]'; segunda "$2" ;;
  "api repos/dono/repo/issues/16/comments?per_page=100" | "api repos/dono/repo/issues/17/comments?per_page=100") echo '[]'; segunda "$2" ;;
  "repo view") echo dono/repo ;;
  "api repos/dono/repo/milestones?state=all&per_page=100")
    printf '%s\n' '[{"number":7,"title":"v2.7.0 · Tema"},{"number":8,"title":"v2.8.0 · Outro"},{"number":9,"title":"v2.9.0 · Absorvidas"}]'; segunda "$2" ;;
  "api repos/dono/repo/issues?milestone=7&state=closed&per_page=100")
    printf '%s\n' '[{"number":1,"title":"com PR","state_reason":"completed"},{"number":2,"title":"fechada à mão","state_reason":"completed"},{"number":3,"title":"citada por PR","state_reason":"completed"},{"number":4,"title":"PR aberto","state_reason":"completed"},{"number":5,"title":"cancelada","state_reason":"not_planned"},{"number":6,"title":"é um PR","state_reason":null,"pull_request":{}}]' ;;
  "api repos/dono/repo/issues?milestone=8&state=closed&per_page=100") echo '[]' ;;
  "api repos/dono/repo/issues/1/timeline?per_page=100") echo '[{"event":"closed","commit_id":"abc"}]' ;;
  "api repos/dono/repo/issues/2/timeline?per_page=100") echo '[{"event":"closed","commit_id":null}]' ;;
  "api repos/dono/repo/issues/3/timeline?per_page=100") echo '[{"event":"closed","commit_id":null},{"event":"cross-referenced","source":{"issue":{"pull_request":{"merged_at":"2026-12-18T10:00:00Z"}}}}]' ;;
  "api repos/dono/repo/issues/4/timeline?per_page=100") echo '[{"event":"closed","commit_id":null},{"event":"cross-referenced","source":{"issue":{"pull_request":{"merged_at":null}}}}]' ;;
  "api repos/dono/repo/issues?milestone=9&state=closed&per_page=100")
    printf '%s\n' '[{"number":7,"title":"absorvida e feita","state_reason":"completed"},{"number":9,"title":"absorvida por tarefa sem PR","state_reason":"completed"},{"number":11,"title":"absorvida por outro repo","state_reason":"completed"},{"number":12,"title":"absorvida pelo central","state_reason":"completed"},{"number":13,"title":"absorvida por tarefa aberta","state_reason":"completed"},{"number":15,"title":"fechada sem motivo","state_reason":"completed"}]' ;;
  "api repos/dono/repo/issues/7/comments?per_page=100") echo '[{"body":"Absorvida pela tarefa #8"}]' ;;
  "api repos/dono/repo/issues/9/comments?per_page=100") echo '[{"body":"Absorvida pela tarefa #10."}]' ;;
  "api repos/dono/repo/issues/11/comments?per_page=100") echo '[{"body":"absorvida pela tarefa outro/repo#5"}]' ;;
  "api repos/dono/repo/issues/12/comments?per_page=100") echo '[{"body":"Fechada: absorvida pela tarefa #73 do central"}]' ;;
  "api repos/dono/repo/issues/13/comments?per_page=100") echo '[{"body":"Absorvida pela tarefa #14"}]' ;;
  "api repos/dono/repo/issues/8") echo '{"number":8,"state":"closed"}' ;;
  "api repos/dono/repo/issues/10") echo '{"number":10,"state":"closed"}' ;;
  "api repos/dono/repo/issues/14") echo '{"number":14,"state":"open"}' ;;
  "api repos/outro/repo/issues/5") echo '{"number":5,"state":"closed"}' ;;
  "api repos/central/repo/issues/73") echo '{"number":73,"state":"closed"}' ;;
  "api repos/dono/repo/issues/"*"/timeline?per_page=100"|"api repos/outro/repo/issues/"*"/timeline?per_page=100"|"api repos/central/repo/issues/"*"/timeline?per_page=100")
    case "$2" in
      */issues/7/* | */issues/9/* | */issues/10/* | */issues/11/* | */issues/12/* | */issues/13/* | */issues/15/*) echo '[{"event":"closed","commit_id":null}]' ;;
      *) echo '[{"event":"closed","commit_id":"abc"}]' ;;
    esac ;;
  "api repos/dono/repo/issues/"*"/comments?per_page=100") echo '[]' ;;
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

saida=$(sh "$cmd" --milestone v2.47.1 2>/dev/null)
confere "$?:$(printf '%s\n' "$saida" | tr '\n' '|')" "1:#2 da segunda página|" "lê a segunda página das milestones, das tarefas, da linha do tempo e dos comentários"

for falha in 'milestones?:não consegui listar as milestones' 'issues?milestone=:não consegui listar as tarefas' '/timeline:não consegui ler a linha do tempo' '/comments:não consegui ler os comentários'; do
  erro=$(FALHAR=${falha%%:*} sh "$cmd" --milestone v2.7.0 2>&1)
  confere "$?:$(printf '%s\n' "$erro" | grep -c "${falha#*:}")" "2:1" "gh que falha em ${falha%%:*} não passa em silêncio"
done

for falha in 'milestones?:não consegui listar as milestones' 'issues?milestone=:não consegui listar as tarefas'; do
  erro=$(INVALIDA=${falha%%:*} sh "$cmd" --milestone v2.7.0 2>&1)
  confere "$?:$(printf '%s\n' "$erro" | grep -c "${falha#*:}")" "2:1" "resposta que não é JSON em ${falha%%:*} não passa em silêncio"
done

erro=$(sh "$cmd" --milestone v9.9.9 2>&1)
confere "$?" 2 "recusa milestone que não existe"
confere "$erro" "erro: milestone não encontrada: v9.9.9" "mensagem em português para milestone que não existe"

sh "$cmd" >/dev/null 2>&1
confere "$?" 2 "exige --milestone"
sh "$cmd" --outra >/dev/null 2>&1
confere "$?" 2 "recusa opção desconhecida"

# Tarefa absorvida por outra: deixa de ser acusada só quando a tarefa que absorveu está fechada com PR
saida=$(sh "$cmd" --milestone v2.9.0 --central central/repo 2>"$falso/erros")
confere "$?" 1 "absorvida: sai com 1 enquanto houver achado"
confere "$(printf '%s\n' "$saida" | tr '\n' '|')" "#9 absorvida por tarefa sem PR [absorvida por dono/repo#10, que não está fechada com PR]|#13 absorvida por tarefa aberta [absorvida por dono/repo#14, que não está fechada com PR]|#15 fechada sem motivo|" "absorvida por tarefa sem PR ou aberta continua acusada, e a fechada sem motivo também"
confere "$(grep -c 'absorvida por .*, fechada com PR' "$falso/erros")" 3 "mostra, para cada absorvida aceita, qual tarefa a absorveu"
confere "$(grep -c '#7 absorvida e feita: absorvida por dono/repo#8, fechada com PR' "$falso/erros")" 1 "absorvida por tarefa do mesmo repositório"
confere "$(grep -c '#11 .*outro/repo#5' "$falso/erros")" 1 "absorvida por tarefa de outro repositório (dono/repo#N)"
confere "$(grep -c '#12 .*central/repo#73' "$falso/erros")" 1 "\"do central\" usa o repositório de --central"

for falha in 'repos/dono/repo/issues/8' 'repos/dono/repo/issues/8/timeline?per_page=100'; do
  saida=$(FALHAR_EXATA=$falha sh "$cmd" --milestone v2.9.0 --central central/repo 2>/dev/null)
  confere "$?:$(printf '%s\n' "$saida" | grep -c '^#7 absorvida e feita \[absorvida por dono/repo#8, que não consegui ler\]$')" "1:1" "falha em $falha: continua acusada, e diz que não leu a tarefa que a absorveu"
done
saida=$(INVALIDA_EXATA='repos/dono/repo/issues/8' sh "$cmd" --milestone v2.9.0 --central central/repo 2>/dev/null)
confere "$?:$(printf '%s\n' "$saida" | grep -c '^#7 .*#8, que não consegui ler\]$')" "1:1" "tarefa que absorveu com resposta que não é JSON: diz que não leu"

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
