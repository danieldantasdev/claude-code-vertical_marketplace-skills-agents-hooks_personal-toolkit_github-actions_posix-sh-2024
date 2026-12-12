#!/bin/sh
# SessionStart: se o repositório tem .githooks/ versionado e o git ainda não usa outra pasta
# de hooks, ativa com core.hooksPath. Assim a proteção local da main vale em qualquer clone.
# Falha aberto: nunca impede a sessão.
ENTRADA=$(cat)
dir=""
command -v jq >/dev/null 2>&1 && dir=$(printf '%s' "$ENTRADA" | jq -r '.cwd // empty' 2>/dev/null)
dir=${dir:-$(pwd)}
raiz=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || exit 0
[ -f "$raiz/.githooks/pre-push" ] || exit 0
atual=$(git -C "$raiz" config --local core.hooksPath 2>/dev/null || true)
[ -z "$atual" ] || exit 0
git -C "$raiz" config --local core.hooksPath .githooks 2>/dev/null || exit 0
printf 'Hooks do git ativados em %s (.githooks: proteção local da main).\n' "$raiz"
exit 0
