#!/bin/sh
# Testa o laço de testes do passo "Testes em dia" da skill github-criar-pr, copiado de dentro dela, num repositório sem testes/integracoes.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-laco-de-testes-do-pr.sh
# Sem o zsh na máquina (como no CI do Linux), o laço só roda no sh, e a proteção contra o zsh fica na conferência do "sh -c".

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
skill=$central/codigos-fontes/plugins/base/skills/github-criar-pr/SKILL.md
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0

verificar() { # descrição, esperado, obtido
  if [ "$2" = "$3" ]; then printf 'ok: %s\n' "$1"; else printf 'FALHOU: %s (esperado %s, obtido %s)\n' "$1" "$2" "$3"; falhas=$((falhas + 1)); fi
}

awk '/^[0-9]+\. \*\*Testes em dia\*\*/ { passo = 1; next } passo && /^   ```sh$/ { bloco = 1; next } bloco && /^   ```$/ { exit } bloco' "$skill" | tee "$tmp/recuado.sh" | sed 's/^   //' >"$tmp/laco.sh"
grep -qxF "sh -c '" "$tmp/laco.sh"; verificar "o laço roda no sh, qualquer que seja o shell de quem o cola" 0 "$?"

shells="sh"
if command -v zsh >/dev/null 2>&1; then shells="sh zsh"; else echo "aviso: sem zsh, o laço só roda no sh"; fi

for shell in $shells; do
  repo=$tmp/$shell
  mkdir -p "$repo/testes/unitarios" "$repo/testes/arquiteturas"
  printf '%s\n' 'echo passou >>rodados' >"$repo/testes/unitarios/a.sh"
  # shellcheck disable=SC2016 # o $(cat) é do teste gravado, e não deste
  printf '%s\n' '[ -z "$(cat)" ]' >"$repo/testes/unitarios/b.sh"
  printf '%s\n' 'echo arquitetura >>rodados' >"$repo/testes/arquiteturas/c.sh"
  s=0; saida=$(cd "$repo" && echo entrada | "$shell" "$tmp/laco.sh" 2>&1) || s=$?
  verificar "$shell: sem uma das pastas, o laço passa" 0 "$s"
  verificar "$shell: roda os testes das outras pastas, e o que lê a entrada não recebe a de quem colou" "passou arquitetura" "$(tr '\n' ' ' <"$repo/rodados" | sed 's/ $//')"
  s=0; saida=$(cd "$repo" && "$shell" "$tmp/recuado.sh" </dev/null 2>&1) || s=$?
  verificar "$shell: colado com o recuo da skill, o laço passa" 0 "$s"
  printf '%s\n' 'exit 1' >"$repo/testes/arquiteturas/d.sh"
  s=0; saida=$(cd "$repo" && "$shell" "$tmp/laco.sh" </dev/null 2>&1) || s=$?
  verificar "$shell: teste que falha reprova o laço" 1 "$s"
  verificar "$shell: diz qual falhou" "FALHOU testes/arquiteturas/d.sh" "$saida"
done

if [ "$falhas" -ne 0 ]; then echo "$falhas falha(s)"; exit 1; fi
echo "todos os testes passaram"
