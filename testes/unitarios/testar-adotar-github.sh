#!/bin/sh
# Testa o adotar-github.sh com o gh simulado (o jq é o de verdade), e a opção --manter-extras do
# aplicar-rotulos.sh.
# Uso: sh testes/unitarios/testar-adotar-github.sh
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
skills="$raiz/codigos-fontes/plugins/base/skills"
script="$skills/github-adotar-repositorio/adotar-github.sh"
rotulos="$skills/github-criar-repositorio/rotulos"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

mkdir "$tmp/bin"
cat >"$tmp/bin/gh" <<'FIM'
#!/bin/sh
# Variáveis: FALHAR (trecho do comando que deve falhar), PRIVADO, APAGAR, ALERTAS, PROJETOS, REGRAS, EXIGIDAS, SEGUNDA (segunda página dos rulesets, só com --paginate)
printf '%s\n' "$*" >>"$CHAMADAS"
case "$*" in *"${FALHAR:-nada a falhar}"*) echo "HTTP 500" >&2; exit 1 ;; esac
case "$*" in
  "label list"*) cat "$ROTULOS_ATUAIS" ;;
  "issue list"* | "pr list"*) echo 0 ;;
  "label "*) ;;
  *labels*) cat "$ROTULOS_ATUAIS" ;;
  "api graphql"*) echo "${PROJETOS:-0}" ;;
  *vulnerability-alerts) [ "${ALERTAS:-nao}" = sim ] || { echo "HTTP 404" >&2; exit 1; } ;;
  *rulesets/7) printf '{"rules":[{"type":"deletion"}%s]}\n' "${EXIGIDAS:-}" ;;
  *rulesets | *"rulesets?"*) printf '%s\n' "${REGRAS:-[]}"; case "$*" in *--paginate*) printf '%s\n' "${SEGUNDA:-}" ;; esac ;;
  *) printf '{"private":%s,"delete_branch_on_merge":%s,"topics":["a","b"]}\n' "${PRIVADO:-false}" "${APAGAR:-false}" ;;
esac
FIM
chmod +x "$tmp/bin/gh"
export CHAMADAS="$tmp/chamadas" ROTULOS_ATUAIS="$tmp/atuais"
roda() { PATH="$tmp/bin:$PATH" sh "$script" "$@" 2>"$tmp/erro"; }
sai() { if roda "$@" >/dev/null; then echo 0; else echo 1; fi; }
item() { awk -F '\t' -v i="$1" '$1 == i { print $2 }' "$tmp/saida"; }

protegida='[{"id":3,"name":"Outra"},{"id":7,"name":"Proteção da main"}]'
exige() {
  printf ',{"type":"required_status_checks","parameters":{"required_status_checks":['
  v=""; for c in "$@"; do printf '%s{"context":"%s"}' "$v" "$c"; v=,; done
  printf ']}}'
}

printf 'bug\n' >"$ROTULOS_ATUAIS"
roda dono/repo >"$tmp/saida"
total=$(cat "$rotulos/comum.tsv" "$rotulos/sem-tipo.tsv" | grep -c .)
confere "$(item rotulo-falta | wc -l | tr -d ' ')" "$total" "todos os rótulos do padrão faltam"
confere "$(item rotulo-fora)" bug "rótulo fora do padrão"
confere "$(item project) $(item apagar-branch) $(item alertas) $(item protecao) $(item topicos)" "falta falta falta falta 2" "repositório fora do padrão"
confere "$(grep -c -E -- '-X (PUT|POST|PATCH|DELETE)|label (create|delete)' "$CHAMADAS" || true)" 0 "o plano só lê"

cat "$rotulos/comum.tsv" "$rotulos/sem-tipo.tsv" | cut -f1 >"$ROTULOS_ATUAIS"
PATH="$tmp/bin:$PATH" PROJETOS=1 APAGAR=true ALERTAS=sim REGRAS="$protegida" EXIGIDAS="$(exige 'estrutura / estrutura' 'changelog / conferir' 'changelog / milestone')" sh "$script" dono/repo >"$tmp/saida"
confere "$(grep -c '^rotulo' "$tmp/saida" || true)" 0 "no padrão: nenhum rótulo a mudar"
confere "$(item project) $(item apagar-branch) $(item alertas) $(item protecao)" "ligado ligado ligado ligada" "repositório no padrão"
confere "$(item checagem-falta | grep -c . || true)" 0 "no padrão: nenhuma checagem falta"
PATH="$tmp/bin:$PATH" REGRAS="$protegida" sh "$script" dono/repo livro/quarto >"$tmp/saida"
confere "$(item protecao) $(item checagem-falta | grep -c .)" "ligada 9" "proteção sem checagem: mostra as comuns e as do tipo"
PATH="$tmp/bin:$PATH" REGRAS="$protegida" EXIGIDAS="$(exige 'changelog / conferir' 'meu ci / ci')" sh "$script" dono/repo backend/dotnet >"$tmp/saida"
confere "$(item checagem-falta | paste -sd ';' -)" "estrutura / estrutura;changelog / milestone;ci / ci" "proteção com parte das checagens: mostra só as que faltam, pelo nome inteiro"
PATH="$tmp/bin:$PATH" REGRAS='[{"id":3,"name":"Outra"}]' sh "$script" dono/repo >"$tmp/saida"
confere "$(item protecao) $(item checagem-falta | grep -c . || true)" "falta 0" "sem a proteção, as checagens não são listadas à parte"
PATH="$tmp/bin:$PATH" REGRAS='[{"id":3,"name":"Outra"}]' SEGUNDA='[{"id":7,"name":"Proteção da main"}]' sh "$script" dono/repo >"$tmp/saida"
confere "$(item protecao)" ligada "proteção na segunda página: é achada"
PATH="$tmp/bin:$PATH" PRIVADO=true sh "$script" dono/repo >"$tmp/saida"
confere "$(item protecao)" "não se aplica (privado)" "privado não tem ruleset no plano Free"

confere "$(PATH="$tmp/bin:$PATH" REGRAS="$protegida" FALHAR=rulesets/7 sh "$script" dono/repo >/dev/null 2>&1 && echo 0 || echo 1)" 1 "falha ao ler a proteção: erro"
confere "$(PATH="$tmp/bin:$PATH" REGRAS="$protegida" sh "$script" dono/repo repositorio-central >/dev/null 2>&1 && echo 0 || echo 1)" 1 "tipo sem lista de checagens: erro"
confere "$(PATH="$tmp/bin:$PATH" REGRAS="não é JSON" sh "$script" dono/repo >/dev/null 2>&1 && echo 0 || echo 1)" 1 "lista de rulesets ilegível: erro"
confere "$(PATH="$tmp/bin:$PATH" REGRAS="$protegida" EXIGIDAS="não é JSON" sh "$script" dono/repo >/dev/null 2>&1 && echo 0 || echo 1)" 1 "proteção ilegível: erro"
for falha in "repos/dono/repo --" labels "api graphql" vulnerability-alerts rulesets; do
  [ "$falha" != "repos/dono/repo --" ] || falha="api repos/dono/repo"
  : >"$CHAMADAS"
  confere "$(PATH="$tmp/bin:$PATH" FALHAR="$falha" sh "$script" dono/repo >/dev/null 2>&1 && echo 0 || echo 1)" 1 "falha em $falha: erro"
  confere "$(grep -c -- "$falha" "$CHAMADAS" | awk '$1 > 0 { print "chamado" }')" chamado "falha em $falha: a ferramenta foi chamada"
done
confere "$(PATH="$tmp/bin:$PATH" APAGAR=null sh "$script" dono/repo >/dev/null 2>&1 && echo 0 || echo 1)" 1 "sem permissão para ler as configurações: erro"
confere "$(sai dono/repo tipo/nenhum)" 1 "tipo desconhecido: erro"

printf 'bug\n' >"$ROTULOS_ATUAIS"
roda dono/repo frontend/node >"$tmp/saida"
confere "$(item rotulo-falta | LC_ALL=C sort | uniq -d | wc -l | tr -d ' ')" 0 "rótulo que está no comum e no tipo sai uma vez"
confere "$(item rotulo-falta | grep -c . )" "$(cat "$rotulos/comum.tsv" "$rotulos/frontend/node.tsv" | cut -f1 | grep . | LC_ALL=C sort -u | wc -l | tr -d ' ')" "nenhum rótulo some ao tirar os repetidos"

aplicar="$skills/github-criar-repositorio/aplicar-rotulos.sh"
printf 'meu rótulo\n' >"$ROTULOS_ATUAIS"
: >"$CHAMADAS"; PATH="$tmp/bin:$PATH" sh "$aplicar" --manter-extras dono/repo sem-tipo >/dev/null 2>&1
confere "$(grep -c '^label create' "$CHAMADAS")" "$total" "--manter-extras cria os rótulos"
confere "$(grep -c '^label delete' "$CHAMADAS" || true)" 0 "--manter-extras não apaga"
primeiro=$(head -1 "$rotulos/comum.tsv" | cut -f1); printf '%s\n' "$primeiro" >"$ROTULOS_ATUAIS"
: >"$CHAMADAS"; PATH="$tmp/bin:$PATH" sh "$aplicar" --manter-extras dono/repo sem-tipo >/dev/null 2>&1
confere "$(grep -c '^label create' "$CHAMADAS")" "$((total - 1))" "--manter-extras não reescreve o rótulo que já existe"
printf 'meu rótulo\n' >"$ROTULOS_ATUAIS"
: >"$CHAMADAS"; PATH="$tmp/bin:$PATH" sh "$aplicar" dono/repo sem-tipo >/dev/null 2>&1
confere "$(grep -c '^label delete' "$CHAMADAS")" 1 "sem a opção, o comportamento antigo continua"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
