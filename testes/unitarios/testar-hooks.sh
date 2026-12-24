#!/bin/sh
# Testa os hooks do plugin base com entradas simuladas. Uso: sh testes/unitarios/testar-hooks.sh
# Requer jq. Sai com 1 se algum caso falhar.

set -u
raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
hooks="$raiz/codigos-fontes/plugins/base/hooks"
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

# Texto que só cita git ou gh não é chamada: não bloqueia
nl='
'
caso 0 bloquear-no-verify.sh "cat > diagrama.md <<'E'${nl}fluxo: git commit --no-verify e git push --no-verify${nl}E"
caso 0 bloquear-no-verify.sh "cat <<-'FIM'${nl}	git push --no-verify${nl}	FIM${nl}echo ok"
caso 0 bloquear-no-verify.sh "cat > diagrama.md <<\"E\"${nl}git commit --no-verify${nl}E"
caso 0 bloquear-no-verify.sh "cat > diagrama.md <<'E'${nl}git commit --no-verify${nl}E${nl}git status"
# Chamada real continua bloqueada, em qualquer forma
caso 2 bloquear-no-verify.sh 'echo ok && git commit --no-verify -m "x"'
caso 2 bloquear-no-verify.sh 'git status; git push --no-verify origin x'
caso 2 bloquear-no-verify.sh 'env VAR=1 git commit --no-verify -m x'
caso 2 bloquear-no-verify.sh 'if true; then git commit --no-verify -m x; fi'
caso 2 bloquear-no-verify.sh "x=\$(git commit --no-verify -m x)"
caso 2 bloquear-no-verify.sh 'sh -c "git commit --no-verify -m x"'
caso 2 bloquear-no-verify.sh 'git -C pasta commit --no-verify -m x'
caso 2 bloquear-no-verify.sh 'git commit -m "a; b" --no-verify'
caso 2 bloquear-no-verify.sh "git commit -m x \\${nl}  --no-verify"
caso 2 bloquear-no-verify.sh "git commit -m \"\$(cat <<'EOF'${nl}mensagem${nl}EOF${nl})\" --no-verify"
caso 2 bloquear-no-verify.sh "git commit -F - <<'EOF' --no-verify${nl}mensagem${nl}EOF"
# Heredoc que não fecha, "<<" entre aspas e heredoc lido por um shell não escondem a chamada
caso 2 bloquear-no-verify.sh "git commit -m \"docs <<EOF sintaxe\"${nl}git commit --no-verify -m x"
caso 2 bloquear-no-verify.sh "cat <<EOF${nl}git commit --no-verify${nl}git status"
caso 2 bloquear-no-verify.sh "bash <<'EOF'${nl}git commit --no-verify -m x${nl}EOF"
caso 2 bloquear-no-verify.sh "echo \$((1<<n))${nl}git commit --no-verify -m x"
caso 0 bloquear-co-authored-by.sh "cat > diagrama.md <<'E'${nl}git commit com Co-Authored-By: alguem${nl}E"
caso 2 bloquear-co-authored-by.sh "git commit -m \"\$(cat <<'EOF'${nl}x${nl}${nl}Co-Authored-By: C <n@a.com>${nl}EOF${nl})\""
caso 0 bloquear-token-em-commit.sh "cat > diagrama.md <<'E'${nl}git commit com $token_falso${nl}E"
caso 2 bloquear-token-em-commit.sh "git commit -m \"x $token_falso\""
caso 0 bloquear-rodape-no-pr.sh "cat > diagrama.md <<'E'${nl}gh pr create com 🤖 no texto${nl}E"
caso 2 bloquear-rodape-no-pr.sh "echo ok && gh pr create --title t --body \"🤖 x\""
caso 2 bloquear-rodape-no-pr.sh 'env GH_X=1 gh pr create --title t --body "🤖 x"'
caso 2 bloquear-rodape-no-pr.sh 'gh api repos/o/r/pulls/1 -X PATCH -f body="🤖 x"'
caso 2 bloquear-co-authored-by.sh 'env GIT_X=1 git commit -m "x

Co-Authored-By: C <n@a.com>"'
caso 2 bloquear-token-em-commit.sh "env X=1 git commit -m \"x $token_falso\""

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

# Push direto na main
caso 2 bloquear-push-na-main.sh 'git push origin main'
caso 2 bloquear-push-na-main.sh 'git push -u origin HEAD:main'
caso 2 bloquear-push-na-main.sh 'git push --force origin master && echo ok'
caso 0 bloquear-push-na-main.sh 'git push -u origin feature/estrutura-inicial/1'
caso 0 bloquear-push-na-main.sh 'git push -u origin bugfix/maintenance-main-menu/7'
git -C "$repo" -c user.name=teste -c user.email=teste@exemplo.invalid commit -q --allow-empty -m "chore: inicial"
git -C "$repo" branch -q -M main
caso 2 bloquear-push-na-main.sh 'git push' "$repo"
caso 2 bloquear-push-na-main.sh 'git push -u origin' "$repo"
caso 0 bloquear-push-na-main.sh 'git push -u origin docs/readme/3' "$repo"
git -C "$repo" checkout -q -b feature/x/2
caso 0 bloquear-push-na-main.sh 'git push' "$repo"
caso 0 bloquear-push-na-main.sh 'git status'
caso 2 bloquear-push-na-main.sh 'git push --delete origin main'
caso 2 bloquear-push-na-main.sh 'git push origin :main'
caso 2 bloquear-push-na-main.sh 'git push -f origin +main'
caso 2 bloquear-push-na-main.sh 'gh api -X DELETE repos/d/r/git/refs/heads/main'
caso 2 bloquear-push-na-main.sh 'git config --unset core.hooksPath'
caso 2 bloquear-push-na-main.sh 'git -c core.hooksPath=/dev/null push origin feature/x/1'
caso 0 bloquear-push-na-main.sh 'git config core.hooksPath .githooks'
# core.hooksPath: leitura passa, mudança e exclusão são bloqueadas
caso 0 bloquear-push-na-main.sh 'git config core.hooksPath'
caso 0 bloquear-push-na-main.sh 'git config --get core.hooksPath'
caso 0 bloquear-push-na-main.sh 'git -C repo config --show-origin --get core.hooksPath'
caso 0 bloquear-push-na-main.sh 'git config get core.hooksPath'
caso 0 bloquear-push-na-main.sh 'git config --list | grep -i core.hookspath'
# shellcheck disable=SC2016 # o $(...) é parte do comando testado, não deve expandir aqui
caso 0 bloquear-push-na-main.sh 'echo "$(git config core.hooksPath)"'
caso 0 bloquear-push-na-main.sh 'git config set core.hooksPath .githooks'
caso 0 bloquear-push-na-main.sh 'git -c core.hooksPath=.githooks status'
caso 2 bloquear-push-na-main.sh 'git config core.hooksPath /dev/null'
caso 2 bloquear-push-na-main.sh 'git config --global core.hooksPath ~/hooks'
caso 2 bloquear-push-na-main.sh 'git config set core.hooksPath outra'
caso 2 bloquear-push-na-main.sh 'git config unset core.hooksPath'
caso 2 bloquear-push-na-main.sh 'git config --unset-all core.hooksPath'
caso 2 bloquear-push-na-main.sh 'git config core.hooksPath; git config core.hooksPath /tmp'
caso 2 bloquear-push-na-main.sh 'cd repo && git push origin main'
caso 2 bloquear-push-na-main.sh 'git -C repo push origin HEAD:master'
caso 2 bloquear-push-na-main.sh 'GIT_TRACE=1 git push origin main'
caso 2 bloquear-push-na-main.sh 'echo ok; git push --delete origin main'
# O core.hooksPath esvaziado continua bloqueado, e a leitura dentro de aspas passa
caso 2 bloquear-push-na-main.sh 'git config core.hooksPath ""'
caso 2 bloquear-push-na-main.sh 'sh -c "git config core.hooksPath /tmp"'
caso 0 bloquear-push-na-main.sh 'sh -c "git config core.hooksPath"'
caso 0 bloquear-push-na-main.sh 'git config core.hooksPath ; echo ok'
caso 0 bloquear-push-na-main.sh 'git config core.hooksPath | cat'
caso 0 bloquear-push-na-main.sh 'git config core.hooksPath && echo ok'
caso 0 bloquear-push-na-main.sh 'git config core.hooksPath || true'
caso 0 bloquear-push-na-main.sh "echo \"\$(git config core.hooksPath )\""
caso 2 bloquear-push-na-main.sh 'git config core.hooksPath ; git config core.hooksPath ""'
# Outras formas de apontar a main
caso 2 bloquear-push-na-main.sh 'git push origin refs/heads/main'
caso 2 bloquear-push-na-main.sh 'git push origin HEAD:refs/heads/main'
caso 2 bloquear-push-na-main.sh 'git push origin HEAD:refs/heads/master'
caso 2 bloquear-push-na-main.sh 'git push --mirror'
caso 2 bloquear-push-na-main.sh 'git push --all origin'
caso 2 bloquear-push-na-main.sh 'git push origin "main"'
caso 2 bloquear-push-na-main.sh "git push origin 'main'"
caso 2 bloquear-push-na-main.sh 'git push origin "HEAD:main"'
caso 2 bloquear-push-na-main.sh 'git "push" origin main'
caso 2 bloquear-push-na-main.sh '"git" push origin main'
caso 2 bloquear-push-na-main.sh 'gh api repos/a/b/git/refs/heads/main -X DELETE'
caso 2 bloquear-push-na-main.sh 'gh api repos/a/b/git/refs/heads/master --method delete'
caso 2 bloquear-push-na-main.sh 'gh api --method DELETE repos/a/b/git/refs/heads/main'
caso 2 bloquear-push-na-main.sh 'gh api -X DELETE repos/a/b/git/refs/heads/main/'
caso 2 bloquear-push-na-main.sh 'gh api -XDELETE repos/a/b/git/refs/heads/main'
caso 2 bloquear-push-na-main.sh 'gh api --method=DELETE repos/a/b/git/refs/heads/main'
caso 2 bloquear-push-na-main.sh 'gh api repos/a/b/git/refs/heads/main --method DELETE'
caso 0 bloquear-push-na-main.sh 'gh api repos/a/b/git/refs/heads/main'
caso 0 bloquear-push-na-main.sh 'gh api repos/a/b/git/refs/heads/main --jq .deleted'
caso 0 bloquear-push-na-main.sh 'gh api repos/a/b/git/refs/heads/main -H "X-Nota: delete"'
caso 0 bloquear-push-na-main.sh 'gh api -X DELETE repos/a/b/git/refs/heads/main/x'
caso 0 bloquear-push-na-main.sh 'git push origin x --push-option="main page"'
caso 0 bloquear-push-na-main.sh 'git push --force-with-lease origin docs/x/2'
caso 0 bloquear-push-na-main.sh 'gh api -X DELETE repos/a/b/git/refs/heads/feature/x/1'
caso 0 bloquear-push-na-main.sh 'gh api -X DELETE repos/a/b/git/refs/heads/main-menu'
caso 0 bloquear-push-na-main.sh 'git push origin refs/heads/bugfix/x/1'
caso 0 bloquear-push-na-main.sh 'git push origin refs/tags/v2.15.3'
caso 0 bloquear-push-na-main.sh 'git push --tags'
caso 0 bloquear-push-na-main.sh 'git push --follow-tags origin docs/x/2'
caso 0 bloquear-push-na-main.sh 'git push origin "docs/x/2"'
caso 0 bloquear-push-na-main.sh 'git push origin feature/main/x'
caso 0 bloquear-push-na-main.sh 'git push origin bugfix/main-menu/3'
caso 0 bloquear-push-na-main.sh 'git log origin/main --oneline'
caso 0 bloquear-push-na-main.sh 'git fetch origin main'
# O push à main em qualquer forma de comando
# A limpeza da github-mesclar-pr, como a skill a escreve, passa com a sessão na main
git init -q -b main "$temp/na-main"
limpeza=$(grep 'push origin --delete' "$raiz/codigos-fontes/plugins/base/skills/github-mesclar-pr/SKILL.md")
caso 0 bloquear-push-na-main.sh "$limpeza" "$temp/na-main"
# shellcheck disable=SC2016 # o comando como estava na skill, sem expandir
caso 2 bloquear-push-na-main.sh 'git push origin --delete "$branch"' "$temp/na-main"
caso 2 bloquear-push-na-main.sh 'env X=1 git push origin main'
caso 2 bloquear-push-na-main.sh 'if true; then git push origin main; fi'
caso 2 bloquear-push-na-main.sh 'sh -c "git push origin main"'
caso 2 bloquear-push-na-main.sh "sh -c 'git push --force origin master'"
caso 2 bloquear-push-na-main.sh "x=\$(git push origin main)"
caso 2 bloquear-push-na-main.sh 'echo a | xargs git push origin main'
caso 2 bloquear-push-na-main.sh 'nohup git push origin HEAD:main'
caso 2 bloquear-push-na-main.sh '/usr/bin/git push origin main'
caso 2 bloquear-push-na-main.sh 'for i in 1; do git push origin main; done'
caso 2 bloquear-push-na-main.sh 'env X=1 gh api -X DELETE repos/d/r/git/refs/heads/main'
caso 2 bloquear-push-na-main.sh "git commit -m x
git push origin main"
caso 0 bloquear-push-na-main.sh 'env X=1 git push origin feature/x/1'
caso 0 bloquear-push-na-main.sh 'if true; then git push -u origin docs/x/2; fi'
caso 0 bloquear-push-na-main.sh 'sh -c "git push origin bugfix/main-menu/3"'
caso 0 bloquear-push-na-main.sh 'git log origin/main && git push origin v2.15.2'
caso 0 bloquear-push-na-main.sh "cat > docs.md <<'FIM'
git push origin main
FIM
git status"
# Texto que só cita os termos não é bloqueado
caso 0 bloquear-push-na-main.sh 'cat > pr.md <<FIM
- depois do merge, um push na main deve rodar só o CI
FIM
gh pr create --body-file pr.md'
caso 0 bloquear-push-na-main.sh 'git commit -m "docs: explica que o push na main é bloqueado"'
caso 0 bloquear-push-na-main.sh 'git push -q origin v1.3.1 && gh run list --branch main'
caso 0 bloquear-push-na-main.sh 'gh issue create --title "bugfix: guarda bloqueia push na main citado em texto"'
caso 0 bloquear-push-na-main.sh 'cat > notas.md <<FIM
o core.hooksPath aponta para .githooks
FIM'

# pre-push do git (proteção local da main)
prepush="$raiz/.githooks/pre-push"
prepush_caso() {
  esperado=$1 linha=$2
  printf '%s\n' "$linha" | sh "$prepush" origin url >/dev/null 2>&1
  obtido=$?
  if [ "$obtido" -eq "$esperado" ]; then printf 'ok    pre-push  %s\n' "$linha"
  else printf 'FALHA pre-push  esperado %s, obtido %s: %s\n' "$esperado" "$obtido" "$linha"; falhas=$((falhas + 1)); fi
}
prepush_caso 1 'refs/heads/main abc refs/heads/main def'
prepush_caso 1 '(delete) 0000 refs/heads/main def'
prepush_caso 1 'refs/heads/x abc refs/heads/master def'
prepush_caso 0 'refs/heads/feature/x/1 abc refs/heads/feature/x/1 def'
cmp -s "$prepush" "$raiz/codigos-fontes/plugins/base/modelos/comum/.githooks/pre-push" || { printf 'FALHA pre-push do modelo difere do .githooks/pre-push\n'; falhas=$((falhas + 1)); }

if [ "$falhas" -gt 0 ]; then
  printf '\n%s caso(s) falharam\n' "$falhas"
  exit 1
fi
printf '\nTodos os casos passaram\n'
