#!/bin/sh
# Testa o aplicar-protecao.sh com o gh simulado (o jq é o de verdade): o que ele grava no ruleset, o que mantém do
# que já existe e o que recusa. Confere também que cada lista de checagens traz as que os workflows do modelo rodam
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
# Variáveis: LISTA e ATUAL (arquivos com as respostas), FALHAR (trecho do comando que deve falhar), MENSAGEM
printf '%s\n' "$*" >>"$CHAMADAS"
case "$*" in *"${FALHAR:-nada a falhar}"*) echo "${MENSAGEM:-HTTP 500}" >&2; exit 1 ;; esac
case "$*" in
  *"-X P"*) cat >"$GRAVADO" ;;
  *rulesets/7) cat "$ATUAL" ;;
  *rulesets) cat "$LISTA" ;;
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
roda dono/repo --checagem validar --checagem "changelog / conferir"
confere "$s $(metodo) $(exigidas) $(estrita)" "0 POST repos/dono/repo/rulesets validar@15368;changelog / conferir@15368 false" "checagem informada: do GitHub Actions, sem pedir a branch atualizada"
roda dono/repo --aprovacoes 1
confere "$(jq -c '[.bypass_actors[0].actor_id, .rules[2].parameters.required_approving_review_count]' "$GRAVADO")" '[5,1]' "com aprovação, o administrador mescla pela exceção"

# Com ruleset, sem checagens
printf '[{"id":3,"name":"Outra regra"},{"id":7,"name":"Proteção da main"}]\n' >"$LISTA"
printf '{"rules":[{"type":"deletion"},{"type":"non_fast_forward"},{"type":"pull_request","parameters":{"required_approving_review_count":2}}]}\n' >"$ATUAL"
roda dono/repo
confere "$s $(metodo) $(tipos)" "0 PUT repos/dono/repo/rulesets/7 deletion non_fast_forward pull_request" "ruleset sem checagem: atualiza, sem inventar checagem nem repetir regra"
confere "$(jq '.rules[2].parameters.required_approving_review_count' "$GRAVADO")" 0 "a regra de PR volta ao padrão"
confere "$(grep -c 'Checagens exigidas: nenhuma' "$tmp/saida" || true)" 1 "a saída diz que nenhuma checagem é exigida"

# Com ruleset e checagens a manter
printf '{"rules":[{"type":"deletion"},{"type":"required_signatures"},{"type":"required_status_checks","parameters":{"strict_required_status_checks_policy":true,"do_not_enforce_on_create":true,"required_status_checks":[{"context":"validar","integration_id":99},{"context":"solta"}]}}]}\n' >"$ATUAL"
roda dono/repo
confere "$s $(exigidas) $(estrita)" "0 validar@99;solta@- true" "sem informar checagem: mantém as que havia, com a origem e a branch atualizada"
confere "$(jq '.rules[] | select(.type == "required_status_checks") | .parameters.do_not_enforce_on_create' "$GRAVADO")" true "mantém as outras opções da exigência"
confere "$(tipos)" "deletion non_fast_forward pull_request required_signatures required_status_checks" "mantém a regra que não é do padrão"
confere "$(sed -n 's/^Checagens exigidas: //p' "$tmp/saida")" "validar; solta" "a saída diz quais checagens ficaram"
roda dono/repo --checagem nova --checagem validar
confere "$(exigidas) $(estrita)" "validar@99;solta@-;nova@15368 true" "checagem informada soma às que havia, sem repetir"
roda dono/repo --tirar-checagem validar
confere "$(exigidas)" "solta@-" "--tirar-checagem tira só a pedida"
roda dono/repo --tirar-checagem validar --tirar-checagem solta
confere "$(tipos)" "deletion non_fast_forward pull_request required_signatures" "tiradas todas, a exigência some"
roda dono/repo --tirar-checagem val
confere "$s $(gravou) $(grep -c 'não é exigida: val' "$tmp/erro" || true)" "1 não 1" "tirar a que não é exigida: erro, sem gravar"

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
for caso in "--tipo tipo/nenhum" "--tipo ../checagens/comum" "--tipo" "--checagem" "--tirar-checagem" "--aprovacoes x" "--aprovacoes -1" "--aprovacoes" "--outra" "--outra valor"; do
  # shellcheck disable=SC2086 # cada palavra do caso é um argumento
  roda dono/repo $caso
  confere "$s $(gravou) $(grep -c '^erro: ' "$tmp/erro" || true)" "1 não 1" "recusa $caso, sem gravar"
done
roda dono/repo --checagem ""
confere "$s $(gravou)" "1 não" "recusa checagem vazia, sem gravar"
for falha in "api repos/dono/repo/rulesets" "api repos/dono/repo/rulesets/7" "-X PUT"; do
  export FALHAR="$falha"; roda dono/repo; unset FALHAR
  confere "$s $(gravou) $(grep -c -- "$falha" "$CHAMADAS" | awk '$1 > 0 { print "chamado" }') $(grep -c 'Branch padrão' "$tmp/saida" || true)" "1 não chamado 0" "falha em $falha: erro, sem gravar nem dizer que protegeu"
done
export FALHAR=rulesets MENSAGEM='Upgrade to GitHub Pro or make this repository public'; roda dono/repo; unset FALHAR MENSAGEM
confere "$s $(gravou)" "3 não" "plano Free com repositório privado: sai com 3"
printf 'isto não é JSON\n' >"$ATUAL"; roda dono/repo
confere "$s $(gravou)" "1 não" "ruleset atual ilegível: erro, sem gravar"

# As listas contra os workflows dos modelos: "job de quem chama / job do reutilizável", só dos que rodam em pull_request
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
