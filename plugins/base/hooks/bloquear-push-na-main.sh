#!/bin/sh
# Bloqueia git push direto na main (ou master): toda mudança entra por PR.
# Vale também onde o GitHub não aplica a proteção da branch (repositório privado no plano Free).
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada
eh_git_push || exit 0
mensagem="não envie direto para a main. Crie uma branch de tarefa (skill git-criar-branch) e abra um PR (skill github-criar-pr)."
if comando_contem 'push.*([[:space:]]|:|\+)(main|master)([[:space:];&|)]|$)'; then
  bloquear "$mensagem"
fi
branch=""
if [ -n "$DIRETORIO" ] && [ -d "$DIRETORIO" ]; then
  branch=$(git -C "$DIRETORIO" symbolic-ref --quiet --short HEAD 2>/dev/null || true)
fi
case "$branch" in
  main|master)
    comando_contem 'push.*[[:space:]][^[:space:]-][^[:space:]]*/[^[:space:]]+' || bloquear "$mensagem" ;;
esac
exit 0
