#!/bin/sh
# Proteção da main pelo Claude: bloqueia push direto, push forçado e exclusão da main (ou master),
# a exclusão pela API do GitHub e mudanças no core.hooksPath que desligariam o pre-push.
# Vale também onde o GitHub não aplica a proteção da branch (repositório privado no plano Free).
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada
mensagem="não envie, force nem apague a main. Crie uma branch de tarefa (skill git-criar-branch) e abra um PR (skill github-criar-pr)."

if comando_contem 'gh[[:space:]]+api.*(DELETE|--method[[:space:]]+delete).*refs/heads/(main|master)'; then
  bloquear "$mensagem"
fi
if comando_contem 'git([[:space:]]+[^[:space:]]+)*[[:space:]]+(config|-c)[^;&|]*core\.hookspath' && ! comando_contem 'core\.hooksPath[[:space:]=]+\.githooks([[:space:];&|)]|$)'; then
  bloquear "não altere o core.hooksPath: ele mantém ativo o pre-push que protege a main."
fi

eh_git_push || exit 0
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
