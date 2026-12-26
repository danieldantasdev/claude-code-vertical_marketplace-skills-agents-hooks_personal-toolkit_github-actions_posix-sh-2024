#!/bin/sh
# Bloqueia git commit quando o comando ou as mudanças do repositório contêm um token do GitHub.
# Confere o que está no stage, as mudanças ainda não adicionadas e os arquivos novos,
# porque o mesmo comando pode fazer "git add" e "git commit" juntos. O repositório é o que o comando
# aponta (cd, pushd, git -C, --git-dir); na dúvida (caminho com variável, por exemplo), deixa passar.
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada
alvos=$(alvos_do_git commit)
[ -n "$alvos" ] || eh_git_commit || exit 0

padrao='(gh[pousr]_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{22,})'

if comando_contem "$padrao"; then
  bloquear "o comando contém um token do GitHub. Nunca coloque tokens em commits; use o login do gh."
fi

command -v git >/dev/null 2>&1 || exit 0
[ -n "$alvos" ] || alvos=$(printf '%s\037\037\037' "${DIRETORIO:-$PWD}")
achado=$(printf '%s\n' "$alvos" | while IFS= read -r alvo; do
  topo=$(git_no_alvo "$alvo" rev-parse --show-toplevel) || continue
  if { git_no_alvo "$alvo" diff --cached; git_no_alvo "$alvo" diff; } | grep -E '^\+' | grep -Eq -- "$padrao"; then
    echo mudanca
  fi
  git_no_alvo "$alvo" -c core.quotePath=false ls-files --others --exclude-standard --full-name -- "$topo" | while IFS= read -r arquivo; do
    [ -f "$topo/$arquivo" ] && grep -Eq -- "$padrao" "$topo/$arquivo" 2>/dev/null && echo novo
  done
done)
case $achado in
  *mudanca*) bloquear "as mudanças contêm um token do GitHub. Remova o token do arquivo antes de commitar." ;;
  *novo*) bloquear "um arquivo novo contém um token do GitHub. Remova o token antes de commitar." ;;
esac
exit 0
