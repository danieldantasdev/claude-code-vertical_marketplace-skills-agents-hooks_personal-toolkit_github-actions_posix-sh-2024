#!/bin/sh
# Testes do comando checagens-conferir, com gh e jq simulados no PATH.
# Uso: sh testes/unitarios/testar-checagens-conferir.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/checagens-conferir"
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# gh simulado: o arquivo $CASO.json de "$falso" é a resposta dos check-runs; $SHA_DO_PR é o commit do PR 5
cat >"$falso/gh" <<'GH'
#!/bin/sh
printf '%s\n' "$*" >>"$(dirname "$0")/chamadas"
[ -z "${GH_FALHA:-}" ] || { printf 'falha simulada\n' >&2; exit 1; }
if [ "$1" = repo ]; then printf '%s\n' dono/repo; exit 0; fi
if [ "$1" = api ] && [ "$2" = --paginate ]; then
  cat "$(dirname "$0")/${CASO:-vazio}.json"; exit 0
fi
if [ "$1" = api ]; then
  case "$2" in
    repos/dono/repo/pulls/5) printf '%s\n' "${SHA_DO_PR-caso}"; exit 0 ;;
    repos/dono/repo/pulls/6) exit 1 ;;
  esac
fi
exit 1
GH
chmod +x "$falso/gh"

# Casos de check-runs (uma página cada). Sem started_at, a escolha é pelo id.
# antigo cancelado + novo verde: o PR 6 do widget
cat >"$falso/cancelado-e-depois-verde.json" <<'J'
{"check_runs":[
 {"id":1,"name":"changelog / conferir","status":"completed","conclusion":"cancelled"},
 {"id":2,"name":"changelog / milestone","status":"completed","conclusion":"cancelled"},
 {"id":3,"name":"validar","status":"completed","conclusion":"success"},
 {"id":4,"name":"changelog / conferir","status":"completed","conclusion":"success"},
 {"id":5,"name":"changelog / milestone","status":"completed","conclusion":"success"}]}
J
# a execução mais recente falhou, a antiga tinha passado
cat >"$falso/verde-e-depois-falha.json" <<'J'
{"check_runs":[
 {"id":9,"name":"validar","status":"completed","conclusion":"success"},
 {"id":10,"name":"validar","status":"completed","conclusion":"failure"}]}
J
# a mais recente foi cancelada (substituída por uma que ainda não apareceu): continua barrando
cat >"$falso/verde-e-depois-cancelado.json" <<'J'
{"check_runs":[
 {"id":1,"name":"validar","status":"completed","conclusion":"success"},
 {"id":2,"name":"validar","status":"completed","conclusion":"cancelled"}]}
J
# a mais recente ainda roda, a antiga foi cancelada
cat >"$falso/cancelado-e-depois-rodando.json" <<'J'
{"check_runs":[
 {"id":1,"name":"validar","status":"completed","conclusion":"cancelled"},
 {"id":2,"name":"validar","status":"in_progress","conclusion":null},
 {"id":3,"name":"outra","status":"completed","conclusion":"success"}]}
J
# falha e outra em andamento: a falha vale (não adianta esperar)
cat >"$falso/falha-e-rodando.json" <<'J'
{"check_runs":[
 {"id":1,"name":"validar","status":"completed","conclusion":"failure"},
 {"id":2,"name":"outra","status":"queued","conclusion":null}]}
J
# skipped e neutral passam
cat >"$falso/skipped-e-neutral.json" <<'J'
{"check_runs":[
 {"id":1,"name":"a","status":"completed","conclusion":"skipped"},
 {"id":2,"name":"b","status":"completed","conclusion":"neutral"}]}
J
# nome com espaços e id fora de ordem na lista
cat >"$falso/fora-de-ordem.json" <<'J'
{"check_runs":[
 {"id":20,"name":"changelog / conferir","status":"completed","conclusion":"success"},
 {"id":7,"name":"changelog / conferir","status":"completed","conclusion":"failure"}]}
J
# nome com espaços falhando e outro com espaços em andamento
cat >"$falso/espacos-falhando.json" <<'J'
{"check_runs":[
 {"id":1,"name":"changelog / conferir","status":"completed","conclusion":"failure"},
 {"id":2,"name":"changelog / milestone","status":"in_progress","conclusion":null}]}
J
cat >"$falso/espacos-rodando.json" <<'J'
{"check_runs":[
 {"id":1,"name":"changelog / conferir","status":"queued","conclusion":null},
 {"id":2,"name":"validar","status":"completed","conclusion":"success"}]}
J
# nome que contém as palavras completed e success, falhando
cat >"$falso/nome-com-palavras.json" <<'J'
{"check_runs":[
 {"id":1,"name":"build completed success","status":"completed","conclusion":"failure"}]}
J
# os dados do PR 270: dois rótulos no mesmo segundo, e a cancelada ficou com o id maior que o da que passou
cat >"$falso/mesmo-segundo.json" <<'J'
{"check_runs":[
 {"id":159648303271,"check_suite":{"id":139573379348},"name":"changelog / milestone","status":"completed","conclusion":"cancelled","started_at":"2026-12-24T18:58:40Z"},
 {"id":159648303128,"check_suite":{"id":139573379427},"name":"changelog / conferir","status":"completed","conclusion":"success","started_at":"2026-12-24T18:58:49Z"},
 {"id":159648302718,"check_suite":{"id":139573379427},"name":"changelog / milestone","status":"completed","conclusion":"success","started_at":"2026-12-24T18:58:46Z"},
 {"id":159648302713,"check_suite":{"id":139573379348},"name":"changelog / conferir","status":"completed","conclusion":"cancelled","started_at":"2026-12-24T18:58:40Z"}]}
J
# o caso inverso: a que começou por último falhou, com o id menor
cat >"$falso/falha-com-id-menor.json" <<'J'
{"check_runs":[
 {"id":2,"name":"validar","status":"completed","conclusion":"success","started_at":"2026-12-24T18:58:40Z"},
 {"id":1,"name":"validar","status":"completed","conclusion":"failure","started_at":"2026-12-24T18:58:46Z"}]}
J
# as duas no mesmo segundo: desempata pelo id
cat >"$falso/mesmo-inicio.json" <<'J'
{"check_runs":[
 {"id":2,"name":"validar","status":"completed","conclusion":"failure","started_at":"2026-12-24T18:58:40Z"},
 {"id":1,"name":"validar","status":"completed","conclusion":"success","started_at":"2026-12-24T18:58:40Z"}]}
J
# a que ainda não começou é a mais nova, mesmo sem horário e com o id menor
cat >"$falso/na-fila-sem-inicio.json" <<'J'
{"check_runs":[
 {"id":2,"name":"validar","status":"completed","conclusion":"success","started_at":"2026-12-24T18:58:40Z"},
 {"id":1,"name":"validar","status":"queued","conclusion":null,"started_at":null}]}
J
# os dados do PR 366 do livro do .NET, que o GitHub recusou: a cancelada é da suíte mais nova, e a que
# passou começou depois dela
cat >"$falso/suite-nova-cancelada.json" <<'J'
{"check_runs":[
 {"id":164322295811,"name":"changelog / conferir","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T01:00:46Z","check_suite":{"id":143537701535},"details_url":"https://github.com/dono/repo/actions/runs/53066079815/job/164322295811"},
 {"id":164322295524,"name":"changelog / milestone","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T01:00:47Z","check_suite":{"id":143537701535},"details_url":"https://github.com/dono/repo/actions/runs/53066079815/job/164322295524"},
 {"id":164322295490,"name":"termos","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:48Z","check_suite":{"id":143537701328},"details_url":"https://github.com/dono/repo/actions/runs/53066079761/job/164322295490"},
 {"id":164322316419,"name":"changelog / conferir","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T01:00:49Z","check_suite":{"id":143537719192},"details_url":"https://github.com/dono/repo/actions/runs/53066086499/job/164322316419"},
 {"id":164322316735,"name":"changelog / milestone","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T01:00:49Z","check_suite":{"id":143537719192},"details_url":"https://github.com/dono/repo/actions/runs/53066086499/job/164322316735"},
 {"id":164322316615,"name":"changelog / conferir","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:51Z","check_suite":{"id":143537718935},"details_url":"https://github.com/dono/repo/actions/runs/53066086390/job/164322316615"},
 {"id":164322316915,"name":"changelog / milestone","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:53Z","check_suite":{"id":143537718935},"details_url":"https://github.com/dono/repo/actions/runs/53066086390/job/164322316915"}]}
J
# estado montado a partir do mesmo PR (nele, as duas canceladas foram refeitas): só a cancelada mais nova
# refeita; a outra, mais antiga, não conta
cat >"$falso/suite-nova-refeita.json" <<'J'
{"check_runs":[
 {"id":164322295811,"name":"changelog / conferir","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T01:00:46Z","check_suite":{"id":143537701535},"details_url":"https://github.com/dono/repo/actions/runs/53066079815/job/164322295811"},
 {"id":164322295524,"name":"changelog / milestone","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T01:00:47Z","check_suite":{"id":143537701535},"details_url":"https://github.com/dono/repo/actions/runs/53066079815/job/164322295524"},
 {"id":164322295490,"name":"termos","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:48Z","check_suite":{"id":143537701328},"details_url":"https://github.com/dono/repo/actions/runs/53066079761/job/164322295490"},
 {"id":164323896478,"name":"changelog / conferir","status":"completed","conclusion":"success","started_at":"2027-01-01T01:05:00Z","check_suite":{"id":143537719192},"details_url":"https://github.com/dono/repo/actions/runs/53066086499/job/164323896478"},
 {"id":164323896220,"name":"changelog / milestone","status":"completed","conclusion":"success","started_at":"2027-01-01T01:05:04Z","check_suite":{"id":143537719192},"details_url":"https://github.com/dono/repo/actions/runs/53066086499/job/164323896220"},
 {"id":164322316615,"name":"changelog / conferir","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:51Z","check_suite":{"id":143537718935},"details_url":"https://github.com/dono/repo/actions/runs/53066086390/job/164322316615"},
 {"id":164322316915,"name":"changelog / milestone","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:53Z","check_suite":{"id":143537718935},"details_url":"https://github.com/dono/repo/actions/runs/53066086390/job/164322316915"}]}
J
# a resposta que ainda traz a tentativa cancelada ao lado da nova, na mesma suíte
cat >"$falso/suite-com-duas-tentativas.json" <<'J'
{"check_runs":[
 {"id":164322316615,"name":"changelog / conferir","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:51Z","check_suite":{"id":143537718935},"details_url":"https://github.com/dono/repo/actions/runs/53066086390/job/164322316615"},
 {"id":164322316915,"name":"changelog / milestone","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:53Z","check_suite":{"id":143537718935},"details_url":"https://github.com/dono/repo/actions/runs/53066086390/job/164322316915"},
 {"id":164323896478,"name":"changelog / conferir","status":"completed","conclusion":"success","started_at":"2027-01-01T01:05:00Z","check_suite":{"id":143537719192},"details_url":"https://github.com/dono/repo/actions/runs/53066086499/job/164323896478"},
 {"id":164323896220,"name":"changelog / milestone","status":"completed","conclusion":"success","started_at":"2027-01-01T01:05:04Z","check_suite":{"id":143537719192},"details_url":"https://github.com/dono/repo/actions/runs/53066086499/job/164323896220"},
 {"id":164322316419,"name":"changelog / conferir","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T01:00:49Z","check_suite":{"id":143537719192},"details_url":"https://github.com/dono/repo/actions/runs/53066086499/job/164322316419"},
 {"id":164322316735,"name":"changelog / milestone","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T01:00:49Z","check_suite":{"id":143537719192},"details_url":"https://github.com/dono/repo/actions/runs/53066086499/job/164322316735"}]}
J
# os dados do PR 481 deste repositório, que o GitHub aceitou: as canceladas são de suítes mais antigas
cat >"$falso/suites-antigas-canceladas.json" <<'J'
{"check_runs":[
 {"id":164612073690,"name":"changelog / conferir","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T15:21:58Z","check_suite":{"id":143790535167},"details_url":"https://github.com/dono/repo/actions/runs/53158059087/job/164612073690"},
 {"id":164612073290,"name":"changelog / conferir","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T15:21:58Z","check_suite":{"id":143790535024},"details_url":"https://github.com/dono/repo/actions/runs/53158059045/job/164612073290"},
 {"id":164612072966,"name":"changelog / milestone","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T15:21:58Z","check_suite":{"id":143790535024},"details_url":"https://github.com/dono/repo/actions/runs/53158059045/job/164612072966"},
 {"id":164612074031,"name":"changelog / milestone","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T15:22:00Z","check_suite":{"id":143790535167},"details_url":"https://github.com/dono/repo/actions/runs/53158059087/job/164612074031"},
 {"id":164612097800,"name":"changelog / milestone","status":"completed","conclusion":"success","started_at":"2027-01-01T15:22:06Z","check_suite":{"id":143790556440},"details_url":"https://github.com/dono/repo/actions/runs/53158066599/job/164612097800"},
 {"id":164612097430,"name":"changelog / conferir","status":"completed","conclusion":"success","started_at":"2027-01-01T15:22:08Z","check_suite":{"id":143790556440},"details_url":"https://github.com/dono/repo/actions/runs/53158066599/job/164612097430"}]}
J
# a da suíte mais nova falhou, e a de uma suíte antiga passou depois
cat >"$falso/suite-nova-falhou.json" <<'J'
{"check_runs":[
 {"id":1,"name":"validar","status":"completed","conclusion":"success","started_at":"2027-01-01T02:00:00Z","check_suite":{"id":10},"details_url":"https://github.com/dono/repo/actions/runs/100/job/1"},
 {"id":2,"name":"validar","status":"completed","conclusion":"failure","started_at":"2027-01-01T01:00:00Z","check_suite":{"id":20},"details_url":"https://github.com/dono/repo/actions/runs/200/job/2"}]}
J
# a da suíte mais nova passou, e a de uma suíte antiga, refeita depois, falhou
cat >"$falso/suite-antiga-falhou-depois.json" <<'J'
{"check_runs":[
 {"id":1,"name":"validar","status":"completed","conclusion":"failure","started_at":"2027-01-01T02:00:00Z","check_suite":{"id":10},"details_url":"https://github.com/dono/repo/actions/runs/100/job/1"},
 {"id":2,"name":"validar","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:00Z","check_suite":{"id":20},"details_url":"https://github.com/dono/repo/actions/runs/200/job/2"}]}
J
# a da suíte mais nova foi cancelada, e a de uma suíte antiga ainda roda
cat >"$falso/suite-nova-cancelada-e-antiga-rodando.json" <<'J'
{"check_runs":[
 {"id":1,"name":"validar","status":"in_progress","conclusion":null,"started_at":"2027-01-01T02:00:00Z","check_suite":{"id":10},"details_url":"https://github.com/dono/repo/actions/runs/100/job/1"},
 {"id":2,"name":"validar","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T01:00:00Z","check_suite":{"id":20},"details_url":"https://github.com/dono/repo/actions/runs/200/job/2"}]}
J
# a da suíte mais nova foi pulada ou ficou neutra, e a de uma suíte antiga, refeita depois, falhou
cat >"$falso/suite-nova-pulada.json" <<'J'
{"check_runs":[
 {"id":1,"name":"a","status":"completed","conclusion":"failure","started_at":"2027-01-01T02:00:00Z","check_suite":{"id":10},"details_url":"https://github.com/dono/repo/actions/runs/100/job/1"},
 {"id":2,"name":"a","status":"completed","conclusion":"skipped","started_at":"2027-01-01T01:00:00Z","check_suite":{"id":20},"details_url":"https://github.com/dono/repo/actions/runs/200/job/2"},
 {"id":3,"name":"b","status":"completed","conclusion":"failure","started_at":"2027-01-01T02:00:00Z","check_suite":{"id":10},"details_url":"https://github.com/dono/repo/actions/runs/100/job/3"},
 {"id":4,"name":"b","status":"completed","conclusion":"neutral","started_at":"2027-01-01T01:00:00Z","check_suite":{"id":20},"details_url":"https://github.com/dono/repo/actions/runs/200/job/4"}]}
J
# a da suíte mais nova passou, e a de uma suíte antiga, refeita depois, foi cancelada
cat >"$falso/suite-antiga-cancelada-depois.json" <<'J'
{"check_runs":[
 {"id":3,"name":"validar","status":"completed","conclusion":"cancelled","started_at":"2027-01-01T02:00:00Z","check_suite":{"id":10},"details_url":"https://github.com/dono/repo/actions/runs/100/job/3"},
 {"id":2,"name":"validar","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:00Z","check_suite":{"id":20},"details_url":"https://github.com/dono/repo/actions/runs/200/job/2"}]}
J
# cancelada de outra integração, com um endereço parecido com o do Actions
cat >"$falso/cancelada-de-outra-integracao.json" <<'J'
{"check_runs":[
 {"id":1,"name":"externa","status":"completed","conclusion":"cancelled","details_url":"https://exemplo.com/dono/repo/runs/123"}]}
J
# duas tentativas na mesma suíte: a que começou por último falhou, com o id menor
cat >"$falso/mesma-suite-id-menor.json" <<'J'
{"check_runs":[
 {"id":2,"name":"validar","status":"completed","conclusion":"success","started_at":"2027-01-01T01:00:00Z","check_suite":{"id":20}},
 {"id":1,"name":"validar","status":"completed","conclusion":"failure","started_at":"2027-01-01T02:00:00Z","check_suite":{"id":20}},
 {"id":3,"name":"validar","status":"completed","conclusion":"timed_out","started_at":"2027-01-01T03:00:00Z","check_suite":{"id":10}}]}
J
# checagem que não é um objeto, e endereço da execução que não é texto
printf '%s\n' '{"check_runs":[1]}' >"$falso/item-estranho.json"
printf '%s\n' '{"check_runs":[{"id":1,"name":"a","status":"completed","conclusion":"cancelled","details_url":5}]}' >"$falso/endereco-estranho.json"
# duas páginas (--paginate imprime um documento por página)
cat >"$falso/duas-paginas.json" <<'J'
{"check_runs":[{"id":1,"name":"a","status":"completed","conclusion":"cancelled"}]}
{"check_runs":[{"id":2,"name":"a","status":"completed","conclusion":"success"}]}
J
printf '%s\n' '{"check_runs":[]}' >"$falso/sem-checagens.json"
printf '%s\n' 'isto não é json' >"$falso/lixo.json"
PATH="$falso:$PATH"
export PATH

roda() { CASO=$1; export CASO; saida=$(sh "$cmd" --sha abc --repo dono/repo 2>"$falso/avisos"); codigo=$?; }
avisos() { grep -c "$1" "$falso/avisos"; }

roda cancelado-e-depois-verde
confere "$codigo" 0 "cancelled antigo seguido de success: não barra"
confere "$(printf '%s\n' "$saida" | wc -l | tr -d ' ')" 3 "mostra só a execução mais recente de cada uma (3 nomes)"
confere "$(printf '%s\n' "$saida" | grep -c 'changelog / conferir completed success')" 1 "o nome com espaços sai inteiro, com a execução nova"

roda verde-e-depois-falha
confere "$codigo" 1 "a execução mais recente falhando barra, mesmo com uma antiga verde"

roda verde-e-depois-cancelado
confere "$codigo" 1 "a execução mais recente cancelada barra"

roda cancelado-e-depois-rodando
confere "$codigo" 3 "a mais recente em andamento: sai com 3 (repetir depois)"
confere "$(printf '%s\n' "$saida" | grep -c '^validar in_progress -$')" 1 "sem conclusão ainda: mostra um traço"

roda falha-e-rodando
confere "$codigo" 1 "falha com outra checagem em andamento: sai com 1, sem esperar"

roda skipped-e-neutral
confere "$codigo" 0 "skipped e neutral passam"

roda fora-de-ordem
confere "$codigo" 0 "vale o maior id, não a ordem da lista"

roda mesmo-segundo
confere "$codigo" 0 "mesmo segundo: vale a que começou depois, e não a de id maior"
confere "$(printf '%s\n' "$saida" | grep -c 'changelog / milestone completed success')" 1 "mesmo segundo: mostra a execução que passou"

roda falha-com-id-menor
confere "$codigo" 1 "a que começou por último falhando barra, mesmo com id menor"

roda mesmo-inicio
confere "$codigo" 1 "mesmo horário de início: desempata pelo maior id"

roda na-fila-sem-inicio
confere "$codigo" 3 "execução ainda não terminada é a mais recente, mesmo sem started_at"

roda suite-nova-cancelada
confere "$codigo" 1 "a cancelada da suíte mais nova barra, mesmo com uma que passou depois"
confere "$(printf '%s\n' "$saida" | grep -c '^changelog / .* completed cancelled$')" 2 "mostra as duas checagens canceladas"
confere "$(printf '%s\n' "$saida" | wc -l | tr -d ' ')" 3 "continua uma linha por checagem"
confere "$(avisos 'gh run rerun 53066086499 --repo dono/repo$')" 1 "diz uma vez só a execução a rodar de novo"
confere "$(avisos 'gh run rerun')" 1 "não manda refazer a cancelada mais antiga"

roda suite-nova-refeita
confere "$codigo" 0 "a cancelada da suíte mais nova, refeita, não barra"
confere "$(avisos 'gh run rerun')" 0 "sem cancelada que barra, sem aviso"

roda suite-com-duas-tentativas
confere "$codigo" 0 "na mesma suíte, vale a última tentativa"

roda suites-antigas-canceladas
confere "$codigo" 0 "canceladas de suítes mais antigas não barram"

roda suite-nova-falhou
confere "$codigo" 1 "a da suíte mais nova que falhou barra"
confere "$(avisos 'gh run rerun')" 0 "falha não é cancelamento: não manda rodar de novo"

roda suite-antiga-falhou-depois
confere "$codigo" 1 "a que começou por último falhando barra, mesmo de uma suíte antiga"

roda suite-nova-cancelada-e-antiga-rodando
confere "$codigo" 1 "a cancelada da suíte mais nova não se resolve esperando: sai com 1"

roda suite-nova-pulada
confere "$(printf '%s\n' "$saida" | grep -c ' completed failure$')" 2 "suíte mais nova com skipped ou neutral não esconde a falha mais recente"

roda verde-e-depois-cancelado
confere "$(avisos 'gh run rerun')" 0 "cancelada sem o endereço da execução: barra sem dizer o que refazer"

roda espacos-falhando
confere "$codigo" 1 "nome com espaços falhando barra"

roda espacos-rodando
confere "$codigo" 3 "nome com espaços em andamento: sai com 3"

roda nome-com-palavras
confere "$codigo" 1 "nome com as palavras completed e success, falhando: barra"

roda duas-paginas
confere "$codigo" 0 "junta as páginas antes de escolher a mais recente"

roda sem-checagens
confere "$codigo" 3 "commit sem checagens registradas: não é verde, sai com 3"
confere "$saida" "" "commit sem checagens: nenhuma linha"
confere "$(grep -c 'per_page=100' "$falso/chamadas")" "$(grep -c 'check-runs' "$falso/chamadas")" "pede as checagens com per_page=100"

roda lixo
confere "$codigo" 2 "resposta que não é JSON: sai com 2, nunca 0"

roda item-estranho
confere "$codigo" 2 "checagem em formato inesperado: sai com 2, nunca 0"
roda endereco-estranho
confere "$codigo" 2 "endereço da execução em formato inesperado: sai com 2"

roda suite-antiga-cancelada-depois
confere "$codigo" 1 "cancelada de suíte antiga que começou por último barra"
confere "$(avisos 'gh run rerun 100 --repo dono/repo$')" 1 "e diz que é ela a rodar de novo"

roda cancelada-de-outra-integracao
confere "$codigo" 1 "cancelada de outra integração barra"
confere "$(avisos 'gh run rerun')" 0 "endereço que não é do Actions não vira gh run rerun"

roda mesma-suite-id-menor
confere "$saida" "validar completed failure" "na mesma suíte, vale a que começou por último, e não a de id maior"

# jq que falha só ao montar as linhas da saída
jq_real=$(command -v jq)
falso_jq=$(mktemp -d)
cat >"$falso_jq/jq" <<JQ
#!/bin/sh
case "\$*" in *'(.status) '*) exit 5 ;; esac
exec "$jq_real" "\$@"
JQ
chmod +x "$falso_jq/jq"
PATH="$falso_jq:$PATH" CASO=cancelado-e-depois-verde sh "$cmd" --sha abc --repo dono/repo >/dev/null 2>&1
confere "$?" 2 "jq que falha ao montar as linhas: sai com 2"
rm -rf "$falso_jq"

GH_FALHA=1; export GH_FALHA
roda cancelado-e-depois-verde
confere "$codigo" 2 "gh que falha: sai com 2, nunca 0"
unset GH_FALHA

# --pr resolve o commit do PR
CASO=cancelado-e-depois-verde SHA_DO_PR=abc sh "$cmd" --pr 5 --repo dono/repo >/dev/null 2>&1
confere "$?" 0 "--pr usa o commit do PR"
CASO=cancelado-e-depois-verde sh "$cmd" --pr 6 --repo dono/repo >/dev/null 2>&1
confere "$?" 2 "PR que não dá para ler: sai com 2"
CASO=cancelado-e-depois-verde SHA_DO_PR='' sh "$cmd" --pr 5 --repo dono/repo >/dev/null 2>&1
confere "$?" 2 "PR sem commit (valor vazio): sai com 2"

# --repo ausente: pergunta ao gh
CASO=cancelado-e-depois-verde sh "$cmd" --sha abc >/dev/null 2>&1
confere "$?" 0 "sem --repo, usa o repositório do clone"
confere "$(grep -c 'repo view' "$falso/chamadas")" 1 "só pergunta o repositório quando falta --repo"

# erros de uso
sh "$cmd" >/dev/null 2>&1; confere "$?" 2 "sem --pr nem --sha: sai com 2"
sh "$cmd" --pr 5 --sha abc >/dev/null 2>&1; confere "$?" 2 "--pr junto com --sha: sai com 2"
sh "$cmd" --sha >/dev/null 2>&1; confere "$?" 2 "--sha sem valor: sai com 2"
sh "$cmd" --sha "" >/dev/null 2>&1; confere "$?" 2 "--sha vazio: sai com 2"
sh "$cmd" --coisa >/dev/null 2>&1; confere "$?" 2 "opção desconhecida: sai com 2"

# sem jq: sai com 2 (é a conferência antes do merge, não pode virar 0)
sem_jq=$(mktemp -d)
for f in sh cat dirname printf awk; do p=$(command -v "$f") && ln -s "$p" "$sem_jq/$f"; done
cp "$falso/gh" "$sem_jq/gh"; cp "$falso"/*.json "$sem_jq/"
PATH="$sem_jq" CASO=cancelado-e-depois-verde /bin/sh "$cmd" --sha abc --repo dono/repo >/dev/null 2>&1
confere "$?" 2 "sem jq: sai com 2"
rm -rf "$sem_jq"

if [ "$falhas" -ne 0 ]; then printf '%s caso(s) falharam\n' "$falhas"; exit 1; fi
echo "Todos os casos passaram"
