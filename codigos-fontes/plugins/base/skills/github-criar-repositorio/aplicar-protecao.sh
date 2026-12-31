#!/bin/sh
# Protege a branch padrão (main) com um ruleset do GitHub chamado "Proteção da main":
# - mudança só por PR, com as conversas resolvidas e revisões antigas descartadas a cada push;
# - sem push forçado e sem apagar a branch;
# - checagens de CI obrigatórias: as informadas, as do tipo do repositório (checagens/comum.txt e checagens/TIPO.txt) e
#   as que o ruleset já exige. Só --tirar-checagem tira uma, e a que não é exigida é recusada.
# A checagem nova tem de vir do GitHub Actions e não pede a branch atualizada com a main; a que já existe fica como está.
# Exigir uma checagem que não roda em todo PR trava o merge.
# Aprovações exigidas: 0 no ruleset novo, porque o GitHub não deixa o autor aprovar o próprio PR.
# Com --aprovacoes 1, o dono do repositório (admin) pode mesclar pelo bypass do ruleset, que --aprovacoes 0 tira de novo.
# Pode rodar de novo: num ruleset que já existe, acrescenta o que falta e mantém o resto como está (opções das regras,
# outras regras, exceções e branches). Só muda o que uma opção pedir, e deixa o ruleset ativo.
# Requer GitHub Pro (ou repositório público): no plano Free, repositório privado não aceita rulesets.
# POSIX sh. Requer gh e jq.
#
# Uso: aplicar-protecao.sh DONO/REPO [--aprovacoes N] [--tipo TIPO] [--checagem NOME]... [--tirar-checagem NOME]...
#   TIPO: backend/dotnet | frontend/node | livro/quarto | sem-tipo (só as comuns)
# Sai com 3 se o plano da conta não permitir a proteção.

set -eu

erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }

[ $# -ge 1 ] || erro "uso: aplicar-protecao.sh DONO/REPO [--aprovacoes N] [--tipo TIPO] [--checagem NOME]... [--tirar-checagem NOME]..."
repo=$1; shift
aprovacoes="" checagens="" tirar=""
listas=$(CDPATH='' cd -- "$(dirname -- "$0")/checagens" && pwd)
while [ $# -gt 0 ]; do
  [ -n "${2-}" ] || erro "falta o valor de $1"
  case "$1" in
    --aprovacoes) aprovacoes=$2 ;;
    --tipo)
      case "$2" in
        sem-tipo) do_tipo=$(cat "$listas/comum.txt") ;;
        *..* | comum) erro "tipo desconhecido: $2" ;;
        *)
          [ -f "$listas/$2.txt" ] || erro "tipo desconhecido: $2"
          do_tipo=$(cat "$listas/comum.txt" "$listas/$2.txt") ;;
      esac
      checagens="$checagens$do_tipo
" ;;
    --checagem) checagens="$checagens$2
" ;;
    --tirar-checagem) tirar="$tirar$2
" ;;
    *) erro "opção desconhecida: $1" ;;
  esac
  shift 2
done
case "$aprovacoes" in
  *[!0-9]*) erro "--aprovacoes deve ser um número" ;;
esac
command -v jq >/dev/null 2>&1 || erro "jq não encontrado"

nome="Proteção da main"
if ! existentes=$(gh api --paginate "repos/$repo/rulesets?per_page=100" 2>&1); then
  case "$existentes" in
    *"Upgrade to GitHub Pro"*)
      printf 'aviso: o plano Free não protege branch de repositório privado. Assine o GitHub Pro ou deixe o repositório público; enquanto isso, o hook bloquear-push-na-main impede push direto na main pelo Claude.\n' >&2
      exit 3 ;;
    *) erro "não consegui ler os rulesets: $existentes" ;;
  esac
fi
id=$(printf '%s' "$existentes" | jq -r --arg n "$nome" 'first(.[] | select(.name == $n) | .id) // empty') ||
  erro "não entendi a lista de rulesets"
atual='{"rules":[]}'
if [ -n "$id" ]; then
  atual=$(gh api "repos/$repo/rulesets/$id") || erro "não consegui ler o ruleset atual"
fi

corpo=$(printf '%s' "$atual" | jq --arg nome "$nome" --arg aprov "$aprovacoes" --arg novas "$checagens" --arg tirar "$tirar" '
  def linhas: split("\n") | map(select(length > 0));
  (first(.rules[] | select(.type == "required_status_checks") | .parameters)
    // {strict_required_status_checks_policy: false, required_status_checks: []}) as $exigencia
  | $exigencia.required_status_checks as $antigas
  | ($tirar | linhas) as $tirar
  | ($tirar - ($antigas | map(.context))) as $erradas
  | if ($erradas | length) > 0 then error("não é exigida: \($erradas | join("; "))") else . end
  | (reduce ($novas | linhas[]) as $c ($antigas;
      if any(.[]; .context == $c) then . else . + [{context: $c, integration_id: 15368}] end)
    | map(select(.context as $c | $tirar | index([$c]) | not))) as $checagens
  | [
      {type: "deletion"},
      {type: "non_fast_forward"},
      {type: "pull_request", parameters: {
        required_approving_review_count: 0,
        dismiss_stale_reviews_on_push: true,
        require_code_owner_review: false,
        require_last_push_approval: false,
        required_review_thread_resolution: true,
        allowed_merge_methods: ["merge", "squash", "rebase"]
      }}
    ] as $padrao
  | (.rules | map(select(.type != "required_status_checks"))) as $mantidas
  | {ref_name: {include: (.conditions.ref_name.include // []), exclude: (.conditions.ref_name.exclude // [])}} as $condicoes
  | if any($condicoes.ref_name.exclude[]; IN("~DEFAULT_BRANCH", "refs/heads/main")) then error("o ruleset deixa a main de fora (exclude); corrija no GitHub") else . end
  | {
      name: $nome,
      target: "branch",
      enforcement: "active",
      conditions: ($condicoes | if any(.ref_name.include[]; IN("~DEFAULT_BRANCH", "~ALL")) then . else .ref_name.include += ["~DEFAULT_BRANCH"] end),
      bypass_actors: ((.bypass_actors // [])
        | if ($aprov | tonumber? // 0) > 0 and (any(.[]; .actor_type == "RepositoryRole" and .actor_id == 5) | not)
          then . + [{actor_id: 5, actor_type: "RepositoryRole", bypass_mode: "pull_request"}]
          elif ($aprov | tonumber? // 1) == 0
          then map(select([.actor_id, .actor_type, .bypass_mode] != [5, "RepositoryRole", "pull_request"])) else . end),
      rules: (($mantidas + ($padrao | map(select(.type as $t | $mantidas | any(.[]; .type == $t) | not))))
        | map(if .type == "pull_request" and $aprov != "" then .parameters.required_approving_review_count = ($aprov | tonumber) else . end)
        + (if ($checagens | length) > 0
           then [{type: "required_status_checks", parameters: ($exigencia + {required_status_checks: $checagens})}]
           else [] end))
    }') || erro "não consegui montar o ruleset; nada mudou no GitHub"

if [ -n "$id" ]; then
  printf '%s' "$corpo" | gh api -X PUT "repos/$repo/rulesets/$id" --input - >/dev/null
else
  printf '%s' "$corpo" | gh api -X POST "repos/$repo/rulesets" --input - >/dev/null
fi
printf 'Branch padrão protegida: %s\n' "$repo"
printf '%s\n%s\n' "$atual" "$corpo" | jq -rs '
  def nomes: [.rules[] | select(.type == "required_status_checks") | .parameters.required_status_checks[].context];
  def lista: if length > 0 then join("; ") else "nenhuma" end;
  (.[0] | nomes) as $antes | (.[1] | nomes) as $depois
  | "Aprovações exigidas: \(.[1].rules[] | select(.type == "pull_request") | .parameters.required_approving_review_count)",
    "Exceções: \(.[1].bypass_actors | map("\(.actor_type) \(.actor_id) (\(.bypass_mode))") | lista)",
    "Checagens mantidas: \($antes - ($antes - $depois) | lista)",
    "Checagens novas: \($depois - $antes | lista)",
    "Checagens tiradas: \($antes - $depois | lista)"'
