#!/bin/sh
# Protege a branch padrão (main) com um ruleset do GitHub chamado "Proteção da main":
# - mudança só por PR, com as conversas resolvidas e revisões antigas descartadas a cada push;
# - sem push forçado e sem apagar a branch;
# - checagens de CI obrigatórias, se informadas.
# Aprovações exigidas: 0 por padrão, porque o GitHub não deixa o autor aprovar o próprio PR.
# Com --aprovacoes 1, o dono do repositório (admin) pode mesclar pelo bypass do ruleset.
# Pode rodar de novo: atualiza o ruleset se ele já existir.
# Requer GitHub Pro (ou repositório público): no plano Free, repositório privado não aceita rulesets.
# POSIX sh. Requer gh e jq.
#
# Uso: aplicar-protecao.sh DONO/REPO [--aprovacoes N] [--checagem NOME]...
# Sai com 3 se o plano da conta não permitir a proteção.

set -eu

erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }

[ $# -ge 1 ] || erro "uso: aplicar-protecao.sh DONO/REPO [--aprovacoes N] [--checagem NOME]..."
repo=$1; shift
aprovacoes=0 checagens=""
while [ $# -gt 0 ]; do
  case "$1" in
    --aprovacoes) aprovacoes=${2-}; shift 2 ;;
    --checagem) checagens="$checagens${2-}
"; shift 2 ;;
    *) erro "opção desconhecida: $1" ;;
  esac
done
case "$aprovacoes" in
  ''|*[!0-9]*) erro "--aprovacoes deve ser um número" ;;
esac
command -v jq >/dev/null 2>&1 || erro "jq não encontrado"

nome="Proteção da main"
corpo=$(printf '%s' "$checagens" | jq -R . | jq -s --arg nome "$nome" --argjson aprov "$aprovacoes" '
  map(select(length > 0)) as $checks
  | {
      name: $nome,
      target: "branch",
      enforcement: "active",
      conditions: {ref_name: {include: ["~DEFAULT_BRANCH"], exclude: []}},
      bypass_actors: (if $aprov > 0 then [{actor_id: 5, actor_type: "RepositoryRole", bypass_mode: "pull_request"}] else [] end),
      rules: ([
        {type: "deletion"},
        {type: "non_fast_forward"},
        {type: "pull_request", parameters: {
          required_approving_review_count: $aprov,
          dismiss_stale_reviews_on_push: true,
          require_code_owner_review: false,
          require_last_push_approval: false,
          required_review_thread_resolution: true,
          allowed_merge_methods: ["merge", "squash", "rebase"]
        }}
      ] + (if ($checks | length) > 0 then [{type: "required_status_checks", parameters: {
          strict_required_status_checks_policy: true,
          required_status_checks: ($checks | map({context: .}))
        }}] else [] end))
    }')

if ! existentes=$(gh api "repos/$repo/rulesets" 2>&1); then
  case "$existentes" in
    *"Upgrade to GitHub Pro"*)
      printf 'aviso: o plano Free não protege branch de repositório privado. Assine o GitHub Pro ou deixe o repositório público; enquanto isso, o hook bloquear-push-na-main impede push direto na main pelo Claude.\n' >&2
      exit 3 ;;
    *) erro "não consegui ler os rulesets: $existentes" ;;
  esac
fi
id=$(printf '%s' "$existentes" | jq -r --arg n "$nome" '.[] | select(.name == $n) | .id' | head -n 1)
if [ -n "$id" ]; then
  printf '%s' "$corpo" | gh api -X PUT "repos/$repo/rulesets/$id" --input - >/dev/null
else
  printf '%s' "$corpo" | gh api -X POST "repos/$repo/rulesets" --input - >/dev/null
fi
printf 'Branch padrão protegida: %s (aprovações exigidas: %s)\n' "$repo" "$aprovacoes"
