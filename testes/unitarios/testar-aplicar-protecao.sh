#!/bin/sh
# Testa o aplicar-protecao.sh com o gh simulado (o jq é o de verdade): o que ele grava no ruleset, o que mantém do
# que já existe e o que recusa. Confere também que cada lista de checagens traz as que os workflows do modelo de repositório rodam
# em todo PR; não vê se o GitHub dá a elas esse nome, o que só um PR de verdade mostra.
# Uso: sh testes/unitarios/testar-aplicar-protecao.sh
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
base="$raiz/codigos-fontes/plugins/base"
kit="$base/skills/github-criar-repositorio"
script="$kit/aplicar-protecao.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

mkdir "$tmp/bin"
cat >"$tmp/bin/gh" <<'FIM_GH'
#!/bin/sh
# Variáveis: LISTA e ATUAL (arquivos com as respostas), SEGUNDA (segunda página da lista, só com --paginate), FALHAR (trecho do comando que deve falhar), MENSAGEM
printf '%s\n' "$*" >>"$CHAMADAS"
case "$*" in *"${FALHAR:-nada a falhar}"*) echo "${MENSAGEM:-HTTP 500}" >&2; exit 1 ;; esac
case "$*" in
  *"-X P"*) cat >"$GRAVADO" ;;
  *rulesets/7) cat "$ATUAL" ;;
  *rulesets | *"rulesets?"*) cat "$LISTA"; case "$*" in *--paginate*) printf '%s\n' "${SEGUNDA:-}" ;; esac ;;
esac
FIM_GH
chmod +x "$tmp/bin/gh"
export CHAMADAS="$tmp/chamadas" GRAVADO="$tmp/gravado" LISTA="$tmp/lista" ATUAL="$tmp/atual"
roda() {
  : >"$CHAMADAS"; rm -f "$GRAVADO"
  s=0; PATH="$tmp/bin:$PATH" sh "$script" "$@" >"$tmp/saida" 2>"$tmp/erro" || s=$?
}
exigidas() { jq -r '[.rules[] | select(.type == "required_status_checks") | .parameters.required_status_checks[] | "\(.context)@\(.integration_id // "-")"] | join(";")' "$GRAVADO"; }
estrita() { jq -r '.rules[] | select(.type == "required_status_checks") | .parameters.strict_required_status_checks_policy' "$GRAVADO"; }
tipos() { jq -r '[.rules[].type] | join(" ")' "$GRAVADO"; }
gravou() { if [ -e "$GRAVADO" ]; then echo sim; else echo não; fi; }
metodo() { sed -n 's/.*-X \(P[A-Z]*\) \([^ ]*\).*/\1 \2/p' "$CHAMADAS"; }

# Sem ruleset
printf '[{"id":3,"name":"Outra regra"}]\n' >"$LISTA"
roda dono/repo
confere "$s $(metodo) $(tipos)" "0 POST repos/dono/repo/rulesets deletion non_fast_forward pull_request" "sem ruleset nem checagem: cria com as três regras"
confere "$(jq -c '[.name, .target, .enforcement, .conditions.ref_name.include, .bypass_actors]' "$GRAVADO")" '["Proteção da main","branch","active",["~DEFAULT_BRANCH"],[]]' "o ruleset protege a branch padrão, sem exceção"
confere "$(jq -cS '.rules[2].parameters' "$GRAVADO")" '{"allowed_merge_methods":["merge","squash","rebase"],"dismiss_stale_reviews_on_push":true,"require_code_owner_review":false,"require_last_push_approval":false,"required_approving_review_count":0,"required_review_thread_resolution":true}' "as opções da regra de PR do ruleset novo"
roda dono/repo --checagem validar --checagem "changelog / conferir"
confere "$s $(metodo) $(exigidas) $(estrita)" "0 POST repos/dono/repo/rulesets validar@15368;changelog / conferir@15368 false" "checagem informada: do GitHub Actions, sem pedir a branch atualizada"
roda dono/repo --aprovacoes 1
confere "$(jq -c '[.bypass_actors, .rules[2].parameters.required_approving_review_count]' "$GRAVADO")" '[[{"actor_id":5,"actor_type":"RepositoryRole","bypass_mode":"pull_request"}],1]' "com aprovação, o administrador mescla pela exceção"

# Com ruleset, sem checagens
printf '[{"id":3,"name":"Outra regra"},{"id":7,"name":"Proteção da main"}]\n' >"$LISTA"
printf '{"rules":[{"type":"deletion"},{"type":"non_fast_forward"},{"type":"pull_request","parameters":{"required_approving_review_count":2}}]}\n' >"$ATUAL"
roda dono/repo
confere "$s $(metodo) $(tipos)" "0 PUT repos/dono/repo/rulesets/7 deletion non_fast_forward pull_request" "ruleset sem checagem: atualiza, sem inventar checagem nem repetir regra"
confere "$(jq '.rules[2].parameters.required_approving_review_count' "$GRAVADO")" 2 "as aprovações que o ruleset já exige ficam"
confere "$(grep -c '^Checagens .*: nenhuma$' "$tmp/saida" || true) $(grep -c '^Aprovações exigidas: 2$' "$tmp/saida" || true)" "3 1" "a saída diz que não há checagem e quantas aprovações ficaram"

# Com ruleset e checagens a manter
printf '{"rules":[{"type":"deletion"},{"type":"required_signatures"},{"type":"required_status_checks","parameters":{"strict_required_status_checks_policy":true,"do_not_enforce_on_create":true,"required_status_checks":[{"context":"validar","integration_id":99},{"context":"solta"}]}}]}\n' >"$ATUAL"
roda dono/repo
confere "$s $(exigidas) $(estrita)" "0 validar@99;solta@- true" "sem informar checagem: mantém as que havia, com a origem e a branch atualizada"
confere "$(jq '.rules[] | select(.type == "required_status_checks") | .parameters.do_not_enforce_on_create' "$GRAVADO")" true "mantém as outras opções da exigência"
confere "$(tipos)" "deletion required_signatures non_fast_forward pull_request required_status_checks" "mantém a regra que não é do padrão"
confere "$(grep '^Checagens' "$tmp/saida" | paste -sd '|' -)" "Checagens mantidas: validar; solta|Checagens novas: nenhuma|Checagens tiradas: nenhuma" "a saída diz quais checagens ficaram"
roda dono/repo --checagem nova --checagem validar
confere "$(exigidas) $(estrita)" "validar@99;solta@-;nova@15368 true" "checagem informada soma às que havia, sem repetir"
roda dono/repo --checagem nova --tirar-checagem solta
confere "$(grep '^Checagens' "$tmp/saida" | paste -sd '|' -)" "Checagens mantidas: validar|Checagens novas: nova|Checagens tiradas: solta" "a saída separa as mantidas, as novas e as tiradas"
roda dono/repo --tirar-checagem validar
confere "$(exigidas)" "solta@-" "--tirar-checagem tira só a pedida"
roda dono/repo --tirar-checagem validar --tirar-checagem solta
confere "$(tipos)" "deletion required_signatures non_fast_forward pull_request" "tiradas todas, a exigência some"
roda dono/repo --tirar-checagem val
confere "$s $(gravou) $(grep -c 'não é exigida: val' "$tmp/erro" || true)" "1 não 1" "tirar a que não é exigida: erro, sem gravar"

# Ruleset com escolhas próprias: ficam como estão
guardado=$(cat "$ATUAL")
cat >"$ATUAL" <<'FIM_JSON'
{"enforcement":"disabled","conditions":{"ref_name":{"include":["~DEFAULT_BRANCH","refs/heads/release"],"exclude":["refs/heads/x"]}},
 "bypass_actors":[{"actor_id":8,"actor_type":"Team","bypass_mode":"always"}],
 "rules":[{"type":"pull_request","parameters":{"required_approving_review_count":2,"dismiss_stale_reviews_on_push":false,"require_code_owner_review":true,"allowed_merge_methods":["squash"],"required_reviewers":[]}}]}
FIM_JSON
roda dono/repo --checagem nova
confere "$(jq -cS '[.conditions, .bypass_actors, .rules[0]]' "$GRAVADO")" "$(jq -cS '[.conditions, .bypass_actors, .rules[0]]' "$ATUAL")" "branches, exceções e opções da regra de PR não mudam"
confere "$(jq -r .enforcement "$GRAVADO") $(tipos)" "active pull_request deletion non_fast_forward required_status_checks" "o ruleset fica ativo e ganha as regras que faltavam"
roda dono/repo --aprovacoes 1
confere "$(jq -c '[[.bypass_actors[].actor_id], .rules[0].parameters.required_approving_review_count, .rules[0].parameters.require_code_owner_review]' "$GRAVADO")" '[[8,5],1,true]' "--aprovacoes muda só o número e soma a exceção do administrador"
roda dono/repo --aprovacoes 0
confere "$(jq -c '[[.bypass_actors[].actor_id], .rules[0].parameters.required_approving_review_count]' "$GRAVADO")" '[[8],0]' "--aprovacoes 0 tira a exigência e mantém a exceção dos outros"
printf '{"rules":[],"bypass_actors":[{"actor_id":5,"actor_type":"Team","bypass_mode":"always"},{"actor_id":2,"actor_type":"RepositoryRole","bypass_mode":"always"}]}\n' >"$ATUAL"
roda dono/repo --aprovacoes 1
confere "$(jq -c '[.bypass_actors[] | [.actor_id, .actor_type]]' "$GRAVADO")" '[[5,"Team"],[2,"RepositoryRole"],[5,"RepositoryRole"]]' "outra equipe ou outro papel não vale como a exceção do administrador"
confere "$(jq -c '[.rules[] | select(has("parameters")) | .type]' "$GRAVADO")" '["pull_request"]' "--aprovacoes só mexe na regra de PR"
confere "$(sed -n 's/^Exceções: //p' "$tmp/saida")" "Team 5 (always); RepositoryRole 2 (always); RepositoryRole 5 (pull_request)" "a saída diz as exceções"
printf '{"rules":[],"bypass_actors":[{"actor_id":5,"actor_type":"RepositoryRole","bypass_mode":"pull_request"},{"actor_id":5,"actor_type":"RepositoryRole","bypass_mode":"always"},{"actor_id":2,"actor_type":"RepositoryRole","bypass_mode":"pull_request"},{"actor_id":5,"actor_type":"Team","bypass_mode":"pull_request"}]}\n' >"$ATUAL"
roda dono/repo
confere "$(jq '.bypass_actors | length' "$GRAVADO")" 4 "sem --aprovacoes, nenhuma exceção sai"
roda dono/repo --aprovacoes 0
confere "$(jq -c '[.bypass_actors[] | [.actor_id, .actor_type, .bypass_mode]]' "$GRAVADO")" '[[5,"RepositoryRole","always"],[2,"RepositoryRole","pull_request"],[5,"Team","pull_request"]]' "--aprovacoes 0 tira só a exceção que o --aprovacoes 1 cria"
for fora in '~DEFAULT_BRANCH' refs/heads/main; do
  printf '{"conditions":{"ref_name":{"include":["~ALL"],"exclude":["%s"]}},"rules":[]}\n' "$fora" >"$ATUAL"
  roda dono/repo
  confere "$s $(gravou) $(grep -c 'deixa a main de fora' "$tmp/erro" || true)" "1 não 1" "ruleset que exclui $fora: erro, sem gravar"
done
printf '{"conditions":{},"rules":[]}\n' >"$ATUAL"
roda dono/repo
confere "$(jq -c '.conditions.ref_name' "$GRAVADO")" '{"include":["~DEFAULT_BRANCH"],"exclude":[]}' "condições vazias: passa a valer para a branch padrão"
printf '{"conditions":{"ref_name":{"include":["refs/heads/release"],"exclude":[]}},"bypass_actors":[{"actor_id":5,"actor_type":"RepositoryRole","bypass_mode":"always"}],"rules":[]}\n' >"$ATUAL"
roda dono/repo --aprovacoes 1
confere "$(jq -c '[.conditions.ref_name.include, .bypass_actors]' "$GRAVADO")" '[["refs/heads/release","~DEFAULT_BRANCH"],[{"actor_id":5,"actor_type":"RepositoryRole","bypass_mode":"always"}]]' "a branch padrão entra se faltar, e a exceção do administrador não se repete"
printf '{"conditions":{"ref_name":{"include":["~ALL"],"exclude":[]}},"rules":[]}\n' >"$ATUAL"
roda dono/repo
confere "$(jq -c '.conditions.ref_name.include' "$GRAVADO")" '["~ALL"]' "ruleset de todas as branches já cobre a padrão"
printf '%s\n' "$guardado" >"$ATUAL"

# Por tipo
printf '[]\n' >"$LISTA"
for tipo in sem-tipo backend/dotnet frontend/node livro/quarto; do
  roda dono/repo --tipo "$tipo"
  lista=$(cat "$kit/checagens/comum.txt"; [ "$tipo" = sem-tipo ] || cat "$kit/checagens/$tipo.txt")
  confere "$s $(exigidas)" "0 $(printf '%s\n' "$lista" | sed 's/$/@15368/' | paste -sd ';' -)" "$tipo: exige as comuns e as do tipo"
done
printf '[{"id":7,"name":"Proteção da main"}]\n' >"$LISTA"
roda dono/repo --tipo sem-tipo
confere "$(exigidas)" "validar@99;solta@-;estrutura / estrutura@15368;changelog / conferir@15368;changelog / milestone@15368" "--tipo soma às que havia"
roda dono/repo --checagem nova --tipo sem-tipo
confere "$(exigidas | grep -c 'nova@15368;estrutura')" 1 "--checagem e --tipo juntos: valem os dois"

# Recusas
for caso in "--tipo tipo/nenhum" "--tipo comum" "--tipo ../checagens/comum" "--tipo" "--checagem" "--tirar-checagem" "--aprovacoes x" "--aprovacoes -1" "--aprovacoes" "--outra" "--outra valor"; do
  # shellcheck disable=SC2086 # cada palavra do caso é um argumento
  roda dono/repo $caso
  confere "$s $(gravou) $(grep -c '^erro: ' "$tmp/erro" || true)" "1 não 1" "recusa $caso, sem gravar"
done
roda dono/repo --checagem ""
confere "$s $(gravou)" "1 não" "recusa checagem vazia, sem gravar"
cp "$LISTA" "$tmp/lista-inteira"
printf '[{"id":3,"name":"Outra regra"}]\n' >"$LISTA"
export SEGUNDA='[{"id":7,"name":"Proteção da main"}]'; roda dono/repo; unset SEGUNDA
confere "$s $(metodo)" "0 PUT repos/dono/repo/rulesets/7" "proteção na segunda página: atualiza, sem criar outra"
cp "$tmp/lista-inteira" "$LISTA"
for falha in "repos/dono/repo/rulesets?" "api repos/dono/repo/rulesets/7" "-X PUT"; do
  export FALHAR="$falha"; roda dono/repo; unset FALHAR
  confere "$s $(gravou) $(grep -c -- "$falha" "$CHAMADAS" | awk '$1 > 0 { print "chamado" }') $(grep -c 'Branch padrão' "$tmp/saida" || true)" "1 não chamado 0" "falha em $falha: erro, sem gravar nem dizer que protegeu"
done
export FALHAR=rulesets MENSAGEM='Upgrade to GitHub Pro or make this repository public'; roda dono/repo; unset FALHAR MENSAGEM
confere "$s $(gravou)" "3 não" "plano Free com repositório privado: sai com 3"
printf 'isto não é JSON\n' >"$ATUAL"; roda dono/repo
confere "$s $(gravou)" "1 não" "ruleset atual ilegível: erro, sem gravar"
printf 'isto não é JSON\n' >"$LISTA"; roda dono/repo
confere "$s $(gravou)" "1 não" "lista de rulesets ilegível: erro, sem criar outro"

# As listas contra os workflows dos modelos de repositório: "job de quem chama / job do reutilizável", só dos que rodam em pull_request
jobs() { awk '/^jobs:/ { j = 1; next } j && /^  [a-z][a-z-]*:/ { sub(/:.*/, ""); sub(/^ */, ""); print }' "$1"; }
do_modelo() {
  for fluxo in "$1"/.github/workflows/*.yml; do
    grep -q '^  pull_request:' "$fluxo" || continue
    awk '/^jobs:/ { j = 1; next } j && /^  [a-z][a-z-]*:/ { sub(/:.*/, ""); sub(/^ */, ""); nome = $0 } j && /^    uses:/ { sub(/.*\//, ""); sub(/@.*/, ""); print nome, $0 }' "$fluxo" |
      while read -r job reutilizavel; do jobs "$raiz/.github/workflows/$reutilizavel" | sed "s|^|$job / |"; done
  done
}
for tipo in comum backend/dotnet frontend/node livro/quarto; do
  esperado=$(do_modelo "$base/modelos/$tipo" | LC_ALL=C sort)
  confere "$([ -n "$esperado" ] && LC_ALL=C sort "$kit/checagens/$tipo.txt")" "$esperado" "$tipo: a lista traz as checagens que o modelo roda em todo PR"
done
for modelo in "$base"/modelos/*/*/.github; do
  tipo=${modelo#"$base"/modelos/}; tipo=${tipo%/.github}
  confere "$([ -f "$kit/checagens/$tipo.txt" ] && echo sim)" sim "$tipo: o modelo tem a sua lista de checagens"
done

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
