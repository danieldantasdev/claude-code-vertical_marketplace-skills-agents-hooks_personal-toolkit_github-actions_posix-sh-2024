#!/bin/sh
# Bloqueia git commit quando o comando ou as mudanças do repositório contêm um token do GitHub.
# Confere o que está no stage, as mudanças ainda não adicionadas e os arquivos novos,
# porque o mesmo comando pode fazer "git add" e "git commit" juntos.
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada
eh_git_commit || exit 0

padrao='(gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{22,})'

if comando_contem "$padrao"; then
  bloquear "o comando contém um token do GitHub. Nunca coloque tokens em commits; use o login do gh."
fi

command -v git >/dev/null 2>&1 || exit 0
if [ -n "$DIRETORIO" ]; then cd "$DIRETORIO" 2>/dev/null || exit 0; fi
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

if { git diff --cached; git diff; } 2>/dev/null | grep -E '^\+' | grep -Eq -- "$padrao"; then
  bloquear "as mudanças contêm um token do GitHub. Remova o token do arquivo antes de commitar."
fi
git ls-files --others --exclude-standard 2>/dev/null | while IFS= read -r arquivo; do
  [ -f "$arquivo" ] && grep -Eq -- "$padrao" "$arquivo" 2>/dev/null && exit 3
done
if [ $? -eq 3 ]; then
  bloquear "um arquivo novo contém um token do GitHub. Remova o token antes de commitar."
fi
exit 0
