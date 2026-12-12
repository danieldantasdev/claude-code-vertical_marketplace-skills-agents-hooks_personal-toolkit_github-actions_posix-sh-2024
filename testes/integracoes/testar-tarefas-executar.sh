#!/bin/sh
# Testes do loop autônomo (tarefas-executar) com git de verdade, um remoto local e docker e gh
# simulados no PATH. Nada sai da máquina.
# Uso: sh testes/integracoes/testar-tarefas-executar.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/tarefas-executar"
base_teste=$(mktemp -d)
trap 'rm -rf "$base_teste"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

falsos="$base_teste/falsos"
mkdir "$falsos"

# gh simulado. FALSO_BACKLOG escolhe o backlog: normal (#7 pronta, #8 com decisão pendente, #9
# bloqueada) ou vazio (só #8 e #9). Cada chamada fica registrada em $FALSO_DIR.
cat >"$falsos/gh" <<'GH'
#!/bin/sh
echo "$*" >>"$FALSO_DIR/gh.log"
case "$1 $2" in
  "issue list")
    if [ "${FALSO_BACKLOG:-normal}" = vazio ]; then
      echo '[{"number":8,"title":"feature: outra","body":"","labels":[{"name":"execução: autônoma"},{"name":"situação: precisa de decisão"}]},{"number":9,"title":"feature: bloqueada","body":"","labels":[{"name":"execução: autônoma"}]}]'
    else
      echo '[{"number":7,"title":"feature: adiciona o exemplo","body":"corpo","labels":[{"name":"execução: autônoma"},{"name":"área: skills"}]},{"number":8,"title":"feature: outra","body":"","labels":[{"name":"execução: autônoma"},{"name":"situação: precisa de decisão"}]},{"number":9,"title":"feature: bloqueada","body":"","labels":[{"name":"execução: autônoma"}]}]'
    fi ;;
  "api repos/{owner}/{repo}/issues/9/dependencies/blocked_by") echo 1 ;;
  "api "*) echo 0 ;;
  "issue view")
    case "$*" in *milestone*) echo "v0.1.0 · Teste" ;; *) echo "execução: autônoma,área: skills" ;; esac ;;
  "issue comment")
    while [ $# -gt 0 ]; do [ "$1" = --body-file ] && cp "$2" "$FALSO_DIR/comentario.md"; shift; done ;;
  "issue edit") ;;
  "pr create")
    while [ $# -gt 0 ]; do [ "$1" = --body-file ] && cp "$2" "$FALSO_DIR/pr.md"; shift; done
    echo "https://github.com/d/r/pull/99" ;;
  *) exit 1 ;;
esac
GH

# docker simulado. FALSO_MODO diz o que a "volta" faz: commit, pergunta, coautor ou nada.
cat >"$falsos/docker" <<'DOCKER'
#!/bin/sh
echo "$*" >>"$FALSO_DIR/docker.log"
case "$1" in
  image) exit 0 ;;
  run)
    cat >/dev/null
    while [ $# -gt 0 ]; do
      case "$1" in -v) case "$2" in *:/trabalho) pasta=${2%:/trabalho} ;; esac; shift ;; esac
      shift
    done
    cd "$pasta" || exit 1
    case "${FALSO_MODO:-commit}" in
      commit) echo exemplo >exemplo.txt; git add exemplo.txt; git commit -q -m "feature(exemplo): adiciona o exemplo" ;;
      coautor) echo exemplo >exemplo.txt; git add exemplo.txt; git commit -q -m "feature(exemplo): adiciona o exemplo" -m "Co-Authored-By: Alguém <a@b.c>" ;;
      pergunta) echo "<pergunta>Qual formato usar?"; echo "Recomendo JSON.</pergunta>" ;;
    esac
    echo "pronto <tarefa>7</tarefa>" ;;
esac
DOCKER
chmod +x "$falsos/gh" "$falsos/docker"
PATH="$falsos:$PATH"
CLAUDE_CODE_OAUTH_TOKEN=token-falso
GIT_AUTHOR_NAME=Teste GIT_AUTHOR_EMAIL=teste@exemplo.invalid
GIT_COMMITTER_NAME=Teste GIT_COMMITTER_EMAIL=teste@exemplo.invalid
export PATH CLAUDE_CODE_OAUTH_TOKEN GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL

# Cria um repositório com remoto local e devolve a pasta; FALSO_DIR aponta para o registro do caso
preparar() {
  caso="$base_teste/$1"
  mkdir -p "$caso/registro"
  git init -q --bare -b main "$caso/origem.git"
  git init -q -b main "$caso/repo"
  git -C "$caso/repo" config user.name Teste
  git -C "$caso/repo" config user.email teste@exemplo.invalid
  echo inicio >"$caso/repo/README.md"
  git -C "$caso/repo" add README.md
  git -C "$caso/repo" commit -q -m "chore(repositorio): cria estrutura inicial do projeto"
  git -C "$caso/repo" remote add origin "$caso/origem.git"
  git -C "$caso/repo" push -q origin main
  FALSO_DIR="$caso/registro"
  export FALSO_DIR
}
# As variáveis FALSO_* são passadas como prefixo de rodar; em sh, esse prefixo numa função continua
# valendo depois dela, então cada caso que usa FALSO_BACKLOG o apaga em seguida
rodar() { (cd "$caso/repo" && sh "$cmd" "$@") >"$caso/saida.txt" 2>&1; }
tem_ramo_remoto() { git -C "$caso/origem.git" show-ref -q --verify "refs/heads/$1" && echo sim || echo não; }

# 1. Validações
preparar validacoes
(cd "$caso/repo" && CLAUDE_CODE_OAUTH_TOKEN='' sh "$cmd" >/dev/null 2>&1)
confere "$?" 1 "recusa sem CLAUDE_CODE_OAUTH_TOKEN"
rodar --voltas abc
confere "$?" 1 "recusa --voltas que não é número"
rodar --voltas
confere "$(cat "$caso/saida.txt")" "erro: a opção --voltas precisa de um valor" "opção sem valor com mensagem em português"

# 2. Volta completa: branch enviada, PR em rascunho, main intocada
preparar completa
main_antes=$(git -C "$caso/origem.git" rev-parse main)
FALSO_MODO=commit rodar --voltas 1
confere "$?" 0 "volta completa roda"
confere "$(tem_ramo_remoto feature/loop-autonomo/7)" sim "envia a branch feature/loop-autonomo/7"
confere "$(git -C "$caso/origem.git" rev-parse main)" "$main_antes" "não mexe na main do remoto"
confere "$(grep -c -- '--draft --base main --head feature/loop-autonomo/7' "$caso/registro/gh.log")" 1 "abre PR em rascunho da branch para a main"
confere "$(grep -c 'Closes #7' "$caso/registro/pr.md")" 1 "PR fecha a tarefa #7"
confere "$(grep -c -- '--milestone v0.1.0 · Teste' "$caso/registro/gh.log")" 1 "PR leva a milestone da tarefa"
confere "$(grep -c 'tarefas-executar/progresso' "$caso/saida.txt")" 1 "informa o arquivo de progresso"
confere "$(grep -c '#7 na branch feature/loop-autonomo/7' "$caso/repo/.git/tarefas-executar/progresso.md")" 1 "anota o progresso"
confere "$(grep -c -- '-e CLAUDE_CODE_OAUTH_TOKEN ' "$caso/registro/docker.log")" 1 "passa o token ao container só pelo nome"
confere "$(grep -c 'GH_TOKEN\|GITHUB_TOKEN\|\.ssh\|\.config/gh' "$caso/registro/docker.log")" 0 "não passa credencial do GitHub ao container"
confere "$(test -d "$caso/repo/.git/tarefas-executar/trava" && echo sim || echo não)" não "solta a trava no fim"

# 3. Modo com humano: branch só local, sem push nem PR
preparar com-humano
FALSO_MODO=commit rodar --uma-vez
confere "$?" 0 "modo com humano roda"
confere "$(git -C "$caso/repo" show-ref -q --verify refs/heads/feature/loop-autonomo/7 && echo sim || echo não)" sim "modo com humano deixa a branch local"
confere "$(tem_ramo_remoto feature/loop-autonomo/7)" não "modo com humano não envia a branch"
confere "$(grep -c 'pr create' "$caso/registro/gh.log")" 0 "modo com humano não abre PR"

# 4. Decisão pendente: comenta na tarefa e marca, sem branch
preparar pergunta
FALSO_MODO=pergunta rodar --voltas 1
confere "$(grep -c 'Recomendo JSON' "$caso/registro/comentario.md")" 1 "comenta a pergunta na tarefa"
confere "$(grep -c 'issue edit 7 --add-label situação: precisa de decisão' "$caso/registro/gh.log")" 1 "marca a tarefa como precisa de decisão"
confere "$(tem_ramo_remoto feature/loop-autonomo/7)" não "pergunta não gera branch"

# 5. Commit com atribuição é descartado
preparar coautor
FALSO_MODO=coautor rodar --voltas 1
confere "$(tem_ramo_remoto feature/loop-autonomo/7)" não "descarta commit com Co-Authored-By"
confere "$(grep -c 'atribuição' "$caso/saida.txt")" 1 "avisa o descarte"

# 6. Volta sem commit não gera branch
preparar sem-commit
FALSO_MODO=nada rodar --voltas 1
confere "$(tem_ramo_remoto feature/loop-autonomo/7)" não "volta sem commit não gera branch"

# 7. Backlog vazio (só tarefas bloqueadas ou com decisão pendente): para sem chamar o container
preparar vazio
FALSO_BACKLOG=vazio rodar --voltas 3
confere "$?" 0 "backlog vazio termina sem erro"
confere "$(grep -c 'Nada a fazer' "$caso/saida.txt")" 1 "avisa que não há tarefa"
confere "$(grep -c '^run' "$caso/registro/docker.log" 2>/dev/null)" 0 "não roda o container sem tarefa"
unset FALSO_BACKLOG

# 8. Limite de voltas: com uma tarefa só, a segunda volta acha o backlog vazio (a branch já existe)
preparar limite
FALSO_MODO=commit rodar --voltas 3
confere "$(grep -c '^run' "$caso/registro/docker.log")" 1 "não repete a tarefa já enviada"
confere "$(grep -c 'Nada a fazer' "$caso/saida.txt")" 1 "para quando o backlog esvazia"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
