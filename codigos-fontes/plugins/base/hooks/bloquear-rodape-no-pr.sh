#!/bin/sh
# Bloqueia commit, PR, issue ou comentário cujo texto tenha rodapé de atribuição ao Claude.
# Também lê o arquivo passado em --body-file / -F do gh.
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada

eh_alvo=0
eh_git_commit && eh_alvo=1
chamada_contem 'gh[[:space:]]+(pr|issue)[[:space:]]+(create|edit|comment|review)' && eh_alvo=1
chamada_contem 'gh[[:space:]]+api.*(pulls|issues)' && eh_alvo=1
[ "$eh_alvo" -eq 1 ] || exit 0

padrao='generated with \[?claude|claude\.com/claude-code|🤖'

if comando_contem "$padrao"; then
  bloquear "o texto tem rodapé de atribuição ao Claude. Remova a linha \"Generated with Claude Code\" (skills git-criar-commit e github-criar-pr)."
fi

arquivo=$(printf '%s\n' "$COMANDO" | sed -n -E 's/.*(--body-file|[[:space:]]-F)[=[:space:]]+("([^"]*)"|'"'"'([^'"'"']*)'"'"'|([^[:space:]]+)).*/\3\4\5/p' | head -n 1)
if [ -n "$arquivo" ]; then
  case "$arquivo" in
    /*) caminho=$arquivo ;;
    *) caminho="${DIRETORIO:-.}/$arquivo" ;;
  esac
  if [ -f "$caminho" ] && grep -Eiq -- "$padrao" "$caminho"; then
    bloquear "o arquivo $arquivo tem rodapé de atribuição ao Claude. Remova a linha \"Generated with Claude Code\"."
  fi
fi
exit 0
