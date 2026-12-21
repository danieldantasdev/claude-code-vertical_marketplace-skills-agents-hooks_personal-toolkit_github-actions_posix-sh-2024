#!/bin/sh
# Testes do comando projeto-atualizar-tarefa, com um gh simulado no PATH (GraphQL e REST de Projects).
# Uso: sh testes/unitarios/testar-projeto-atualizar-tarefa.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/projeto-atualizar-tarefa"
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
contem() {
  case "$1" in *"$2"*) printf 'ok    %s\n' "$3" ;; *) printf 'FALHA %s (não achei "%s" em "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)) ;; esac
}
nao_contem() {
  case "$1" in *"$2"*) printf 'FALHA %s (achei "%s" em "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)) ;; *) printf 'ok    %s\n' "$3" ;; esac
}

# gh simulado. Variáveis que mudam o comportamento:
#   LIMITE=tudo        toda chamada do GraphQL (gh api graphql e gh project) recusa por limite
#   LIMITE_APOS=N      as chamadas do GraphQL de número maior que N recusam por limite
#   ERRO_GQL=texto     toda chamada do GraphQL falha com este texto (outro erro, que não é limite)
#   REST_FALHA=ponto   a chamada REST falha: dono, projetos, itens, post, campos ou patch
#   DONO_TIPO=tipo     tipo do dono na REST (padrão User)
# Os JSONs da REST vêm de projetos.json, itens.json e campos.json; POST e PATCH gravam o corpo em corpo-POST e corpo-PATCH.
cat >"$falso/gh" <<'GH'
#!/bin/sh
d=$(dirname "$0")
printf '%s\n' "$*" >>"$d/chamadas"
graphql() {
  n=$(($(cat "$d/n" 2>/dev/null || echo 0) + 1)); printf '%s' "$n" >"$d/n"
  if [ "${LIMITE:-}" = tudo ] || { [ -n "${LIMITE_APOS:-}" ] && [ "$n" -gt "$LIMITE_APOS" ]; }; then
    printf '%s\n' 'GraphQL: API rate limit already exceeded for user ID 90552955.' >&2; exit 1
  fi
  if [ -n "${ERRO_GQL:-}" ]; then printf '%s\n' "$ERRO_GQL" >&2; exit 1; fi
}
rest_falha() { [ "${REST_FALHA:-}" != "$1" ] || { printf '%s\n' 'gh: erro simulado da REST' >&2; exit 1; }; }
if [ "$1" = project ]; then
  graphql
  case "$2" in
    item-add) printf '%s\n' PVTI_item ;;
    view) printf '%s\n' PVT_proj ;;
    field-list) printf '%s\n' '{"fields":[{"id":"PVTSSF_x","name":"Status","options":[{"id":"opB","name":"Em revisão"},{"id":"opA","name":"A fazer"},{"id":"opC","name":"Concluído"}]}]}' ;;
    item-edit) : ;;
  esac
  exit 0
fi
[ "$1" = api ] || exit 1
shift
metodo=GET
case "$1" in
  --paginate) shift ;;
  -X) metodo=$2; shift 2 ;;
esac
alvo=$1
case "$alvo" in
  graphql)
    graphql
    case "$*" in
      *"projectsV2(first"*) printf '%s\n' 8 ;;
      *"issue(number"*) printf '%s\n' I_1 ;;
      *planningStatuses*) printf '%s\n' S_1 ;;
    esac
    exit 0 ;;
esac
case "$metodo $alvo" in
  "GET users/dono"|"GET orgs/dono") rest_falha dono; printf '{"type":"%s"}\n' "${DONO_TIPO:-User}" ;;
  "GET "*/projectsV2\?per_page=100) rest_falha projetos; cat "$d/projetos.json" ;;
  "GET "*/items\?per_page=100) rest_falha itens; cat "$d/itens.json" ;;
  "GET "*/fields\?per_page=100) rest_falha campos; cat "$d/campos.json" ;;
  "POST "*/items) rest_falha post; cat >"$d/corpo-POST"; if [ -n "${POST_SEM_ID:-}" ]; then printf '%s\n' '{}'; else printf '%s\n' '{"id":222}'; fi ;;
  "PATCH "*/items/*) rest_falha patch; cat >"$d/corpo-PATCH"; printf '%s\n' '{}' ;;
  *) printf 'chamada inesperada: %s %s\n' "$metodo" "$alvo" >&2; exit 1 ;;
esac
GH
chmod +x "$falso/gh"
PATH="$falso:$PATH"
export PATH

I7="https://github.com/dono/repo-x/issues/7"
P9="https://github.com/dono/repo-x/pull/9"
padrao() {
  unset LIMITE LIMITE_APOS ERRO_GQL REST_FALHA POST_SEM_ID
  DONO_TIPO=User; export DONO_TIPO
  printf '%s\n' '[{"number":8,"title":"repo-x"},{"number":9,"title":"outro"}]' >"$falso/projetos.json"
  printf '%s\n' '[{"id":111,"content_type":"Issue","content":{"html_url":"https://github.com/dono/repo-x/issues/7"}}]' >"$falso/itens.json"
  printf '%s\n' '[{"id":4590,"name":"Status","options":[{"id":"opA","name":{"raw":"A fazer"}},{"id":"opB","name":{"raw":"Em revisão"}}]}]' >"$falso/campos.json"
}
roda() {
  rm -f "$falso/chamadas" "$falso/n" "$falso/corpo-POST" "$falso/corpo-PATCH"
  saida=$(sh "$cmd" "$@" 2>"$falso/stderr"); codigo=$?
  erros=$(cat "$falso/stderr")
  chamadas=$(cat "$falso/chamadas" 2>/dev/null || true)
}
corpo() { jq -c . "$falso/corpo-$1" 2>/dev/null || printf 'sem corpo'; }
export LIMITE_APOS LIMITE ERRO_GQL REST_FALHA 2>/dev/null || true

# --- GraphQL livre: o caminho de sempre, sem tocar na REST
padrao
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 0 "GraphQL livre: sai com 0"
contem "$saida" "No Project 8: $I7" "GraphQL livre: diz o Project"
contem "$saida" "Status: Em revisão" "GraphQL livre: define o Status"
contem "$saida" "Status da issue: In review" "GraphQL livre: acompanha o status da issue"
nao_contem "$chamadas" "users/dono" "GraphQL livre: não usa a REST"

roda --issue "$I7" --status "Em revisão" --projeto 12
nao_contem "$chamadas" "projectsV2(first" "com --projeto, não procura o Project"

roda --issue "$P9" --status "Concluído"
confere "$codigo" 0 "PR com status Concluído: sai com 0"
nao_contem "$saida" "Status da issue" "PR e Concluído não mexem no status nativo da issue"

roda --issue "$I7"
confere "$saida" "No Project 8: $I7" "sem --status só põe no Project"

# --- GraphQL com outro erro: continua erro, sem REST
padrao; ERRO_GQL="GraphQL: Could not resolve to a Repository"; export ERRO_GQL
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 1 "erro do GraphQL que não é limite: sai com 1"
contem "$erros" "Could not resolve" "erro do GraphQL que não é limite: mostra a mensagem do gh"
nao_contem "$chamadas" "users/dono" "erro do GraphQL que não é limite: não cai na REST"

padrao
roda --issue "$I7" --status "Parado"
confere "$codigo" 1 "GraphQL: Status que não existe sai com 1"
contem "$erros" "o Status não tem a opção Parado" "GraphQL: Status que não existe diz o motivo"
nao_contem "$chamadas" "users/dono" "GraphQL: Status que não existe não cai na REST"

# --- GraphQL no limite: cai na REST
padrao; LIMITE=tudo; export LIMITE
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 0 "limite do GraphQL: sai com 0 pela REST"
contem "$saida" "No Project 8: $I7" "limite: diz o Project"
contem "$saida" "Status: Em revisão" "limite: diz o Status"
contem "$erros" "limite de requisições" "limite: avisa que usou a REST"
contem "$erros" "status da própria issue (In review)" "limite: avisa que o status nativo da issue ficou pendente"
confere "$(corpo PATCH)" '{"fields":[{"id":4590,"value":"opB"}]}' "limite: o PATCH leva o id do campo como número e a opção"
contem "$chamadas" "PATCH users/dono/projectsV2/8/items/111" "limite: o PATCH vai ao item achado"
nao_contem "$chamadas" "POST" "limite: item que já está no Project não é incluído de novo"

roda --issue "$P9" --status "Concluído"
confere "$codigo" 1 "limite: opção que não existe sai com 1"

padrao; LIMITE=tudo; export LIMITE
roda --issue "$P9" --status "Em revisão"
confere "$codigo" 0 "limite, PR: sai com 0"
nao_contem "$erros" "status da própria issue" "limite, PR: sem aviso do status nativo"
contem "$chamadas" "POST users/dono/projectsV2/8/items" "limite, PR fora do Project: inclui o item"
confere "$(corpo POST)" '{"type":"PullRequest","owner":"dono","repo":"repo-x","number":9}' "limite, PR: o POST leva tipo, dono, repositório e número"
contem "$chamadas" "PATCH users/dono/projectsV2/8/items/222" "limite: o PATCH usa o id do item recém-incluído"

printf '%s\n' '[]' >"$falso/itens.json"
roda --issue "$I7" --status "A fazer"
confere "$(corpo POST)" '{"type":"Issue","owner":"dono","repo":"repo-x","number":7}' "limite, issue fora do Project: o POST leva tipo Issue"

printf '%s\n' '[]' >"$falso/itens.json"
POST_SEM_ID=1; export POST_SEM_ID
roda --issue "$I7" --status "A fazer"
confere "$codigo" 1 "limite, o POST não devolve o id do item: sai com 1"
unset POST_SEM_ID

printf '%s\n' '[{"id":1,"content":{"html_url":"https://github.com/dono/repo-x/issues/1"}}]' '[{"id":111,"content":{"html_url":"https://github.com/dono/repo-x/issues/7"}}]' >"$falso/itens.json"
roda --issue "$I7" --status "A fazer"
nao_contem "$chamadas" "POST" "limite: acha o item na segunda página"
contem "$chamadas" "--paginate users/dono/projectsV2/8/items" "limite: pede os itens com --paginate"
contem "$chamadas" "items/111" "limite: usa o item da segunda página"

padrao; LIMITE=tudo; export LIMITE
printf '%s\n' '[{"id":4590,"name":"Status","options":[{"id":"opB","name":"Em revisão"}]}]' >"$falso/campos.json"
roda --issue "$I7" --status "Em revisão"
confere "$(corpo PATCH)" '{"fields":[{"id":4590,"value":"opB"}]}' "limite: aceita opção com nome em texto simples"

padrao; LIMITE=tudo; export LIMITE
roda --issue "$I7"
confere "$saida" "No Project 8: $I7" "limite sem --status: só põe no Project"
nao_contem "$chamadas" "PATCH" "limite sem --status: não altera o Status"

roda --issue "$I7" --status ""
nao_contem "$chamadas" "PATCH" "limite com --status vazio: não altera o Status"
confere "$codigo" 0 "limite com --status vazio: sai com 0"

padrao; LIMITE=tudo; export LIMITE; DONO_TIPO=Organization
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 0 "limite, dono organização: sai com 0"
contem "$chamadas" "orgs/dono/projectsV2" "limite, dono organização: usa orgs/"
nao_contem "$chamadas" "users/dono/projectsV2" "limite, dono organização: não usa users/"

DONO_TIPO=Bot
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 1 "limite, dono de tipo desconhecido: sai com 1"

# --- o limite chega no meio do caminho: o que o GraphQL já fez não é repetido na saída
padrao; LIMITE_APOS=1; export LIMITE_APOS
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 0 "limite na segunda chamada: sai com 0 pela REST"
confere "$(printf '%s\n' "$saida" | grep -c 'No Project')" 1 "limite na segunda chamada: a linha do Project sai uma vez só"

padrao; LIMITE_APOS=4; export LIMITE_APOS
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 0 "limite no item-edit: sai com 0 pela REST"
confere "$(printf '%s\n' "$saida" | grep -c 'Status: Em revisão')" 1 "limite no item-edit: o Status sai uma vez só"

# --- achar o Project pelo nome do repositório
padrao; LIMITE=tudo; export LIMITE
printf '%s\n' '[{"number":9,"title":"outro"}]' >"$falso/projetos.json"
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 1 "limite, nenhum Project com o nome do repositório: sai com 1"
contem "$erros" "use --projeto" "limite, nenhum Project: manda usar --projeto"

printf '%s\n' '[{"number":9,"title":"outro"}]' '[{"number":8,"title":"repo-x"}]' >"$falso/projetos.json"
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 0 "limite, o Project do repositório na segunda página da lista: sai com 0"
contem "$chamadas" "--paginate users/dono/projectsV2?per_page=100" "limite: pede a lista de Projects com --paginate"
contem "$chamadas" "projectsV2/8/items" "limite, Project da segunda página: usa o número 8"
printf '%s\n' '[{"number":9,"title":"outro"}]' >"$falso/projetos.json"

roda --issue "$I7" --status "Em revisão" --projeto 8
confere "$codigo" 0 "limite com --projeto: não precisa achar o Project pelo nome"
nao_contem "$chamadas" "projectsV2?per_page=100 " "limite com --projeto: não lista os Projects"

printf '%s\n' '[{"number":8,"title":"repo-x"},{"number":10,"title":"repo-x"}]' >"$falso/projetos.json"
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 1 "limite, dois Projects com o mesmo nome: sai com 1"
contem "$erros" "8 10" "limite, dois Projects com o mesmo nome: lista os números"

roda --issue "$I7" --status "Em revisão" --projeto "8 oops"
confere "$codigo" 1 "limite, --projeto que não é número: sai com 1"

# --- o que conta como limite: o texto "rate limit" em qualquer caixa; outro erro que cita "limit" não conta
padrao; ERRO_GQL="GraphQL: Rate Limit exceeded"; export ERRO_GQL
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 0 "Rate Limit com maiúsculas: cai na REST"
ERRO_GQL="GraphQL: You have exceeded a secondary rate limit"; export ERRO_GQL
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 0 "limite secundário também cai na REST"
ERRO_GQL="GraphQL: o campo first tem limit entre 1 e 100"; export ERRO_GQL
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 1 "erro que só cita limit, sem ser limite de requisições: sai com 1"
nao_contem "$chamadas" "users/dono" "erro que só cita limit: não cai na REST"

# --- limite só na última chamada (status nativo da issue): não repete na REST e só avisa
padrao; LIMITE_APOS=7; export LIMITE_APOS
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 0 "limite só no status nativo da issue: sai com 0"
contem "$erros" "não consegui definir o status da issue (In review)" "limite só no status nativo: avisa que ficou pendente"
nao_contem "$chamadas" "users/dono" "limite só no status nativo: não cai na REST"

# --- o aviso mostra a mensagem do GraphQL
padrao; LIMITE=tudo; export LIMITE
roda --issue "$I7" --status "Em revisão"
contem "$erros" "API rate limit already exceeded" "o aviso traz a mensagem do GraphQL"

# --- a REST também falha: erro, nunca 0
for ponto in dono projetos itens campos patch; do
  padrao; LIMITE=tudo; export LIMITE; REST_FALHA=$ponto; export REST_FALHA
  roda --issue "$I7" --status "Em revisão"
  confere "$codigo" 1 "limite e REST falhando em $ponto: sai com 1"
done
padrao; LIMITE=tudo; export LIMITE; REST_FALHA=post; export REST_FALHA
printf '%s\n' '[]' >"$falso/itens.json"
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 1 "limite e REST falhando em post: sai com 1"

padrao; LIMITE=tudo; export LIMITE
printf '%s\n' 'isto não é json' >"$falso/campos.json"
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 1 "limite, campos que não são JSON: sai com 1"
printf '%s\n' '[{"id":"PVTSSF_x","name":"Status","options":[{"id":"opB","name":{"raw":"Em revisão"}}]}]' >"$falso/campos.json"
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 1 "limite, id do campo Status que não é número: sai com 1"
printf '%s\n' '[{"id":1,"name":"Prioridade","options":[]}]' >"$falso/campos.json"
roda --issue "$I7" --status "Em revisão"
confere "$codigo" 1 "limite, Project sem o campo Status: sai com 1"

padrao; LIMITE=tudo; export LIMITE
roda --issue "https://github.com/dono/repo-x/commit/7" --status "Em revisão"
confere "$codigo" 1 "limite, URL que não é issue nem PR e não está no Project: sai com 1"

# --- erros de uso e de ferramenta
padrao
roda
confere "$codigo" 1 "sem --issue: sai com 1"
roda --issue ""
confere "$codigo" 1 "--issue vazio: sai com 1"
roda --coisa
confere "$codigo" 1 "opção desconhecida: sai com 1"

sem_jq=$(mktemp -d)
cp "$falso/gh" "$sem_jq/gh"
PATH="$sem_jq" /bin/sh "$cmd" --issue "$I7" --status "Em revisão" >/dev/null 2>&1
confere "$?" 1 "sem jq: sai com 1"
rm -rf "$sem_jq"

sem_gh=$(mktemp -d)
for f in jq grep cat rm dirname mktemp head; do p=$(command -v "$f") && ln -s "$p" "$sem_gh/$f"; done
saida=$(PATH="$sem_gh" /bin/sh "$cmd" --issue "$I7" --status "Em revisão" 2>&1); codigo=$?
confere "$codigo" 1 "sem gh: sai com 1"
contem "$saida" "gh não encontrado" "sem gh: diz que o gh não foi encontrado"
rm -rf "$sem_gh"

sem_mktemp=$(mktemp -d)
cp "$falso/gh" "$sem_mktemp/gh"
printf '#!/bin/sh\nexit 1\n' >"$sem_mktemp/mktemp"; chmod +x "$sem_mktemp/mktemp"
for f in jq grep cat rm dirname head; do p=$(command -v "$f") && ln -s "$p" "$sem_mktemp/$f"; done
saida=$(PATH="$sem_mktemp" /bin/sh "$cmd" --issue "$I7" --status "Em revisão" 2>&1); codigo=$?
confere "$codigo" 1 "mktemp que falha: sai com 1, e não 0"
contem "$saida" "pasta temporária" "mktemp que falha: diz que não conseguiu criar a pasta"
rm -rf "$sem_mktemp"

if [ "$falhas" -ne 0 ]; then printf '%s caso(s) falharam\n' "$falhas"; exit 1; fi
echo "Todos os casos passaram"
