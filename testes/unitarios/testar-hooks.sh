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

# alvos_do_git (comum.sh): onde roda cada "git push" do comando, com a conversa em /p/a. Cada alvo sai
# como pasta|--git-dir|--work-tree|branch criada antes|chamada; "?" é repositório desconhecido
alvo() {
  # shellcheck disable=SC1091,SC2034 # quem lê as variáveis é o comum.sh
  obtido=$(HOME=/casa DIRETORIO=/p/a COMANDO_SEM_HEREDOC=$2 && export HOME && . "$hooks/comum.sh" && alvos_do_git push | tr '\037\n' '| ')
  if [ "$obtido" = "$1 " ]; then
    printf 'ok    alvos_do_git  %s\n' "$2" | cut -c1-110
  else
    printf 'FALHA alvos_do_git  esperado [%s ], obtido [%s]: %s\n' "$1" "$obtido" "$2"
    falhas=$((falhas + 1))
  fi
}
# shellcheck disable=SC2016,SC2088 # os comandos testados não devem expandir aqui
{
  alvo '/p/a||||push' 'git push'
  alvo '/p/a/b||||push' 'cd b; git push'
  # cd reconhecido depois de cada palavra e de cada sinal que começa um comando
  for c in 'if cd b; then git push; fi' 'if true; then cd b; git push; fi' 'if x; then y; elif cd b; then git push; fi' 'if x; then y; else cd b; git push; fi' \
    'while cd b; do git push; done' 'until cd b; do git push; done' 'for i in 1; do cd b; git push; done' 'command cd b; git push' 'builtin cd b; git push' \
    '! cd b; git push' 'time cd b; git push' 'A=1 B=2 cd b; git push' 'case a in a) cd b; git push;; esac' 'cd b; \git push' "x${nl}cd b${nl}git push" 'true|cd b;git push' 'true&&cd b;git push' '{ cd b;git push; }' 'cd b|git push' "cd b${nl}git push"; do
    alvo '/p/a/b||||push' "$c"
  done
  alvo '/p/a/b||||push`' '`cd b; git push`'
  alvo '/p/a||||push' 'echo cd b; git push'
  alvo '/p/a||||push' 'abcd b; git push'
  # aspas, barra invertida e $( )
  alvo '/p/a/b c||||push' 'cd "b c"; git push'
  alvo "/p/a/b\"c||||push" "cd 'b\"c'; git push"
  alvo "/p/a/b'c||||push" "cd \"b'c\"; git push"
  alvo '/p/a/b||||push' 'eval "cd b"; git push'
  alvo '/p/a/b||||push' 'echo \"; eval "cd b"; git push'
  # o texto entre aspas só é comando depois de sh -c ou eval, ou dentro de $( )
  for c in 'sh -c "cd b; git push"' "bash -c 'cd b; git push'" 'zsh -lc "cd b; git push"' 'dash -e -c "cd b; git push"' 'ksh -c "cd b; git push"' "bash -euo pipefail -c 'cd b; git push'" "bash +o posix -c 'cd b; git push'" "bash -c \$'cd b; git push'" '/bin/sh -c "cd b; git push"'; do
    alvo "/p/a/b||||push${c#"${c%?}"}" "$c"
  done
  alvo '/p/a/b||||push)"' 'x="$(cd b; git push)"'
  alvo '/p/a/b||||push`"' 'x="`cd b; git push`"'
  for c in 'sh -c "cd b"' 'echo "x; cd b"' "echo 'x; cd b'" "git commit -m \"t${nl}cd b\"" 'echo "(cd b"' "echo '\$(cd b'" "echo '\`cd b'" 'x="$(cd b)"' 'x="`cd b`"' 'echo `cd b`' "echo x # don't${nl}(cd b)" \
    "echo 'a\\'; (cd b)" 'export X="GIT_DIR=x"' 'echo "GIT_DIR="' 'GIT_DIR=x git status' 'GIT_WORK_TREE=x' 'echo "$GIT_DIR"' '(export GIT_DIR=x)' 'x=$(GIT_DIR=x git log)'; do
    alvo '/p/a||||push' "$c; git push"
  done
  alvo '/p/a/b||||push' "echo x # don't${nl}cd b; git push"
  alvo '/p/a/b||||push' 'echo a#"b"; cd b; git push'
  alvo '/p/a/b||||push' "echo 'a\\'; cd b; git push"
  alvo '/p/a/b||||push' "echo \"it's\"; cd b; git push"
  for c in 'cd b>x' 'cd b<x'; do alvo '/p/a/b||||push' "$c; git push"; done
  for c in 'echo "x; cd b; git push"' 'sh -x "cd b; git push"' 'perl -c "cd b; git push"'; do alvo '/p/a||||push"' "$c"; done
  for c in 'GIT_DIR=x true&git push' 'GIT_DIR=x true|git push' "GIT_DIR=x true${nl}git push" 'MEU_GIT_DIR=x git push' 'echo GIT_DIR git push'; do alvo '/p/a||||push' "$c"; done
  alvo '/p/a/b||||push)' '(cd b && echo "x :)" && git push)'
  alvo '/p/a||||push' 'git commit -m "leia GIT_DIR= e GIT_WORK_TREE="; git push'
  alvo '/p/a||||push -m GIT_DIR=x' 'git push -m GIT_DIR=x'
  alvo '?||||push' 'export GIT_DIR=x; git status; git push'
  for c in 'A=1 GIT_DIR=x git push' 'export A=1 GIT_DIR=x; git push' 'GIT_DIR=x; export GIT_DIR; git push' 'export GIT_WORK_TREE; git push' 'GIT_DIR=$(cd b; pwd)/.git git push'; do alvo '?||||push' "$c"; done
  alvo '/p/a||||push' 'export A; echo GIT_DIR; git push'
  alvo '/p/a||||push' 'export GIT_DIRETORIO=x; git push'
  alvo '/p/a/b||||push' 'sh -c "echo a # b"; cd b; git push'
  alvo '/p/a/b||||push)' "(cd b; true # x)${nl}git push)"
  # a branch para a qual o mesmo comando mudou antes
  for c in 'switch' 'switch -q' 'switch -c' 'switch -C' 'switch -qc' 'switch --create' 'switch --force-create' 'checkout -b' 'checkout -B' 'checkout -q -b' 'checkout -qb'; do
    alvo '/p/a|||f/1|push' "git $c f/1; git push"
  done
  alvo '/p/a/b|||f/1|push' 'git -C b switch -c f/1 && cd b && git push'
  alvo '/p/a/b|||f/1|push' 'git switch -c f/1 && cd b && git push'
  alvo '/p/a/../b||||push' 'git switch -c f/1 && cd ../b && git push'
  alvo '/p/a||||push' 'git -C b switch -c f/1; git push'
  alvo '/p/a|||f/1|push' 'git switch -c f/1; git checkout -- x; git push'
  alvo '/p/a|||f/1|push' 'git switch -c f/1 x; git push'
  alvo '/p/a||||push' 'git switch -c f/1; git switch -; git push'
  alvo '/p/a|||main|push' 'git switch -c f/1; git switch main; git push'
  for c in main master; do
    alvo '/p/a||||push' "git switch -c f/1; git checkout $c; git push"
    alvo '/p/a||||push' "git switch $c; git checkout f/1; git push"
    alvo '/p/a||||push' "git checkout $c; git push"
  done
  for c in mainx xmain; do
    alvo '/p/a|||f/1|push' "git switch -c f/1; git checkout $c; git push"
    alvo "/p/a|||$c|push" "git switch $c; git checkout f/1; git push"
  done
  for c in 'git checkout f/1' 'git checkout mainx' 'git checkout xmain' 'git switch' 'git -C "$X" switch f' 'echo "git switch -c f/1"' 'git commit -m "o git checkout -b f/1"'; do alvo '/p/a||||push' "$c; git push"; done
  alvo '/p/a|/g|||push' 'git switch -c f/1; git --git-dir /g push'
  alvo '/p/a||||push' 'cd $(git rev-parse --show-toplevel); git push'
  alvo '/p/a/x||||push' 'cd "$(git rev-parse --show-toplevel)" && cd x && git push'
  alvo '?||||push' 'cd "$(dirname "$(pwd)")/x y"; git push'
  alvo '/p/a||||push' '(cd b); git push'
  alvo '/p/a/b||||push)' '(cd b; (cd c); git push)'
  # pastas: pessoal, absoluta e desconhecida
  alvo '/casa||||push' 'cd; git push'
  alvo '/casa||||push' 'cd ~; git push'
  for c in '~/x' '$HOME/x' '"${HOME}/x"' '"$HOME"/x'; do alvo '/casa/x||||push' "cd $c; git push"; done
  for c in '$PWD' '"$PWD"' '"${PWD}/"' '"$(pwd)"' '$HOME/../p/a'; do
    case $c in *HOME*) alvo '/casa/../p/a||||push' "cd $c; git push" ;; *) alvo '/p/a||||push' "cd $c; git push" ;; esac
  done
  alvo '/p/a/b/c||||push' 'cd b; cd "$PWD/c"; git push'
  alvo '?||||push' 'cd "$PWDX/c"; git push'
  alvo '?||||push' 'cd "$HOMEX"; git push'
  alvo '?||||push' 'cd "$X"; cd "$PWD/c"; git push'
  alvo '?||||push' 'cd ~ana; git push'
  alvo '/x||||push' 'cd /x; git push'
  for c in 'cd -' 'cd "$X"' 'cd `x`' 'cd x*' 'cd x?' 'cd [x]' 'pushd b; popd' 'cd "$X"; cd b' 'cd "$X"; pushd b'; do alvo '?||||push' "$c; git push"; done
  alvo '/x||||push' 'cd "$X"; cd /x; git push'
  # opções do git
  alvo '/p/a/b/c||||push' 'git -C b -C c push'
  alvo '/p/a/b||||push' 'git -c x.y=z --namespace n --config-env a.b=C -C b push'
  alvo '/p/a/b|/p/a/b/g|/p/a/b/t||push' 'git -C b --git-dir g --work-tree t push'
  alvo '/p/a|/g|/t||push' 'git --git-dir=/g --work-tree=/t push'
  for c in 'git --git-dir "$X" push' 'git --work-tree "$X" push' 'GIT_DIR=x git push' 'GIT_WORK_TREE=x git push'; do
    case $c in *--git-dir*) alvo '?|?|||push' "$c" ;; *--work*) alvo '?||?||push' "$c" ;; *) alvo '?||||push' "$c" ;; esac
  done
  # a chamada termina no separador ou no git seguinte; outro subcomando e outro programa não contam
  for c in ';' '&&' '|' "$nl"; do alvo '/p/a||||push o' "git push o$c echo a/b"; done
  alvo '/p/a||||push "$(' 'git push "$(git -C a/b branch)"'
  alvo '/p/a||||push /p/a/b||||push o' 'git push; git -C b push o'
  alvo '/p/a||||push' 'git log push; meugit push; git push'
}

# O repositório que o comando aponta, e não só o da conversa: "tarefa" está numa branch de tarefa, e
# "principal" e "com espaço" estão na main e têm um token num arquivo novo
r="$temp/apontado"
mkdir -p "$r"
git init -q -b feature/x/1 "$r/tarefa"
mkdir "$r/tarefa/sub"
for nome in principal 'com espaço'; do
  git init -q -b main "$r/$nome"
  mkdir "$r/$nome/sub"
  printf 'TOKEN=%s\n' "$token_falso" >"$r/$nome/config.env"
done
# aponta SAÍDA PASTA MOLDE: troca FAZ no molde por push e por commit, e tenta cada um no seu hook
aponta() {
  caso "$1" bloquear-push-na-main.sh "$(printf '%s\n' "$3" | sed 's/FAZ/push/g')" "$r/$2"
  caso "$1" bloquear-token-em-commit.sh "$(printf '%s\n' "$3" | sed 's/FAZ/commit/g')" "$r/$2"
}
# shellcheck disable=SC2016 # os comandos testados não devem expandir aqui
{
  # aponta o repositório da main, com a conversa na branch de tarefa
  for c in 'cd ../principal && git FAZ' 'cd ../principal; git FAZ -q' 'cd ../principal/sub && git FAZ' "cd $r/principal && git FAZ" \
    "cd ../principal${nl}git FAZ" 'cd "../com espaço" && git FAZ' "cd '../com espaço' && git FAZ" 'cd ../com\ espaço && git FAZ' \
    'cd .. && cd principal && git FAZ' 'cd -P ../principal && git FAZ' 'cd -- ../principal && git FAZ' 'cd ../principal 2>/dev/null && git FAZ' \
    'pushd ../principal && git FAZ' 'if true; then cd ../principal; git FAZ; fi' 'for i in 1; do cd ../principal; git FAZ; done' \
    '(cd ../principal && git FAZ)' '{ cd ../principal; git FAZ; }' 'sh -c "cd ../principal && git FAZ"' "sh -c 'cd ../principal; git FAZ'" \
    'echo ok&&cd ../principal&&git FAZ' 'x=$(cd ../principal && git FAZ)' "cd \\${nl}  ../principal && git FAZ" 'command cd ../principal && git FAZ' \
    'cd "$PASTA"; cd '"$r"'/principal; git FAZ' 'cd ../principal && cd "$(git rev-parse --show-toplevel)" && git FAZ' \
    'git -C ../principal FAZ' 'git -C "../com espaço" FAZ' "git -C '../com espaço' FAZ" 'git -C .. -C principal FAZ' 'git -c a.b=c -C ../principal FAZ' \
    'git -C ../principal -c a.b=c FAZ' 'git --no-pager -C ../principal FAZ' '/usr/bin/git -C ../principal FAZ' 'env A=1 git -C ../principal FAZ' \
    'cd .. && git -C principal FAZ' 'git status; git -C ../principal FAZ' 'git FAZ; git -C ../principal FAZ' 'git -C ../principal FAZ; git FAZ' \
    '"git" -C ../principal FAZ' 'git -C ../principal "FAZ"' 'git -C "$(git rev-parse --show-toplevel)" -C ../principal FAZ' \
    'git --git-dir=../principal/.git --work-tree=../principal FAZ' 'git --git-dir ../principal/.git --work-tree ../principal FAZ' \
    'git -C ../principal --git-dir=.git FAZ' 'git --work-tree=../principal -C ../principal FAZ' '(cd ../principal && echo "1) x" && git FAZ)' \
    '(cd ../principal && git status -m "fix :)" && git FAZ)' 'cd ../principal && git FAZ 2>/dev/null' 'cd ../principal && git FAZ > /tmp/x.log'; do
    aponta 2 tarefa "$c"
  done
  # aponta a branch de tarefa, com a conversa na main; ou cita a outra pasta sem ir a ela
  for c in 'cd ../tarefa && git FAZ' 'git -C ../tarefa FAZ' 'cd ../tarefa/sub && git FAZ' 'git --git-dir=../tarefa/.git --work-tree=../tarefa FAZ'; do
    aponta 0 principal "$c"
  done
  for c in '(cd ../principal && git status); git FAZ' 'x=$(cd ../principal && pwd); git FAZ' 'git -C ../principal status; git FAZ' \
    'echo cd ../principal; git FAZ' 'cd ../principal && cd ../tarefa && git FAZ' 'git -C ../principal log --grep FAZ' "cat > a.md <<'E'${nl}cd ../principal${nl}E${nl}git FAZ" \
    'cd sub && git FAZ'; do
    aponta 0 tarefa "$c"
  done
  # continua na main da conversa
  for c in 'git FAZ' 'cd sub && git FAZ' 'cd "$(git rev-parse --show-toplevel)" && git FAZ' '(cd ../tarefa && git status); git FAZ' 'sh -c "git FAZ"' \
    'cd "$PWD" && git FAZ' 'git -C "$(pwd)" FAZ' 'echo "GIT_WORK_TREE="; git FAZ' 'cd ../tarefa && GIT_DIR=.git git status; cd ../principal && git FAZ' \
    "git log -m \"titulo${nl}cd ../tarefa\" && git FAZ" 'git --work-tree=. FAZ' 'if true; then git FAZ; fi' 'echo a | xargs git FAZ' 'git -C ../tarefa status; git FAZ'; do
    aponta 2 principal "$c"
  done
  # sem como saber qual é o repositório, passa
  for c in 'cd "$PASTA" && git FAZ' 'cd `pwd`/../x && git FAZ' 'cd - && git FAZ' 'popd; git FAZ' 'git -C "$PASTA" FAZ' 'cd ../nada && git FAZ' 'git -C ../nada FAZ' \
    'cd ../princ* && git FAZ' 'GIT_DIR=../tarefa/.git git FAZ' 'export GIT_WORK_TREE=../tarefa; git FAZ' 'git --git-dir="$PASTA" FAZ' 'git --work-tree="$PASTA" FAZ'; do
    aponta 0 principal "$c"
  done
}
# Em UTF-8, o awk do macOS falhava com acento num caminho sem aspas
localidade=${LC_ALL-nenhuma}
LC_ALL=C.UTF-8
export LC_ALL
for c in 'cd ../com\ espaço && git FAZ' 'git -C ../com\ espaço FAZ' 'echo "ação"; cd "../com espaço" && git FAZ'; do
  aponta 2 tarefa "$c"
done
if [ "$localidade" = nenhuma ]; then unset LC_ALL; else LC_ALL=$localidade; fi
caso 2 bloquear-push-na-main.sh 'git -C "../com espaço" push origin main' "$r/tarefa"
caso 0 bloquear-push-na-main.sh 'cd ../principal && git push origin docs/x/2' "$r/tarefa"
caso 2 bloquear-push-na-main.sh 'git push origin docs/x/2; git -C ../principal push' "$r/tarefa"
caso 0 bloquear-push-na-main.sh 'git push origin docs/x/2 2>/dev/null' "$r/principal"
caso 0 bloquear-push-na-main.sh 'cd ../principal && git switch -c feature/y/2 && git push -u origin HEAD' "$r/tarefa"
caso 0 bloquear-push-na-main.sh 'git -C ../principal checkout -b feature/y/2 && git -C ../principal push' "$r/tarefa"
caso 0 bloquear-push-na-main.sh 'cd ../principal && git switch feature/x/9 && git push' "$r/tarefa"
caso 2 bloquear-push-na-main.sh 'git switch -C main && git push' "$r/tarefa"
for c in 'feature/x/1' '-'; do
  for d in checkout switch; do caso 0 bloquear-push-na-main.sh "git $d main && git pull && git checkout $c && git merge main && git push -u origin HEAD" "$r/tarefa"; done
done
caso 0 bloquear-push-na-main.sh 'git checkout main -- a.txt && git push' "$r/tarefa"
caso 2 bloquear-push-na-main.sh 'git switch -c f/1; git checkout main && git push' "$r/principal"
# Nada do que o hook interpreta vale dentro da mensagem do commit
# shellcheck disable=SC2016 # os comandos testados não devem expandir aqui
for m in 'o git switch -c f/1' 'o git switch f/1' 'o git checkout -b f/1' 'o GIT_DIR=x' 'o export GIT_DIR=x' "a${nl}cd ../tarefa" 'a; cd ../tarefa' 'a (cd ../tarefa' 'a :) b' 'pushd ../tarefa' 'a; popd' 'a # b' 'sh -c' 'eval' 'a > b/c' \
  "a${nl}export GIT_WORK_TREE=x" 'a; git -C ../tarefa status' "d'água"; do
  aponta 2 principal "git log -m \"$m\" && git FAZ"
  aponta 2 tarefa "cd ../principal && git log -m \"$m\" && git FAZ"
  case $m in *"'"*) ;; *) aponta 2 principal "git log -m '$m'; git FAZ" ;; esac
done
caso 2 bloquear-token-em-commit.sh 'git commit -m "corrige a leitura de GIT_DIR= no hook"' "$r/principal"
# shellcheck disable=SC2016 # o comando testado não deve expandir aqui
caso 2 bloquear-push-na-main.sh 'git -C ../principal push -o "$(gh api a/b)"' "$r/tarefa"
# shellcheck disable=SC2016 # o comando testado não deve expandir aqui
caso 2 bloquear-push-na-main.sh 'git -C ../principal push origin "$(git -C a/b branch --show-current)"' "$r/tarefa"
git -C "$r/principal" add config.env
caso 2 bloquear-token-em-commit.sh 'git -C ../principal commit' "$r/tarefa"
git -C "$r/principal" -c user.name=t -c user.email=t@t commit -q -m a
caso 0 bloquear-token-em-commit.sh 'git -C ../principal commit' "$r/tarefa"
printf 'OUTRO=%s\n' "$token_falso" >>"$r/principal/config.env"
caso 2 bloquear-token-em-commit.sh 'git -C ../principal commit -a' "$r/tarefa"
git init -q "$r/acento"
printf 'TOKEN=%s\n' "$token_falso" >"$r/acento/configuração.env"
caso 2 bloquear-token-em-commit.sh 'git add . && git commit -m x' "$r/acento"

# O push com a main escrita é barrado até no repositório que não se sabe qual é
caso 2 bloquear-push-na-main.sh 'git -C "../a b" push origin main' "$r/tarefa"
caso 2 bloquear-push-na-main.sh 'git -C ../principal push; echo a/b' "$r/tarefa"
git init -q -b master "$r/mestre"
caso 2 bloquear-push-na-main.sh 'git -C ../mestre push' "$r/tarefa"
# Arquivo ignorado não vai no commit
printf 'config.env\n' >"$r/mestre/.gitignore"
printf 'TOKEN=%s\n' "$token_falso" >"$r/mestre/config.env"
caso 0 bloquear-token-em-commit.sh 'git -C ../mestre commit' "$r/tarefa"
# A pasta que não existe não vira a pasta em que o hook roda
printf 'x=%s\n' "$token_falso" >"$r/principal/novo.env"
cd "$r/principal" || exit 1
aponta 0 tarefa 'cd ../nada && git FAZ'
cd "$raiz" || exit 1
# Com o awk falhando, vale o repositório da conversa
mkdir "$temp/sem-awk"
printf '#!/bin/sh\nexit 1\n' >"$temp/sem-awk/awk"
chmod +x "$temp/sem-awk/awk"
caminho=$PATH
PATH="$temp/sem-awk:$PATH"
aponta 2 principal 'git FAZ'
aponta 0 tarefa 'git FAZ'
PATH=$caminho

# Skill não chamada: avisa no commit e no PR e barra o merge, só quando a skill do passo não aparece na
# conversa depois da criação da última branch, ou se o último resumo automático a tirou da conversa
conversa="$temp/conversa.jsonl"
skill() { jq -nc --arg s "$1" --arg m "${2:-msg_skill}" '{type:"assistant",message:{id:$m,content:[{type:"tool_use",id:"s1",name:"Skill",input:{skill:$s}}]}}'; }
rodou() { jq -nc --arg c "$1" --arg i "${2:-b1}" '{type:"assistant",message:{id:"msg_bash",content:[{type:"tool_use",id:$i,name:"Bash",input:{command:$c}}]}}'; }
# Forma copiada de um registro real do Claude Code 2.1.352
barra() { jq -nc --arg s "$1" '{type:"user",message:{role:"user",content:("<command-message>" + $s + "</command-message>\n<command-name>/" + $s + "</command-name>")}}'; }
# Formas copiadas de registros reais do Claude Code 2.1.347 e 2.1.358: o anexo com as skills vem depois da linha do resumo
resumo() { printf '%s\n' '{"type":"system","subtype":"compact_boundary"}' '{"type":"user","isCompactSummary":true,"message":{"role":"user","content":"Resumo da conversa"}}'; }
devolve() { jq -nc '{type:"attachment",attachment:{type:"invoked_skills",skills:[$ARGS.positional[] | {name:.,path:("plugin:" + .),content:"Texto da skill"}]}}' --args "$@"; }
aviso() { # esperado (skills separadas por espaço, "barra", ou nada), descrição, comando, campos a mais da entrada
  mais=${4:-}; [ -n "$mais" ] || mais='{}'
  lida=$conversa
  # No merge, o hook espera o próprio comando aparecer na conversa, como no Claude Code (ensaio na 2.1.352)
  case $3 in
    *merge*|*PullRequest*) if [ -r "$conversa" ]; then lida="$temp/com-o-comando.jsonl"; { cat "$conversa"; rodou "$3" agora; } >"$lida"; fi ;;
  esac
  saida=$(jq -n --arg c "$3" --arg t "$lida" --argjson m "$mais" \
    '{hook_event_name:"PreToolUse",tool_name:"Bash",tool_use_id:"agora",transcript_path:$t,tool_input:{command:$c}} + $m' |
    sh "$hooks/avisar-skill-nao-chamada.sh" 2>&1)
  codigo=$?
  obtido=$(printf '%s' "$saida" | jq -r 'select(.hookSpecificOutput | .hookEventName == "PreToolUse" and (has("permissionDecision") | not)) | .hookSpecificOutput.additionalContext' 2>/dev/null |
    grep -oE '(git-criar-commit|github-criar-pr|github-mesclar-pr)' | tr '\n' ' ' | sed 's/ $//')
  if [ "$codigo" -eq 2 ]; then
    case $saida in "Bloqueado pelo plugin base: "*github-mesclar-pr*) obtido=barra codigo=0 ;; esac
  fi
  [ -z "$saida" ] || [ -n "$obtido" ] || obtido="saída inesperada: $saida"
  if [ "$codigo" -eq 0 ] && [ "$obtido" = "$1" ]; then printf 'ok    aviso  %s\n' "$2"
  else printf 'FALHA aviso  %s: esperado "%s", obtido "%s" (saída %s)\n' "$2" "$1" "$obtido" "$codigo"; falhas=$((falhas + 1)); fi
}
rodou 'git status' >"$conversa"
aviso 'git-criar-commit' 'commit sem a skill' 'git commit -m x'
aviso 'github-criar-pr' 'PR sem a skill' 'gh pr create --title t --body-file pr.md'
aviso 'github-criar-pr' 'PR pela API' 'gh api -X POST "repos/a/b/pulls" -f title=t'
aviso 'github-criar-pr' 'PR pela API, só com o método' 'gh api -X POST repos/a/b/pulls'
aviso 'github-criar-pr' 'PR pela API, com o método implícito' 'gh api repos/a/b/pulls -f title=t'
aviso 'barra' 'merge sem a skill' 'gh pr merge 12 --merge'
# shellcheck disable=SC2016 # o comando traz as variáveis literais
aviso 'barra' 'merge pela API' 'gh api -X PUT "repos/$r/pulls/$pr/merge" -f merge_method=merge'
aviso 'git-criar-commit github-criar-pr' 'commit e PR no mesmo comando' 'git commit -m x && gh pr create --fill'
# Formas de chamar: prefixos, o que vem depois e heredoc, em cada passo
for par in 'git-criar-commit|git commit' 'github-criar-pr|gh pr create' 'github-mesclar-pr|gh pr merge'; do
  p=${par%%|*}; c=${par#*|}
  [ "$p" != github-mesclar-pr ] || p=barra
  for forma in "env A=1 $c -x" "sudo $c -x" "if true; then $c -x; fi" "for i in 1; do $c -x; done" "x=\$($c -x)" "x=\$($c)" "sh -c \"$c\"" "sh -c '$c'" \
    "echo x | xargs $c" "/usr/bin/$c -x" "$c; ls" "$c|cat" "$c&&ls" "$c || ls" "($c)" "$c \\${nl}  -x" "$c -F - <<'EOF'${nl}texto${nl}EOF" "bash <<'EOF'${nl}$c -x${nl}EOF"; do
    aviso "$p" "forma: $(printf '%s' "$forma" | head -n 1)" "$forma"
  done
  aviso '' "$c num heredoc que só grava texto" "cat > a.md <<'E'${nl}$c -x${nl}E"
done
for c in 'git -C "pasta com espaço" commit -m x' 'git -c user.name="Fulano de Tal" commit -m x' 'git --git-dir /x/.git --work-tree /x commit' 'git --no-pager commit' 'git --namespace x commit'; do
  aviso 'git-criar-commit' "opção do git: $c" "$c"
done
for c in 'gh pr -R a/b create --fill' 'gh pr --repo=a/b create' 'gh pr new --fill' "gh api repos/a/b/pulls \\${nl}  -f title=x" 'gh api --method POST repos/a/b/pulls' \
  'gh api --method "POST" repos/a/b/pulls' 'gh api repos/a/b/pulls -F title=@t' 'gh api repos/a/b/pulls --field title=t' 'gh api repos/a/b/pulls --raw-field title=t' \
  'gh api repos/a/b/pulls --input a.json' "gh api graphql -f query='mutation { createPullRequest(input: {}) { x } }'"; do
  aviso 'github-criar-pr' "cria PR: $(printf '%s' "$c" | head -n 1)" "$c"
done
for c in 'gh pr --repo a/b merge 3' "gh api -X PUT \\${nl}  repos/a/b/pulls/3/merge" 'gh api --method "PUT" repos/a/b/pulls/3/merge' 'gh api --method=PUT repos/a/b/pulls/3/merge' \
  "gh api graphql -f query='mutation { mergePullRequest(input: {}) { x } }'"; do
  aviso 'barra' "mescla: $(printf '%s' "$c" | head -n 1)" "$c"
done
tab=$(printf '\t')
# O merge só é barrado onde é comando: o texto entre aspas não conta, e o que um shell executa conta
# shellcheck disable=SC2016 # os comandos trazem as variáveis literais
for c in 'gh -R a/b pr merge 3' 'gh --repo=a/b pr merge 3' 'gh pr merge 3 --auto --merge' 'gh pr merge "$pr"' '"gh" pr merge 3' 'cd "a b" && gh pr merge 3' \
  'gh api -X PUT "repos/$(gh repo view --json nameWithOwner --jq .nameWithOwner)/pulls/3/merge"' 'gh api -X PUT repos/a/b/pulls/$(gh pr view --json number --jq .number)/merge' \
  'gh api -X PUT repos/a/b/pulls/`gh pr view --json number --jq .number`/merge' "gh api --jq '.merged | not' -X PUT repos/a/b/pulls/3/merge" 'gh api -XPUT repos/a/b/pulls/3/merge' \
  'gh api -X put repos/a/b/pulls/3/merge' 'gh api /repos/a/b/pulls/3/merge --method PUT' 'echo "$(gh pr merge 3)"' 'echo "`gh pr merge 3`"' 'eval "gh pr merge 3"' 'bash -ec "gh pr merge 3"' \
  "xargs -I{} sh -c 'gh pr merge {}'" 'bash -o pipefail -c "gh pr merge 3"' 'bash +x -c "gh pr merge 3"' "zsh -c \$'gh pr merge 3'" 'dash -c "gh pr merge 3"' 'ksh -c "gh pr merge 3"' 'gh pr merge>x' 'gh pr merge<x' \
  'sh -c "x=\"a b\"; gh pr merge 3"' "gh pr comment 3 -b 'pronto; vai' && gh pr merge 3" "echo a # it's${nl}gh pr merge 3" 'echo \"; gh pr merge 3; echo \"' \
  'echo $((1 + 2)); gh pr merge 3' '(cd x; (gh pr merge 3))' 'x="$(echo "a b")"; gh pr merge 3' "echo ''; gh pr merge 3" 'echo "a; gh pr merge 3' 'gh pr merge 3 --body "veja --help aqui"' \
  'echo ${x#a}; gh pr merge 3' "gh api graphql -f query='mutation { enablePullRequestAutoMerge(input: {}) { x } }'" "gh api graphql -f query='mutation { enqueuePullRequest(input: {}) { x } }'" \
  "gh api -X PUT 'repos/a/b/pulls/3/merge'" "gh api graphql -f query='mutation { mergePullRequest (input: {}) { x } }'" 'gh pr merge a--help' \
  'gh api -q ".a;.b" -X PUT repos/a/b/pulls/3/merge' 'gh api -q ".a&.b" -X PUT repos/a/b/pulls/3/merge' "gh api -q '.a${nl}.b' -X PUT repos/a/b/pulls/3/merge" \
  'gh -R "a\"b" pr merge 3' "gh -R a\\'b pr merge 3" 'echo $(echo a) $(gh pr merge 3)' 'sh -c "gh pr merge 3' 'bash -e -u -c "gh pr merge 3"' "echo 'a\\'; gh pr merge 3; echo '\\'" \
  "sh -c 'echo \\\"; gh pr merge 3; echo \\\"'" 'sh -c "echo \"\$(gh pr merge 3)\""' 'sh -c "echo \"\`gh pr merge 3\`\""' \
  'sh -ce "gh pr merge 3"' 'bash -Ec "gh pr merge 3"' 'bash -c -- "gh pr merge 3"' '"bash" -c "gh pr merge 3"' "'bash' -c 'gh pr merge 3'" 'eval -- "gh pr merge 3"' 'bash -c -e +x "gh pr merge 3"' 'bash -c -o pipefail "gh pr merge 3"' 'bash -c +o pipefail -e "gh pr merge 3"' \
  'gh api "repos/a/b/pulls/3/merge?merge_method=squash" -X PUT' 'gh api repos/a/b/pulls/3/merge/ -X PUT' \
  "bash 2>&1 <<'E'${nl}gh pr merge 3${nl}E" "/bin/sh <<'E'${nl}gh pr merge 3${nl}E" "cat <<'E' | bash -s${nl}gh pr merge 3${nl}E" "cat a.sh - <<'E' | tee x | /bin/sh${nl}gh pr merge 3${nl}E" \
  "zsh <<'E'${nl}gh pr merge 3${nl}E" "dash <<'E'${nl}gh pr merge 3${nl}E" "ksh <<'E'${nl}gh pr merge 3${nl}E" "source /dev/stdin <<'E'${nl}gh pr merge 3${nl}E" \
  "bash &>x <<'E'${nl}gh pr merge 3${nl}E" "cat a.sh <<< x${nl}gh pr merge 3${nl}x" \
  "eval \"\$(cat <<'E'${nl}gh pr merge 3${nl}E${nl})\"" "cat > a.sh <<'E'${nl}x${nl}E${nl}gh pr merge 3" "cat > a.sh <<'E'${nl}gh pr merge 3" "cat > a.sh <<-E${nl}x${nl}${tab}E${nl}gh pr merge 3" \
  "gh api graphql -F query=@- <<'E'${nl}mutation { mergePullRequest(input: {}) { x } }${nl}E"; do
  aviso 'barra' "mescla: $(printf '%s' "$c" | head -n 1)" "$c"
done
# O heredoc conta quando a linha traz um shell sem arquivo de script, em qualquer posição, e não conta nos outros casos
# shellcheck disable=SC2016 # os comandos trazem as variáveis literais
for l in "cat <<'E' |bash" "cat <<'E' |sh -s" "cat <<'E' 2>&1 | bash" "cat <<'E' |& bash" "(bash) <<'E'" "bash>x <<'E'" "bash 2>x <<'E'" "cat <<'E' | bash>x" "cat <<'E' | (bash)" "cat <<'E' | tee >(bash)" \
  "\"bash\" <<'E'" "cat <<'E' | 'bash'" "{ bash; } <<'E'" 'while read -r l; do eval "$l"; done <<E' 'cat <<E | while read -r l; do sh -c "$l"; done' 'bash -o pipefail <<E' 'bash -O extglob <<E' \
  'bash -es <<E' 'bash -es x <<E' 'sh -c "$(cat)" x <<E' 'bash $opcoes <<E' 'bash /dev/stdin <<E' 'bash /dev/fd/0 <<E' 'bash <<E x' 'sh a.sh | bash <<E' 'ssh casa bash <<E' "bash -c 'bash' <<E" 'docker exec c-sh bash <<E' 'bash 0<x <<E' 'docker run -i bash bash <<E' 'sudo -u zsh  sh <<E' 'docker exec -i ksh dash <<E' 'sudo -u dash sh <<E' 'docker run sh bash <<E' 'cat <<E | docker run -i bash sh' 'bash 2>&1 <<E'; do
  aviso 'barra' "heredoc lido por um shell: $l" "$l${nl}gh pr merge 3${nl}E"
done
# shellcheck disable=SC2016 # os comandos trazem as variáveis literais
for l in 'sh a.sh; cat <<E' 'sh -eu a.sh 2>&1 && cat <<E' 'sh "$pasta/a.sh"; cat <<E' 'sh ${pasta}/a.sh; cat <<E' 'cat <<E && sh "$f"' 'sh "$pasta"/a.sh; cat <<E' 'sh bash.sh; cat <<E' 'TESTE=a.sh sh b.sh; cat <<E' 'sh a.sh bash b.sh; cat <<E' 'sh dash/a.sh; cat <<E' "sh '/x/a.sh'; cat <<E" 'bash ~/a.sh; cat <<E' 'bash /x/a.sh; cat <<E' 'zsh _a; cat <<E' 'dash a; cat <<E' 'ksh 1a; cat <<E' \
  'gh issue create -t "usa o sh do sistema" -F - <<E' 'cat bash/x sh.d/y <<E' 'gh repo create --source . <<E' \
  'cat a.sh xsh; cat Xsh; cat 1sh; cat x_sh; cat x-sh <<E' 'cat a.sh shx shX sh1 sh_ sh.md sh-x sh/y <<E' 'sh a.sh 2>/dev/null; cat <<E' 'sh A.sh; cat <<E' 'sh ./a.sh; cat <<E' '(bash a.sh); cat <<E' 'sh  -e  -u  a.sh; cat <<E'; do
  aviso '' "heredoc que nenhum shell lê: $l" "$l${nl}gh pr merge 3${nl}E"
done
aviso 'barra' 'conta com deslocamento de bits não é heredoc' "echo \$((1<<2))${nl}gh pr merge 3${nl}2"
# shellcheck disable=SC2016 # os comandos trazem as variáveis literais
for c in 'grep -rn "gh pr merge" .' "grep -rn 'gh pr merge 3' ." 'echo "rode gh pr merge 3 depois"' 'echo "antes; gh pr merge 3; depois"' "printf '%s\n' 'x | gh pr merge 3'" "x='gh pr merge 3'" 'echo "a${nl}gh pr merge 3"' \
  'ls # gh pr merge 3' "ls; # gh pr merge 3${nl}ls" "# gh pr merge 3${nl}ls" 'grep "gh api -X PUT repos/a/b/pulls/3/merge" a.md' "awk '/gh pr merge/ { print \$(NF) }' a" 'echo "(gh pr merge 3)"' 'finish -c "gh pr merge 3"' \
  'gh api repos/a/b/pulls/3/merge --jq "-X PUT"' 'gh search code "enqueuePullRequest("' 'gh help pr merge' "sh -c 'grep \"gh pr merge\" a.md'" "echo \$'it\\'s gh pr merge 3'" 'gh pr merge --help' 'gh pr merge --disable-auto 3' 'ls;# gh pr merge 3' 'ls &# gh pr merge 3' 'ls |# gh pr merge 3' '(# gh pr merge 3' 'echo "a & gh pr merge 3"' "echo 'a \"gh\" pr merge 3'" \
  "echo 'gh${tab}pr${tab}merge'" "ls${tab}# gh pr merge 3" "ls${nl}# gh pr merge 3${nl}ls" "echo '\$(gh pr merge 3)'" "echo '\`gh pr merge 3\`'" 'git log a-gh pr merge' \
  'sh -c "echo \"gh pr merge 3\""' 'sh -c "echo \\\\" "gh pr merge 3"' 'sh -c "echo a\;gh pr merge 3"' "sh -c 'ls' \"gh pr merge 3\"" "gh api graphql -f query='{ __type(name: \"MergePullRequestInput\") { name } }'" \
  './a.sh -c "gh pr merge 3"' 'grep -rn eval -e "gh pr merge 3" .' 'gh pr merge -h' "cat > a.sh <<'E'${nl}gh pr merge 3${nl}E" "cat > a.sh <<'E'${nl}x${nl}E${nl}ls" "cat > a.sh <<E && sh b.sh${nl}gh pr merge 3${nl}E" \
  "cat > a.sh <<-E${nl}gh pr merge 3${nl}${tab}${tab}E" "cat > a.sh <<-'E'${nl}gh pr merge 3${nl}${tab}E" "cat > a-sh <<'E'${nl}gh pr merge 3${nl}E" "cat > sh.md <<'E'${nl}gh pr merge 3${nl}E" "cat > a.sh << 'E'${nl}gh pr merge 3${nl}E" \
  "cat > a.sh <<\"FIM_1\"${nl}gh pr merge 3${nl}FIM_1" "sh a.sh | tee x <<'E'${nl}gh pr merge 3${nl}E" "cat <<'E' | tee x; sh b.sh${nl}gh pr merge 3${nl}E" "cat <<'E' | tee x && sh b.sh${nl}gh pr merge 3${nl}E" \
  "cat > x_sh <<'E'${nl}gh pr merge 3${nl}E" "sh a.sh; gh pr comment 3 --body-file - <<'E'${nl}O \`gh pr merge\` barra${nl}E" "sh a.sh && cat <<'E' | tee b.sh${nl}gh pr merge 3${nl}E" \
  'gh pr merges 3' 'medieval "gh pr merge 3"' 'sh a.sh "gh pr merge 3"' 'sh -x "gh pr merge 3"' 'gh api -X PUT repos/a/b/pulls/3/merges' 'gh api -X POST repos/a/b/pulls/3/merge'; do
  aviso '' "só cita o merge: $(printf '%s' "$c" | head -n 1)" "$c"
done
aviso 'git-criar-commit' 'commit que cita o merge na mensagem só avisa' 'git commit -m "barra o gh pr merge 3 sem a skill"'
for c in "git add a.sh && git commit -m \"\$(cat <<'X'${nl}O \`gh pr merge\` barra${nl}X${nl})\"" "git add a.sh && git commit -F - <<'X'${nl}\`gh api -X PUT repos/a/b/pulls/3/merge\`${nl}X"; do
  aviso 'git-criar-commit' "commit de script que cita o merge num heredoc só avisa: $(printf '%s' "$c" | head -n 1)" "$c"
done
aviso 'barra' 'commit e merge no mesmo comando' 'git commit -m x && gh pr merge 3'
# Comando parecido não é o passo
for c in 'git log --grep commit' 'git show commit' 'git commit-tree abc' 'git status' 'gh pr view 12 --json mergeCommit' 'gh pr list --search create' \
  'gh api repos/a/b/pulls' 'gh api -X GET repos/a/b/pulls -f state=open' 'gh api repos/a/b/pulls/12' 'gh api -X PATCH repos/a/b/pulls/12 -f body=x' \
  'gh api repos/a/b/pulls/12/merge' 'gh api -X POST repos/a/b/pulls/12/comments -f body=x' 'git merge origin/main' \
  'gh pr created' 'gh pr merged' 'gh search code "createPullRequest("' 'gh search code "mergePullRequest("' 'gh api -X PUT repos/a/b/pulls/12/merges' 'gh api graphql -f query="{ pullRequest(number: 1) { id } }"' \
  'git commit --help' 'git commit --dry-run' 'gh pr create --help' 'gh pr merge --disable-auto 3' 'git -C commit status'; do
  aviso '' "parecido: $(printf '%s' "$c" | head -n 1)" "$c"
done
# Com a skill chamada, cala
skill base:git-criar-commit >>"$conversa"
aviso '' 'commit com a skill' 'git commit -m x'
aviso 'github-criar-pr' 'a skill de um passo não vale para outro' 'gh pr create --fill'
skill outro:github-criar-pr >>"$conversa"
aviso 'github-criar-pr' 'skill de outro plugin não vale' 'gh pr create --fill'
skill github-criar-pr >>"$conversa"; barra base:github-mesclar-pr >>"$conversa"
aviso '' 'skill sem o prefixo do plugin' 'gh pr create --fill'
aviso '' 'skill chamada pelo usuário com a barra' 'gh pr merge 12'
jq -nc '{type:"user",message:{content:[{type:"text",text:"<command-message>base:github-mesclar-pr</command-message>\n<command-name>/base:github-mesclar-pr</command-name>"}]}}' >"$conversa"
aviso '' 'barra gravada em lista' 'gh pr merge 12'
# Branch criada em outro repositório não recomeça a contagem, e na dúvida ela conta
aqui="$temp/aqui"; fora="$temp/fora"
for r in "$aqui" "$fora"; do
  git init -q -b main "$r"; git -C "$r" -c user.name=t -c user.email=t@t commit -q --allow-empty -m a
done
git -C "$aqui" switch -q -c feature/daqui/1
git -C "$aqui" switch -q -c feature/apagada/2
git -C "$aqui" switch -q main
git -C "$aqui" branch -q -D feature/apagada/2
git -C "$aqui" branch -q feature/sem-checkout/3
git -C "$fora" switch -q -c docs/ensaio/1
mkdir "$aqui/sub" "$aqui/abcd efg" "$temp/solta"
git -C "$aqui" worktree add -q "$temp/arvore" -b feature/arvore/4
git -C "$aqui" switch -q -c feature/completa/5-x
git -C "$aqui" switch -q main
git -C "$aqui" branch -q -D feature/completa/5-x
git -C "$aqui" commit -q --allow-empty -m "docs/citada/6" 2>/dev/null ||
  git -C "$aqui" -c user.name=t -c user.email=t@t commit -q --allow-empty -m "docs/citada/6"
depois_de() { # esperado, descrição, comando que criou a branch [comando do passo] [cwd]
  { skill base:git-criar-commit; rodou "$3"; } >"$conversa"
  aviso "$1" "$2" "${4:-git commit -m x}" "$(jq -nc --arg d "${5-$aqui}" '{cwd:$d}')"
}
# shellcheck disable=SC2016 # os comandos trazem as variáveis literais
{
depois_de '' 'switch -c num repositório descartável' 'cd $S/ens; git switch -q -c docs/ensaio/1'
depois_de '' 'checkout -b de fora' 'git checkout -q -b docs/ensaio/1'
depois_de '' 'switch --create de fora' 'git switch --create docs/ensaio/1'
depois_de '' 'gh issue develop --name de fora' 'gh issue develop 1 --name docs/ensaio/1 --checkout'
depois_de '' 'gh issue develop --name= de fora' 'gh issue develop 1 --name=docs/ensaio/1 --checkout'
depois_de '' 'duas de fora' 'git switch -c docs/ensaio/1; git switch -c docs/ensaio/2'
depois_de '' 'commit com cd entre aspas simples' 'git switch -c docs/ensaio/1' "cd '$aqui' && git commit -m x"
depois_de '' 'commit com cd entre aspas duplas' 'git switch -c docs/ensaio/1' "cd \"$aqui\" && git commit -m x"
depois_de '' 'commit com git -C relativo' 'git switch -c docs/ensaio/1' 'git -C sub commit -m x'
depois_de 'git-criar-commit' 'worktree novo junto de uma de fora' 'git worktree add ../w -b x && git switch -c docs/ensaio/1'
for f in '-C' '--force-create' '-qc'; do depois_de '' "switch $f de fora" "git switch $f docs/ensaio/1"; done
for f in '-B' '-qb'; do depois_de '' "checkout $f de fora" "git checkout $f docs/ensaio/1"; done
for f in ')' '&' '|' '>x' ' 2>&1'; do depois_de '' "nome seguido de $f" "(git switch -c docs/ensaio/1$f"; done
depois_de '' 'nome entre aspas duplas' 'git switch -c "docs/ensaio/1"'
depois_de '' 'nome entre aspas simples' "git switch -c 'docs/ensaio/1'"
for c in 'true;cd sub;git commit -m x' 'true&&cd sub && git commit -m x' '(cd sub; git commit -m x)' 'if true; then cd sub; git commit -m x; fi' \
  'echo x|cd sub;git commit -m x' 'git -C sub;git commit -m x' 'cd "abcd efg" && git commit -m x' "cat > a.md <<'E'${nl}cd /nada${nl}E${nl}git commit -m x"; do
  depois_de '' "passo aqui: $(printf '%s' "$c" | head -n 1)" 'git switch -c docs/ensaio/1' "$c"
done
depois_de '' 'nome que é parte de um daqui' 'git switch -c feature/completa/5'
depois_de '' 'nome que só aparece na mensagem de um commit daqui' 'git switch -c docs/citada/6'
depois_de '' 'branch daqui não usada, commit num worktree' 'git switch -c docs/ensaio/1' 'git commit -m x' "$temp/arvore"
depois_de 'git-criar-commit' 'branch daqui apagada, commit num worktree' 'git switch -c feature/apagada/2' 'git commit -m x' "$temp/arvore"
depois_de 'git-criar-commit' 'branch usada só num worktree' 'git switch -c feature/arvore/4'
depois_de 'git-criar-commit' 'um nome escrito e outro em variável' 'git switch -c docs/ensaio/1; git switch -c "$b"'
depois_de 'git-criar-commit' 'gh issue develop sem nome junto de um de fora' 'gh issue develop 5 --checkout; git switch -c docs/ensaio/1'
depois_de 'git-criar-commit' 'gh issue develop -n junto de um de fora' 'gh issue develop 5 -n x -c; git switch -c docs/ensaio/1'
depois_de 'git-criar-commit' 'commit com cd para pasta que não é repositório' 'git switch -c docs/ensaio/1' "cd $temp/solta && git commit -m x; cd $aqui"
for c in 'git -c user.name=x -C ../fora commit -m x' 'git --no-pager -C ../fora commit' '/usr/bin/git -C ../fora commit' \
  'git --git-dir ../fora/.git commit' 'git --git-dir=../fora/.git commit' 'git --work-tree=../fora commit' \
  'true;cd ../fora;git commit' 'true&&cd ../fora && git commit' '(cd ../fora; git commit)' 'x|cd ../fora;git commit' 'if true; then cd ../fora; git commit; fi' 'GIT_DIR=../fora/.git git commit' \
  'GIT_WORK_TREE=../fora git commit' 'pushd ../fora && git commit'; do
  depois_de 'git-criar-commit' "passo em outro repositório: $c" 'git switch -c docs/ensaio/1' "$c"
done
# Aqui as skills do PR e do merge foram chamadas antes: só a criação da branch pode pedir de novo
passo() { # esperado, descrição, comando do passo
  { skill base:github-criar-pr; skill base:github-mesclar-pr; rodou 'git switch -c docs/ensaio/1'; } >"$conversa"
  aviso "$1" "$2" "$3" "$(jq -nc --arg d "$aqui" '{cwd:$d}')"
}
passo '' 'PR aqui, depois de branch de fora' 'gh pr create --fill'
passo '' 'merge aqui, numa pasta com espaço no nome' 'cd "abcd efg" && gh pr merge 3'
passo 'barra' 'merge em outro repositório, pelo cd' 'cd ../fora && gh pr merge 3'
passo 'github-criar-pr' 'PR em outro repositório, com -R' 'gh pr create -R a/fora --fill'
passo 'github-criar-pr' 'PR em outro repositório, com --repo=' 'gh pr create --repo=a/fora --fill'
passo 'github-criar-pr' 'PR em outro repositório, com -R colado' 'gh pr create -Ra/fora --fill'
passo 'github-criar-pr' 'PR em outro repositório, com GH_REPO' 'GH_REPO=a/fora gh pr create --fill'
passo 'barra' 'merge pela URL do PR' 'gh pr merge https://github.com/a/fora/pull/3 --merge'
passo '' 'URL fora do comando do PR' 'gh pr create --title t --body x; echo https://exemplo'
passo 'barra' 'merge pela API em outro repositório' 'gh api -X PUT repos/a/fora/pulls/3/merge'
for c in "sh -c 'cd ../fora && git commit -m x'" 'sh -c "cd ../fora && git commit -m x"' 'x=`cd ../fora; git commit -m x`' "sh -c 'pushd ../fora && git commit'" \
  'true;pushd ../fora;git commit' 'true&&pushd ../fora&&git commit' '(pushd ../fora; git commit)' 'true|pushd ../fora;git commit'; do
  depois_de 'git-criar-commit' "passo em outro repositório: $c" 'git switch -c docs/ensaio/1' "$c"
done
for c in 'true; git -C sub commit -m x' 'true;git -C sub commit -m x' 'true&&git -C sub commit -m x' 'true|git -C sub commit -m x' '(git -C sub commit -m x)'; do
  depois_de '' "git -C daqui depois de separador: $c" 'git switch -c docs/ensaio/1' "$c"
done
depois_de 'git-criar-commit' 'commit com cd para fora de repositório' 'git switch -c docs/ensaio/1' "cd $temp && cd $aqui && git commit -m x"
depois_de '' 'branch de fora, com cd até aqui no commit' 'git switch -c docs/ensaio/1' "cd $aqui || exit 1; git commit -m x"
depois_de '' 'commit numa subpasta' 'git switch -c docs/ensaio/1' 'git commit -m x' "$aqui/sub"
depois_de 'git-criar-commit' 'branch daqui' 'git switch -c feature/daqui/1'
depois_de 'git-criar-commit' 'branch daqui já apagada, pelo reflog' 'git checkout -b feature/apagada/2'
depois_de 'git-criar-commit' 'branch daqui sem checkout no reflog' 'gh issue develop 3 --name feature/sem-checkout/3 -c'
depois_de 'git-criar-commit' 'uma daqui e outra de fora' 'git switch -c docs/ensaio/1; git switch -c feature/daqui/1'
depois_de 'git-criar-commit' 'nome em variável' 'git switch -c "$tipo/$resumo/$issue"'
depois_de 'git-criar-commit' 'gh issue develop sem o nome' 'gh issue develop 1 --checkout'
depois_de 'git-criar-commit' 'worktree novo' 'git worktree add ../w -b docs/ensaio/1'
depois_de '' 'worktree add só citado num heredoc' "cat > a.md <<'E'${nl}git worktree add${nl}E${nl}git switch -c docs/ensaio/1"
depois_de 'git-criar-commit' 'commit com cd em variável' 'git switch -c docs/ensaio/1' 'cd "$R" && git commit -m x'
depois_de 'git-criar-commit' 'sessão fora de repositório' 'git switch -c docs/ensaio/1' 'git commit -m x' "$temp"
depois_de 'git-criar-commit' 'sem a pasta da conversa' 'git switch -c docs/ensaio/1' 'git commit -m x' ''
depois_de 'git-criar-commit' 'branch criada no repositório do git -C' 'git switch -c docs/ensaio/1' 'git -C ../fora commit -m x'
depois_de 'git-criar-commit' 'branch criada no repositório do cd' 'git switch -c docs/ensaio/1' "cd '$fora' && git commit -m x"
}
# A pasta do próprio comando prova que a branch nasceu em outro repositório, com o nome em variável ou com o
# passo feito pelo gh api. Sem a prova, a criação conta
some="/tmp/ensaio-apagado-$$"
# shellcheck disable=SC2016 # a variável vai literal no comando
merge_api='gh api -X PUT "repos/$r/pulls/3/merge" -f merge_method=merge'
git init -q -b main "$temp/publicado"; git -C "$temp/publicado" remote add origin git@github.com:a/b.git
git init -q -b main "$temp/clone"; git -C "$temp/clone" remote add origin "$aqui"
git -C "$aqui" worktree add -q "$temp/arvore apagada" -b feature/arvore-apagada/5; rm -rf "$temp/arvore apagada"
criou() { # esperado (nada, ou "pede"), descrição, comando que criou a branch [passos]
  for p in ${4:-commit pr merge api}; do
    case $p in
      commit) q=git-criar-commit c='git commit -m x' ;;
      pr) q=github-criar-pr c='gh pr create --fill' ;;
      merge) q=barra c='gh pr merge 3' ;;
      api) q=barra c=$merge_api ;;
    esac
    [ "$1" = pede ] || q=""
    { skill base:git-criar-commit; skill base:github-criar-pr; skill base:github-mesclar-pr; rodou "$3"; } >"$conversa"
    aviso "$q" "$2 ($p)" "$c" "$(jq -nc --arg d "$aqui" '{cwd:$d}')"
  done
}
real=$(cd "$temp" && pwd -P)
git init -q -b main "$temp/aqui2"
git -C "$fora" worktree add -q "$temp/de-fora-apagada" -b docs/arvore/7; rm -rf "$temp/de-fora-apagada"
# shellcheck disable=SC2016 # os comandos trazem as variáveis literais
{
criou '' 'ensaio apagado, nome em variável' "cd $some && git switch -q -c t\$p main"
criou '' 'ensaio apagado, nome escrito' "cd $some && git switch -q -c t1 main"
criou '' 'ensaio que ainda existe' "cd $fora && git switch -q -c t\$p main"
for d in /tmp /var/tmp /var/folders /private/tmp /private/var/tmp /private/var/folders; do
  criou '' "ensaio apagado em $d" "cd $d/ensaio-apagado-$$/a && git switch -c \$b" commit
done
criou '' 'repositório com o caminho daqui no começo do dele' "cd $temp/aqui2 && git switch -c \$b" commit
criou '' 'clone local do repositório' "cd $temp/clone && git switch -c \$b"
for c in "git -C $fora switch -c \$b" "git -C '$fora' checkout -qb \$b" "pushd $fora; git switch --create \$b" "(cd \"$fora\"; git switch -C \$b)" \
  "sh -c 'cd $fora && git switch -c \$b'" "x=\`cd $fora; git switch -c \$b\`" "if true; then cd $fora; git checkout -B \$b; fi" "cd $fora && git worktree add ../w -b \$b" \
  "E=$fora; cd \$E; git switch -c \$b" "E=$fora; cd \"\$E\" && git switch -c \$b" "export E='$fora'; git -C \${E} switch -c \$b" "S=$temp; E=\$S/fora${nl}cd \$E${nl}git switch -c \$b" \
  'd=$(mktemp -d); cd $d; git init; git switch -c $b' 'd="$(mktemp -d)"; git -C "$d/r" switch -c $b' "S=$some; d=\$(mktemp -d \"\$S/e.XXXX\"); cd \$d && git switch -c \$b" 'cd "$(mktemp -d)" && git switch -c $b' \
  "for p in a b; do git -C $fora switch -c t\$p; done" "cd $fora; git switch -c a; cd $some; git switch -c \$b" "A=1 E=$fora; cd \$E; git switch -c \$b" \
  "readonly E=$fora; cd \$E; git switch -c \$b" "mkdir -p $fora && cd $fora && git switch -c \$b" "cd $fora && git switch -c \$b 2>&1 | tail -1" "cd $fora && git switch -c \$b || exit 1" \
  "E=$fora; for p in 1 2; do (cd \$E; git switch -c \$p); done" "for p in 1 2; do cd $fora; git switch -c \$p; done" "if [ -d x ]; then cd $fora; git switch -c \$b; fi" \
  "cat >a.sh <<'E' && cd $fora${nl}cd $aqui${nl}E${nl}git switch -c \$b" "cd $fora; if true; then ls; fi; git switch -c \$b" "{ cd $fora; git switch -c \$b; } >a" "cd $fora; find . -exec ls {} \\;; git switch -c \$b" "cd $fora && cat x | head; git switch -c \$b" "cd $fora || exit 1; git switch -c \$b" \
  "E=$fora A=1; cd \$E; git switch -c \$b" "cd $fora 2>&1; git switch -c \$b" "cd $fora &>/dev/null; git switch -c \$b" "if true; then cd $fora; find . -exec ls {} \\;; git switch -c \$b; fi" "E=$fora; if true; then ls; fi; cd \$E; git switch -c \$b" "grep x a & cd $fora; git switch -c \$b" "[ -d x ]; mkdir -p $fora && cd $fora; git switch -c \$b" "cd $fora; ls | head; git switch -c \$b" "cd $fora; echo 'f()'; git switch -c \$b" \
  "{ ls; }; E=$fora; cd \$E; git switch -c \$b" "cd $fora; cat <<<x; git switch -c \$b" "case x in x) cd $fora; git switch -c \$b ;; esac" "E=$fora; ls -E; cd \$E; git switch -c \$b" "cd $fora; git switch -c \$b; cd $aqui; git switch main; grep -c x a" \
  "cd $fora; git switch -c \$b; cd $aqui; echo 'veja o git switch -c x'"; do
  criou '' "criada fora: $c" "$c" 'commit api'
done
for c in "cd $aqui && git switch -c \$b" "git -C $aqui/sub switch -c \$b" "cd $temp/arvore && git switch -c \$b" "cd '$temp/arvore apagada' && git switch -c \$b" "cd '$temp/arvore apagada/sub' && git switch -c \$b" "cd $aqui/apagada && git switch -c \$b" "E=$fora; E+=x; cd \$E; git switch -c \$b" 'S=$S/x; cd $S; git switch -c $b' \
  "cd '$real/arvore apagada' && git switch -c \$b" "d=\$(mktemp -d $aqui/e.XXXX); cd \$d && git switch -c \$b" 'E+=/tmp/x; cd $E; git switch -c $b' 'cd $E/tmp/x && git switch -c $b' "cd $fora; cd \$E; git switch -c \$b" \
  "E=$fora ./x; cd \$E; git switch -c \$b" "E=$fora;E=$aqui; cd \$E; git switch -c \$b" \
  "cat > x/a.sh <<'E'${nl}cd $fora${nl}E${nl}git switch -c \$b" "sh <<E${nl}cd $fora${nl}E${nl}git switch -c \$b" 'd=$(mktemp -d e.XXXX); cd $d && git switch -c $b' \
  "E=$fora; read -r E <p; cd \$E; git switch -c \$b" "E=$fora; while read -r E; do cd \$E; git switch -c \$b; done" "E=$fora; declare E=$aqui; cd \$E; git switch -c \$b" "E=$fora; export A=1 E=$aqui; cd \$E; git switch -c \$b" \
  "E=$fora; printf -v E %s $aqui; cd \$E; git switch -c \$b" "E=$fora; unset E; cd \$E; git switch -c \$b" "(E=$fora; ls); cd \$E; git switch -c \$b" "E=$fora A=1 ./x; cd \$E; git switch -c \$b" \
  "f() { cd $fora; ls; }; git switch -c \$b" "function f { cd $fora; }; git switch -c \$b" "cd $fora | cat; git switch -c \$b" "ls | cd $fora; git switch -c \$b" "cd $fora & git switch -c \$b" "cd $fora && ls & git switch -c \$b" \
  "[ ! -d x ] || cd $fora; git switch -c \$b" "[ -d x ] && cd $fora; git switch -c \$b" "test -d x && cd $fora; git switch -c \$b" "grep -q x a && cd $fora; git switch -c \$b" "! ls && cd $fora; git switch -c \$b" \
  "if [ -d x ]; then cd $fora; fi; git switch -c \$b" "if [ -d x ]; then cd $fora; else git switch -c \$b; fi" "if [ -d x ]; then cd $fora; elif ls; then git switch -c \$b; fi" "for p in 1; do cd $fora; done; git switch -c \$b" "while ls; do cd $fora; done; git switch -c \$b" \
  "until ls; do cd $fora; done; git switch -c \$b" "[ -d x ] && { cd $fora; ls; }; git switch -c \$b" "ls x || { cd $fora; ls; }; git switch -c \$b" "{ cd $fora && ls; } | head; git switch -c \$b" "{ cd $fora; ls; } >a & git switch -c \$b" \
  "{ cd $fora${nl}}${nl}git switch -c \$b" "cd $fora 2>&1 | tail -1; git switch -c \$b" "cd $fora 2>/dev/null | cat; git switch -c \$b" "[ -d x ] && E=$fora; cd \$E; git switch -c \$b" "ls || E=$fora; cd \$E; git switch -c \$b" \
  "if ls; then E=$fora; fi; cd \$E; git switch -c \$b" "cat <<\\E${nl}cd $fora${nl}E${nl}git switch -c \$b" "cat <<'FIM DO TEXTO'${nl}cd $fora${nl}FIM DO TEXTO${nl}git switch -c \$b" "cat <<A <<B${nl}A${nl}cd $fora${nl}B${nl}git switch -c \$b" \
  "cd $some; cd ../..$aqui; git switch -c \$b" "E=$aqui;E=$fora; cd \$E; git switch -c \$b" "E=$aqui;E=$fora; cd \$E; cd \$E; git switch -c \$b" "cd $fora; f() { ls; git switch -c \$b; }; cd $aqui; f" "cd $fora; function f { ls; git switch -c \$b; }; cd $aqui; f" "case x in a) cd $fora; esac; git switch -c \$b" \
  "case x in a) cd $aqui ;; *) cd $fora ;; esac; git switch -c \$b" "case x in a) cd $fora ;; *)${nl}git switch -c \$b ;; esac" "cd $fora; export GIT_DIR=$aqui/.git; git switch -c \$b" "cd $fora; git switch -c \$b; gh issue develop 5 --checkout" \
  "cd $fora; git switch -c \$b; cd $aqui; git switch --force-create \$c" "cd $fora; git switch -c \$b; cd $aqui; git switch -qc \$c" "cd $fora; git switch -c \$b; cd $aqui; git switch --create=\$c" \
  'git switch -c $b' 'cd sub && git switch -c $b' 'cd ../fora && git switch -c $b' 'cd $E && git switch -c $b' 'cd - && git switch -c $b' 'E=$(ls -d /tmp/*); cd $E; git switch -c $b' \
  'cd $PWD/x && git switch -c $b' "cd $fora; popd; git switch -c \$b" "(cd $fora; ls); git switch -c \$b" "cd $fora; git switch -c a; cd $aqui; git switch -c \$b" "git -C $fora switch -c \$b; git switch -c \$b" \
  "E=$fora; E=$aqui; cd \$E; git switch -c \$b" "E=$fora; [ -d x ] || E=$some; cd \$E; git switch -c \$b" "E=$fora; for E in a b; do cd \$E; git switch -c \$b; done" "E=$fora git -C \$E switch -c \$b" "echo E=$fora; cd \$E; git switch -c \$b" \
  "cd $fora; GIT_DIR=$aqui/.git git switch -c \$b" "cd $fora; git switch -c \$b; git --git-dir=$aqui/.git switch -c \$c" "cd $fora; git switch -c \$b; git --work-tree $aqui switch -c \$c" "cd $fora && gh issue develop 5 --checkout" \
  "cd ~/pasta-que-nao-existe-$$ && git switch -c \$b" "cd /pasta-que-nao-existe-$$ && git switch -c \$b" "cd $aqui; git worktree add ../w -b \$b" "cat <<E${nl}cd $fora${nl}E${nl}git switch -c \$b" "echo 'cd $fora'; git switch -c \$b"; do
  criou pede "na dúvida ou daqui: $c" "$c" 'commit api'
done
criou pede 'nome daqui, criado depois de um cd para fora' "cd $some; git switch -c feature/daqui/1"
criou pede 'repositório com endereço no GitHub, e o passo pela API' "cd $temp/publicado && git switch -c \$b" api
criou '' 'repositório com endereço no GitHub, e o passo aqui' "cd $temp/publicado && git switch -c \$b" 'commit pr merge'
depois_de 'git-criar-commit' 'branch criada no worktree apagado do repositório do commit' "cd $temp/de-fora-apagada && git switch -c \$b" "cd $fora && git commit -m x"
for p in 'gh pr merge 3 -R a/b' 'gh pr merge 3 --repo=a/b' 'GH_REPO=a/b gh pr merge 3' 'gh pr merge https://github.com/a/b/pull/3'; do
  { skill base:github-mesclar-pr; rodou "cd $some && git switch -c \$b"; } >"$conversa"
  aviso '' "ensaio apagado, e o passo $p" "$p" "$(jq -nc --arg d "$aqui" '{cwd:$d}')"
  { skill base:github-mesclar-pr; rodou "cd $temp/publicado && git switch -c \$b"; } >"$conversa"
  aviso barra "repositório com endereço no GitHub, e o passo $p" "$p" "$(jq -nc --arg d "$aqui" '{cwd:$d}')"
done
criou pede 'clone numa pasta do mktemp' 'd=$(mktemp -d); git clone -q git@github.com:a/b.git $d; cd $d; git switch -c $b' 'pr merge api'
criou '' 'clone numa pasta do mktemp, no commit' 'd=$(mktemp -d); git clone -q git@github.com:a/b.git $d; cd $d; git switch -c $b' commit
for u in ./x ../x \~/x file:///x; do
  git -C "$temp/clone" remote set-url origin "$u"
  criou '' "clone de $u" "cd $temp/clone && git switch -c \$b" api
done
git -C "$temp/clone" remote set-url --push origin https://github.com/a/c
criou pede 'clone que envia para o GitHub' "cd $temp/clone && git switch -c \$b" api
git -C "$aqui" remote add origin https://github.com/a/b/
criou pede 'clone com o endereço daqui' "cd $temp/publicado && git switch -c \$b" 'pr merge api'
criou pede 'clone com o endereço daqui, e o nome escrito' "cd $temp/publicado && git switch -c feature/nova/9" 'pr merge'
for c in 'git clone -q git@github.com:a/b.git' 'gh repo clone A/B'; do
  criou pede "clone daqui numa pasta do mktemp, e o nome escrito: $c" "d=\$(mktemp -d); $c \$d; cd \$d; git switch -c feature/nova/9" 'pr merge'
done
criou '' 'clone local numa pasta do mktemp, e o nome escrito' 'd=$(mktemp -d); git clone -q . $d; cd $d; git switch -c feature/nova/9' 'commit pr merge'
criou '' 'endereço daqui citado sem clonar, e o nome escrito' 'd=$(mktemp -d); echo a/b; cd $d; git switch -c feature/nova/9' 'pr merge'
criou '' 'clone com o endereço daqui, e o nome escrito, no commit' "cd $temp/publicado && git switch -c feature/nova/9" commit
git -C "$aqui" remote set-url origin https://github.com/A/B
criou pede 'clone com o endereço daqui, com outras maiúsculas' "cd $temp/publicado && git switch -c \$b" 'pr merge'
criou '' 'clone com o endereço daqui, no commit' "cd $temp/publicado && git switch -c \$b" commit
git -C "$aqui" remote set-url origin https://github.com/a/b-outro.git
criou '' 'outro repositório do mesmo dono, com o nome que começa igual' "cd $temp/publicado && git switch -c \$b" 'pr merge'
git -C "$aqui" remote set-url origin https://github.com/a/bxc.git; git -C "$temp/publicado" remote set-url origin git@github.com:a/b.c
criou '' 'outro repositório, com ponto no nome' "cd $temp/publicado && git switch -c \$b" 'pr merge'
criou '' 'repositório sem endereço, e o nome escrito' "cd $fora && git switch -c feature/nova/9" 'pr merge'
git -C "$temp/publicado" remote set-url origin git@github.com:a/b.git
git -C "$aqui" remote remove origin
criou '' 'repositório daqui sem endereço, clone numa pasta do mktemp e nome escrito' 'd=$(mktemp -d); git clone -q git@github.com:a/b.git $d; cd $d; git switch -c feature/nova/9' 'pr merge'
depois_de 'git-criar-commit' 'commit no repositório em que a branch nasceu' "cd $fora && git switch -c \$b" "cd $fora && git commit -m x"
depois_de 'git-criar-commit' 'commit numa pasta em variável, com a branch de fora' "cd $fora && git switch -c \$b" 'cd "$R" && git commit -m x'
depois_de '' 'gh api no mesmo comando do commit' 'git switch -c docs/ensaio/1' 'git commit -m x; gh api repos/a/b/pulls/3 --jq .state'
depois_de 'git-criar-commit' 'gh api no mesmo comando do commit, e branch daqui' 'git switch -c feature/daqui/1' 'git commit -m x; gh api repos/a/b/pulls/3 --jq .state'
# O merge pela API que diz o repositório daqui vale como o passo feito aqui
git -C "$aqui" remote add origin git@github.com:a/daqui.git
ver='$(gh repo view --json nameWithOwner --jq .nameWithOwner)'; put='gh api -X PUT'
for c in "r=$ver${nl}$put \"repos/\$r/pulls/3/merge\" -f sha=x" "r=$ver; gh api repos/\$r/pulls/3; $put repos/\${r}/pulls/3/merge" "r=\$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null) && $put repos/\$r/pulls/3/merge" \
  "$put repos/{owner}/{repo}/pulls/3/merge" "$put repos/:owner/:repo/pulls/3/merge" "$put repos/a/daqui/pulls/3/merge" "R=a/daqui; $put \"repos/\$R/pulls/3/merge\"" "$put repos/A/Daqui/pulls/3/merge" "x=1; R=a/daqui; $put repos/\$R/pulls/3/merge" "R='a/daqui'; $put /repos/\$R/pulls/3/merge"; do
  passo '' "merge aqui pela API: $c" "$c"
  { skill base:github-mesclar-pr; rodou "cd $temp/publicado && git switch -c \$b"; } >"$conversa"
  aviso '' "branch de um ensaio publicado, e merge aqui: $c" "$c" "$(jq -nc --arg d "$aqui" '{cwd:$d}')"
  { skill base:github-mesclar-pr; rodou 'git switch -c $b'; } >"$conversa"
  aviso barra "branch daqui, e merge aqui: $c" "$c" "$(jq -nc --arg d "$aqui" '{cwd:$d}')"
done
for c in "$put repos/a/fora/pulls/3/merge" "$put \"repos/\$r/pulls/3/merge\"" "r=a/daqui; r=a/fora; $put repos/\$r/pulls/3/merge" "r=\$(gh repo view a/fora --json nameWithOwner --jq .nameWithOwner); $put repos/\$r/pulls/3/merge" \
  "gh api repos/a/daqui/pulls/3; $put repos/a/fora/pulls/3/merge" "gh api repos/a/daqui/pulls/3; $put \"repos/\$(cat r)/pulls/3/merge\"" "cd ../fora; r=$ver; $put repos/\$r/pulls/3/merge" "GH_REPO=a/fora; r=$ver; $put repos/\$r/pulls/3/merge" \
  "gh api repos/a/daqui/pulls/3; gh api graphql -f query='mutation{mergePullRequest(input:{}){clientMutationId}}'" "gh api repos/a/daqui/pulls/3; gh api graphql -f query='mutation{enablePullRequestAutoMerge(input:{}){clientMutationId}}'" "gh api repos/a/daqui/pulls/3; gh api graphql -f query='mutation{enqueuePullRequest(input:{}){clientMutationId}}'" \
  "$put repos/a/d.qui/pulls/3/merge" "r=a/daqui; echo \$r; for r in a/outro; do $put repos/\$r/pulls/3/merge; done" "r=a/daqui; read r; $put repos/\$r/pulls/3/merge" "xr=a/daqui; r=a/fora; $put repos/\$r/pulls/3/merge" "$put repos/a/daq/pulls/3/merge" "xr=a/daqui; $put repos/\$r/pulls/3/merge" "r=\$x; $put repos/\$r/pulls/3/merge" "$put repos/\$dono/daqui/pulls/3/merge"; do
  passo barra "merge que não se sabe se é aqui: $c" "$c"
done
passo 'github-criar-pr' 'PR pela mutação do GraphQL, com uma leitura daqui' "gh api repos/a/daqui/pulls/3; gh api graphql -f query='mutation{createPullRequest(input:{}){clientMutationId}}'"
git -C "$aqui" remote remove origin
{ skill base:git-criar-commit; rodou 'git switch -c "$a"'; skill base:git-criar-commit; rodou 'git switch -c "$b"'; } >"$conversa"
aviso 'git-criar-commit' 'skill chamada entre duas branches daqui' 'git commit -m x' "$(jq -nc --arg d "$aqui" '{cwd:$d}')"
# A conversa fora de um repositório trabalha em clones, e o apagado pode ter sido o da tarefa
for c in "cd $some && git switch -c \$b" "cd $some && git switch -c feature/x/1"; do
  { skill base:github-mesclar-pr; rodou "$c"; } >"$conversa"
  aviso barra "conversa fora de um repositório: $c" "$merge_api" "$(jq -nc --arg d "$temp/solta" '{cwd:$d}')"
done
passo '' 'gh api de leitura junto do merge' 'gh api repos/a/b/pulls/3; gh pr merge 3'
passo 'github-criar-pr' 'PR criado pela API em outro repositório' 'gh api repos/a/fora/pulls -f title=t'
passo 'barra' 'merge pela mutação do GraphQL' "gh api graphql -f query='mutation{mergePullRequest(input:{}){clientMutationId}}'"
}
# O que veio antes do resumo ou da branch não conta
{ skill base:git-criar-commit; resumo; } >"$conversa"
aviso 'git-criar-commit' 'skill chamada antes do resumo da conversa' 'git commit -m x'
skill base:git-criar-commit >>"$conversa"
aviso '' 'skill chamada de novo depois do resumo' 'git commit -m x'
# A skill que o resumo devolve conta, se foi chamada depois da criação da branch
{ skill base:git-criar-commit; resumo; devolve base:git-criar-commit; } >"$conversa"
aviso '' 'skill devolvida pelo resumo' 'git commit -m x'
aviso 'github-criar-pr' 'a skill devolvida de um passo não vale para outro' 'gh pr create --fill'
resumo >>"$conversa"
aviso 'git-criar-commit' 'segundo resumo sem a skill de volta' 'git commit -m x'
devolve base:git-criar-commit >>"$conversa"
aviso '' 'segundo resumo com a skill de volta' 'git commit -m x'
rodou 'git switch -c feature/x/1' >>"$conversa"
aviso 'git-criar-commit' 'branch criada depois da skill devolvida' 'git commit -m x'
{ skill base:git-criar-commit; skill base:github-criar-pr; resumo; devolve base:git-criar-branch base:github-criar-pr base:git-criar-commit; } >"$conversa"
aviso '' 'duas skills devolvidas entre outras' 'git commit -m x && gh pr create --fill'
resumo >"$conversa"
aviso 'git-criar-commit' 'só o resumo, sem a skill' 'git commit -m x'
devolve base:git-criar-commit >>"$conversa"
aviso 'git-criar-commit' 'skill devolvida que não foi chamada nesta conversa' 'git commit -m x'
{ skill base:git-criar-commit; rodou 'git switch -c feature/x/1'; resumo; devolve base:git-criar-commit; } >"$conversa"
aviso 'git-criar-commit' 'skill devolvida, mas chamada antes da branch' 'git commit -m x'
{ rodou 'git switch -c feature/x/1'; skill base:git-criar-commit; resumo; devolve base:git-criar-commit; } >"$conversa"
aviso '' 'skill devolvida e chamada depois da branch' 'git commit -m x'
{ skill base:git-criar-commit; resumo; devolve base:git-criar-branch; } >"$conversa"
aviso 'git-criar-commit' 'o resumo devolve só outra skill' 'git commit -m x'
{ skill base:git-criar-commit; resumo; devolve outro:git-criar-commit base:git-criar-commit-antigo; } >"$conversa"
aviso 'git-criar-commit' 'o resumo devolve skill de nome parecido' 'git commit -m x'
{ skill outro:git-criar-commit; resumo; devolve base:git-criar-commit; } >"$conversa"
aviso 'git-criar-commit' 'skill devolvida, mas chamada a de outro plugin' 'git commit -m x'
{ barra git-criar-commit; resumo; devolve base:git-criar-commit; } >"$conversa"
aviso '' 'chamada sem o prefixo do plugin e devolvida com ele' 'git commit -m x'
{ skill base:git-criar-commit; resumo; jq -nc '{type:"user",message:{content:"{\"type\":\"invoked_skills\",\"skills\":[{\"name\":\"base:git-criar-commit\"}]}"}}'; } >"$conversa"
aviso 'git-criar-commit' 'texto que cita o anexo não devolve a skill' 'git commit -m x'
{ skill base:git-criar-commit; resumo; jq -nc '{type:"attachment",attachment:{type:"skill_listing",skills:[{name:"base:git-criar-commit"}],nota:"invoked_skills"}}'; } >"$conversa"
aviso 'git-criar-commit' 'anexo de outro tipo não devolve a skill' 'git commit -m x'
{ skill base:git-criar-commit; resumo; devolve base:git-criar-commit | jq -c '.type = "user"'; } >"$conversa"
aviso 'git-criar-commit' 'anexo em registro de outro tipo não devolve a skill' 'git commit -m x'
skill x | jq -c '.message.content[0].input.skill = 7' >"$conversa"
aviso 'git-criar-commit' 'chamada de forma estranha não cala o aviso' 'git commit -m x'
for a in '{"type":"invoked_skills"}' '{"type":"invoked_skills","skills":null}' '{"type":"invoked_skills","skills":["x",{"name":7}]}' '"invoked_skills"'; do
  { skill base:git-criar-commit; resumo; printf '{"type":"attachment","attachment":%s}\n' "$a"; } >"$conversa"
  aviso 'git-criar-commit' "anexo de forma estranha não cala o aviso: $a" 'git commit -m x'
done
for c in 'git switch -c feature/x/1' 'git switch -qc feature/x/1' 'git checkout -b feature/x/1' 'git fetch; gh issue develop 1 --name feature/x/1 --checkout' 'git -C pasta switch --create x' \
  'git -C "a b" switch -c x' 'git switch -q -c x' 'git switch --quiet --create x' 'git checkout --quiet -b x' 'git switch -C x' 'git switch --force-create x' 'git checkout -B x' \
  'git worktree add -b x ../x' 'gh issue develop --checkout 3 --name x' 'gh issue develop 3 -c' "gh issue develop 3 \\${nl}  --checkout" 'if true; then git switch -c x; fi' 'for i in 1; do git switch -c x; done' 'if false; then :; else git switch -c x; fi' \
  'gh issue develop 3 --name x --checkout; git status' 'gh issue develop 3 --checkout&& ls' 'gh issue develop 3 --checkout|cat' '(gh issue develop 3 --checkout)' 'gh issue develop 3 -c; ls' 'gh issue develop 3 --checkout>/dev/null' 'gh issue develop 3 --checkout</dev/null' \
  'env A=1 git switch -c x' 'sudo git switch -c x' 'A=1 git switch -c x' "git -C 'a b' switch -c x" 'git worktree add -B x ../x' \
  "cat > a <<'E'${nl}texto${nl}E${nl}git switch -c x"; do
  { skill base:git-criar-commit; rodou "$c"; } >"$conversa"
  aviso 'git-criar-commit' "skill chamada antes da branch: $c" 'git commit -m x'
done
for c in 'git switch main' 'git checkout x' 'gh issue develop --list 1' 'gh issue develop 3 --list' 'gh issue develop 3 --name x' 'gh issue develop 3 --name x; ls --checkout' 'gh issue develop 3 --checkouts' 'grep "git switch -c" a.md' 'echo git switch -c x' \
  "cat > a.md <<-'EOF'${nl}	git switch -c exemplo${nl}	EOF" 'git switch main; grep -c x a' 'git worktree add ../x' "cat > a.md <<'EOF'${nl}git switch -c exemplo${nl}EOF"; do
  { skill base:git-criar-commit; rodou "$c"; } >"$conversa"
  aviso '' "não cria branch: $c" 'git commit -m x'
done
{ skill base:git-criar-commit; rodou 'git switch -c x && git commit -m x' agora; } >"$conversa"
aviso '' 'o próprio comando, já gravado na conversa, não zera a conta' 'git switch -c x && git commit -m x'
printf '{"type":"assistant","message":{"content":[{"name":"Skill"' >"$conversa"
aviso 'git-criar-commit' 'última linha gravada pela metade não cala o aviso' 'git commit -m x'
skill base:git-criar-commit-antigo >"$conversa"
aviso 'git-criar-commit' 'skill de nome parecido não vale' 'git commit -m x'
jq -nc '{type:"user",message:{content:"veja <command-name>/base:git-criar-commit</command-name>"}}' >"$conversa"
aviso 'git-criar-commit' 'texto que cita a barra não é chamada' 'git commit -m x'
jq -nc '{type:"user",message:{content:"use a skill base:git-criar-commit"}}' >"$conversa"
aviso 'git-criar-commit' 'texto que só cita a skill não é chamada' 'git commit -m x'
# O merge espera o próprio comando aparecer na conversa, que é gravada com atraso
merge_na() { # esperado, descrição, arquivo da conversa, campos a mais da entrada
  mais=${4:-}; [ -n "$mais" ] || mais='{}'
  saida=$(jq -n --arg t "$3" --argjson m "$mais" '{hook_event_name:"PreToolUse",tool_name:"Bash",tool_use_id:"agora",transcript_path:$t,tool_input:{command:"gh pr merge 3"}} + $m' |
    sh "$hooks/avisar-skill-nao-chamada.sh" 2>&1)
  codigo=$?
  case "$codigo $saida" in "0 ") obtido="" ;; "2 Bloqueado pelo plugin base: "*github-mesclar-pr*) obtido=barra ;; *) obtido="saída $codigo: $saida" ;; esac
  if [ "$obtido" = "$1" ]; then printf 'ok    merge  %s\n' "$2"
  else printf 'FALHA merge  %s: esperado "%s", obtido "%s"\n' "$2" "$1" "$obtido"; falhas=$((falhas + 1)); fi
}
# Formas copiadas de registros reais do Claude Code 2.1.358: a linha que vem antes da mensagem e a cópia que vem depois
comecou() { jq -nc '{type:"call-started",toolUseId:"agora",name:"Bash",input:{command:"gh pr merge 3"}}'; }
copiou() { jq -nc '{type:"api-request-blob",message:{role:"assistant",content:[{type:"tool_use",id:"agora",name:"Bash",input:{command:"gh pr merge 3"}}]}}'; }
# O sleep simulado soma os segundos pedidos e grava as linhas quando a soma chega ao atraso do caso
mkdir "$temp/com-sleep"; export SOMA="$temp/soma" ATRASO GRAVADA="$temp/gravada.jsonl" CONVERSA="$conversa"
# shellcheck disable=SC2016 # o texto é o do programa gravado
printf '%s\n' '#!/bin/sh' 'soma=$(($(cat "$SOMA") + $1)); echo "$soma" >"$SOMA"' '[ "$soma" -ne "$ATRASO" ] || [ "$1" -eq 0 ] || cat "$GRAVADA" >>"$CONVERSA"' >"$temp/com-sleep/sleep"
chmod +x "$temp/com-sleep/sleep"
atrasada() { # esperado, descrição, atraso em segundos
  ATRASO=$3; echo 0 >"$SOMA"; { rodou 'git status'; comecou; } >"$conversa"
  PATH="$temp/com-sleep:$PATH"; merge_na "$1" "$2" "$conversa"; PATH=${PATH#*:}
}
{ skill base:github-mesclar-pr; rodou 'gh pr merge 3' agora; } >"$GRAVADA"
atrasada '' 'skill gravada 2 segundos depois de o hook começar' 2
atrasada '' 'skill gravada 3 segundos depois de o hook começar' 3
{ skill base:github-mesclar-pr msg_bash; rodou 'gh pr merge 3' agora; } >"$GRAVADA"
atrasada 'barra' 'skill e merge na mesma mensagem, gravados no fim da espera' 3
rodou 'git status' >"$conversa"
merge_na 'barra' 'comando que nunca aparece na conversa, sem a skill' "$conversa"
merge_na 'barra' 'entrada sem o código do comando' "$conversa" '{"tool_use_id":null}'
skill base:github-mesclar-pr >"$conversa"
merge_na '' 'comando que nunca aparece na conversa, com a skill' "$conversa"
# A skill chamada na mesma mensagem do merge ainda não tinha sido lida
{ skill base:github-mesclar-pr msg_bash; rodou 'gh pr merge 3' agora; } >"$conversa"
merge_na 'barra' 'skill e merge na mesma mensagem' "$conversa"
copiou >>"$conversa"
merge_na 'barra' 'skill e merge na mesma mensagem, com a cópia dela na conversa' "$conversa"
{ skill base:github-mesclar-pr msg_bash; rodou 'gh pr merge 3' agora; } | jq -c 'del(.message.id)' >"$conversa"
merge_na '' 'conversa sem o código da mensagem' "$conversa"
{ skill base:github-mesclar-pr; skill base:github-mesclar-pr msg_bash; rodou 'gh pr merge 3' agora; } >"$conversa"
merge_na '' 'skill já chamada antes e de novo na mensagem do merge' "$conversa"
{ skill base:git-criar-commit msg_bash; rodou 'git commit -m x' agora; } >"$conversa"
aviso '' 'no commit, a skill na mesma mensagem conta' 'git commit -m x'
# Dentro de um agente, o merge vale pela conversa principal e pela do agente
mkdir -p "$temp/conversa/subagents"; dele="$temp/conversa/subagents/agent-a1.jsonl"; agente='{"agent_id":"a1"}'
rodou 'git status' >"$conversa"; rodou 'gh pr merge 3' agora >"$dele"
merge_na 'barra' 'num agente, sem a skill' "$conversa" "$agente"
merge_na '' 'num agente sem a conversa dele' "$conversa" '{"agent_id":"a2"}'
{ skill base:github-mesclar-pr; rodou 'gh pr merge 3' agora; } >"$dele"
merge_na '' 'num agente que chamou a skill' "$conversa" "$agente"
skill base:github-mesclar-pr >"$conversa"; rodou 'gh pr merge 3' agora >"$dele"
merge_na '' 'num agente, com a skill chamada na conversa principal' "$conversa" "$agente"
{ rodou 'git switch -c feature/x/1'; rodou 'gh pr merge 3' agora; } >"$dele"
merge_na 'barra' 'num agente que criou a branch depois da skill' "$conversa" "$agente"
skill base:github-mesclar-pr >"$conversa"; rodou 'git commit -m x && gh pr merge 3' agora >"$dele"
merge_na '' 'num agente, o merge com a skill não avisa do commit' "$conversa" '{"agent_id":"a1","tool_input":{"command":"git commit -m x && gh pr merge 3"}}'
# Sem o que precisa para conferir, cala
: >"$conversa"
merge_na '' 'merge sem o arquivo da conversa' /nao/existe.jsonl
merge_na '' 'merge sem o caminho da conversa' "$conversa" '{"transcript_path":null}'
mkdir "$temp/sem-jq"
for f in cat dirname grep sed awk tr git sleep sh; do ln -s "$(command -v $f)" "$temp/sem-jq/$f"; done
if printf '%s' '{"tool_input":{"command":"gh pr merge 3"}}' | PATH="$temp/sem-jq" sh "$hooks/avisar-skill-nao-chamada.sh" >/dev/null 2>&1; then printf 'ok    merge  sem o jq\n'
else printf 'FALHA merge  sem o jq\n'; falhas=$((falhas + 1)); fi
aviso '' 'dentro de um agente' 'git commit -m x' '{"agent_id":"a1"}'
aviso '' 'sem o arquivo da conversa' 'git commit -m x' '{"transcript_path":"/nao/existe.jsonl"}'
if [ "$(id -u)" -ne 0 ]; then
  chmod 000 "$conversa"; aviso '' 'conversa que não dá para ler' 'git commit -m x'; chmod 600 "$conversa"
fi
aviso '' 'sem o caminho da conversa' 'git commit -m x' '{"transcript_path":null}'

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
