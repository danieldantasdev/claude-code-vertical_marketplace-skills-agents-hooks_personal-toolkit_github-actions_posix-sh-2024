#!/bin/sh
# Bloqueia git commit com linha Co-Authored-By (regra fixa do Daniel, em qualquer repositório).
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada
eh_git_commit || exit 0
if comando_contem 'co-authored-by[[:space:]]*:'; then
  bloquear "commit não leva Co-Authored-By. Refaça a mensagem sem essa linha (skill git-criar-commit)."
fi
exit 0
