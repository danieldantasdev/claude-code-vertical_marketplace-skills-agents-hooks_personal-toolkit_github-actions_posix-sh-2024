#!/bin/sh
# Bloqueia git commit e git push que pulam verificações (hooks do git ou assinatura).
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada
eh_git_commit || eh_git_push || exit 0
if chamada_contem '(--no-verify|--no-gpg-sign|commit\.gpgsign=false)'; then
  bloquear "não pule as verificações do git (--no-verify, --no-gpg-sign). Corrija o que a verificação apontou."
fi
exit 0
