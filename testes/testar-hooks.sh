#!/bin/sh
# Testa os hooks do plugin base com entradas simuladas. Uso: sh testes/testar-hooks.sh
# Requer jq. Sai com 1 se algum caso falhar.

set -u
raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
hooks="$raiz/plugins/base/hooks"
falhas=0
temp=$(mktemp -d)
trap 'rm -rf "$temp"' EXIT

# Monta um token falso em tempo de execução, para não deixar um literal com cara de token no repositório.
token_falso="ghp_$(printf 'a%.0s' $(seq 1 36))"

caso() {
  esperado=$1 hook=$2 comando=$3 diretorio=${4:-$temp}
  entrada=$(jq -n --arg c "$comando" --arg d "$diretorio" \
    '{hook_event_name:"PreToolUse",tool_name:"Bash",cwd:$d,tool_input:{command:$c}}')
  printf '%s' "$entrada" | sh "$hooks/$hook" >/dev/null 2>&1
  obtido=$?
  if [ "$obtido" -eq "$esperado" ]; then
    printf 'ok    %s  %s\n' "$hook" "$comando" | cut -c1-110
  else
    printf 'FALHA %s  esperado %s, obtido %s: %s\n' "$hook" "$esperado" "$obtido" "$comando"
    falhas=$((falhas + 1))
  fi
}

# Co-Authored-By
caso 2 bloquear-co-authored-by.sh 'git commit -m "feature: x

Co-Authored-By: Claude <noreply@anthropic.com>"'
caso 0 bloquear-co-authored-by.sh 'git commit -m "feature(hooks): adiciona guarda"'
caso 0 bloquear-co-authored-by.sh 'echo Co-Authored-By: alguem'

# Rodapé
caso 2 bloquear-rodape-no-pr.sh 'gh pr create --title t --body "x

🤖 Generated with [Claude Code](https://claude.com/claude-code)"'
caso 0 bloquear-rodape-no-pr.sh 'gh pr create --title t --body "## O que mudou
- item"'
printf 'texto\n\nGenerated with [Claude Code](https://claude.com/claude-code)\n' >"$temp/pr.md"
caso 2 bloquear-rodape-no-pr.sh 'gh pr create --title t --body-file pr.md'
printf '## O que mudou\n- item\n' >"$temp/pr-ok.md"
caso 0 bloquear-rodape-no-pr.sh 'gh pr create --title t --body-file "pr-ok.md"'

# Pular verificações
caso 2 bloquear-no-verify.sh 'git commit --no-verify -m "x"'
caso 2 bloquear-no-verify.sh 'git -c commit.gpgsign=false commit -m "x"'
caso 2 bloquear-no-verify.sh 'git push --no-verify origin main'
# Falso positivo aceito: o hook só lê o texto do comando, então a flag citada numa mensagem também bloqueia.
caso 2 bloquear-no-verify.sh 'git commit -m "docs: explica --no-verify"'
caso 0 bloquear-no-verify.sh 'git status'

# Tokens
repo="$temp/repo"
git init -q "$repo"
caso 2 bloquear-token-em-commit.sh "git commit -m \"chore: $token_falso\"" "$repo"
caso 0 bloquear-token-em-commit.sh 'git commit -m "chore: limpo"' "$repo"
printf 'TOKEN=%s\n' "$token_falso" >"$repo/config.env"
caso 2 bloquear-token-em-commit.sh 'git add . && git commit -m "chore: x"' "$repo"
rm "$repo/config.env"
caso 0 bloquear-token-em-commit.sh 'git commit -m "chore: x"' "$repo"

if [ "$falhas" -gt 0 ]; then
  printf '\n%s caso(s) falharam\n' "$falhas"
  exit 1
fi
printf '\nTodos os casos passaram\n'
