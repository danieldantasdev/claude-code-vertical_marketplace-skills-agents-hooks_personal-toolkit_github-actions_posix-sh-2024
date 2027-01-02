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

# gh simulado. FALSO_FILA escolhe as tarefas: normal (#7 pronta, #8 com decisão pendente, #9
# bloqueada, com o bloqueio aberto só na segunda página), vazia (só #8 e #9), bugfix (#7 com título bugfix(escopo)) ou duas (#7 de Prioridade
# Alta e #6 da que FALSO_SEIS disser). FALSO_DETALHE=N faz a consulta da #7 falhar a partir da N-ésima. FALSO_SUGESTAO=nenhuma tira o modelo sugerido da #7. FALSO_API=falha faz a
# consulta de bloqueios falhar. Cada chamada fica registrada em $FALSO_DIR.
cat >"$falsos/gh" <<'GH'
#!/bin/sh
echo "$*" >>"$FALSO_DIR/gh.log"
paginou=0
if [ "$1 $2" = "api --paginate" ]; then paginou=1; shift 2; set -- api "$@"; fi
for ultimo in "$@"; do :; done
# Aplica o --jq às páginas de bloqueios: a primeira só tem um já fechado, e a segunda, com --paginate, é a de $1
bloqueios() { { echo '[{"number":4,"state":"closed"}]'; [ "$paginou" -eq 0 ] || printf '%s\n' "$1"; } | jq -r "$ultimo"; }
oito='{"number":8,"title":"feature: outra","body":"","labels":[{"name":"execução: autônoma"},{"name":"situação: precisa de decisão"}]}'
nove='{"number":9,"title":"feature: bloqueada","body":"","labels":[{"name":"execução: autônoma"}]}'
case "$1 $2" in
  "issue list")
    case "${FALSO_FILA:-normal}" in
      vazia) echo "[$oito,$nove]" ;;
      duas) echo '[{"number":7,"title":"feature: adiciona o exemplo","body":"corpo","labels":[]},{"number":6,"title":"feature: menor","body":"","labels":[]}]' ;;
      bugfix) echo "[{\"number\":7,\"title\":\"bugfix(loop): corrige o exemplo\",\"body\":\"corpo\",\"labels\":[{\"name\":\"execução: autônoma\"}]},$oito,$nove]" ;;
      *) echo "[{\"number\":7,\"title\":\"feature: adiciona o exemplo\",\"body\":\"corpo\",\"labels\":[{\"name\":\"execução: autônoma\"},{\"name\":\"área: skills\"}]},$oito,$nove]" ;;
    esac ;;
  "api repos/{owner}/{repo}/issues/6/dependencies/blocked_by"*) bloqueios "" ;;
  "api repos/{owner}/{repo}/issues/6")
    if [ -z "${FALSO_SEIS:-}" ]; then echo '{"body":""}'; else
      echo "{\"issue_field_values\":[{\"issue_field_name\":\"Prioridade\",\"single_select_option\":{\"name\":\"$FALSO_SEIS\"}}]}"
    fi ;;
  "api repos/{owner}/{repo}/issues/7")
    [ "$(grep -c 'issues/7$' "$FALSO_DIR/gh.log")" -lt "${FALSO_DETALHE:-99}" ] || exit 1
    if [ "${FALSO_SUGESTAO:-}" = nenhuma ]; then echo '{"body":"corpo"}'; else
      echo '{"body":"corpo","issue_field_values":[{"issue_field_name":"Prioridade","single_select_option":{"name":"Alta"}},{"issue_field_name":"Modelo sugerido","single_select_option":{"name":"Opus"}},{"issue_field_name":"Esforço de raciocínio","single_select_option":{"name":"Médio"}}]}'
    fi ;;
  "api repos/{owner}/{repo}/issues/9") echo '{"body":""}' ;;
  "api repos/{owner}/{repo}/issues/9/dependencies/blocked_by"*) bloqueios '[{"number":5,"state":"open"}]' ;;
  "api repos/{owner}/{repo}/issues/7/dependencies/blocked_by"*) [ "${FALSO_API:-}" = falha ] && exit 1; bloqueios "" ;;
  "api repos/{owner}/{repo}/issues/7/parent") echo "#3 Spec do exemplo" ;;
  "api "*) exit 1 ;;
  "issue view")
    case "$*" in *milestone*) echo "v0.1.0 · Teste" ;; *) echo "execução: autônoma,área: skills" ;; esac ;;
  "issue comment")
    while [ $# -gt 0 ]; do [ "$1" = --body-file ] && cp "$2" "$FALSO_DIR/comentario.md"; shift; done ;;
  "issue edit") ;;
  "pr create")
    while [ $# -gt 0 ]; do [ "$1" = --body-file ] && cp "$2" "$FALSO_DIR/pr.md"; shift; done
    echo "hint: se precisar esperar o PR, use gh event listen" ;;
  "pr view") echo "https://github.com/d/r/pull/99" ;;
  *) exit 1 ;;
esac
GH

# docker simulado: faz o papel do container (loop/volta.sh). FALSO_MODO diz o que o agente faz:
# commit, outra (commit noutra branch), coautor, token, pergunta, falha (commit e erro 3), mudo
# (erro 3 sem dizer a tarefa), calado (commit, sem erro e sem dizer a tarefa),
# pergunta-calada (pergunta sem dizer a tarefa) ou nada.
cat >"$falsos/docker" <<'DOCKER'
#!/bin/sh
echo "$*" >>"$FALSO_DIR/docker.log"
case "$1" in
  image) exit 0 ;;
  run)
    while [ $# -gt 0 ]; do
      case "$1" in
        -v)
          case "$2" in *:/trabalho) pasta=${2%:/trabalho} ;; *:/contexto) contexto=${2%:/contexto} ;; esac
          shift ;;
      esac
      shift
    done
    # FALSO_SEGUNDA: com a primeira execução no container, outra começa no mesmo repositório
    if [ -n "${FALSO_SEGUNDA:-}" ]; then
      segunda=$FALSO_SEGUNDA
      unset FALSO_SEGUNDA
      s=0; (cd "$segunda" && sh "$FALSO_CMD") >"$FALSO_DIR/segunda.txt" 2>&1 || s=$?
      echo "$s" >"$FALSO_DIR/segunda.codigo"
      if [ -e "$FALSO_TRAVA" ]; then echo sim; else echo não; fi >"$FALSO_DIR/segunda.trava"
    fi
    cd "$pasta" || exit 1
    cp "$contexto/fila.json" "$FALSO_DIR/fila.json"
    jq -r ".[].number" "$contexto/fila.json" >>"$FALSO_DIR/ordem"
    situacao=0
    case "${FALSO_MODO:-commit}" in
      commit | falha | mudo | calado) echo exemplo >exemplo.txt; git add exemplo.txt; git commit -q -m "feature(exemplo): adiciona o exemplo" ;;
      outra) git checkout -q -b outra; echo exemplo >exemplo.txt; git add exemplo.txt; git commit -q -m "feature(exemplo): adiciona o exemplo" ;;
      coautor) echo exemplo >exemplo.txt; git add exemplo.txt; git commit -q -m "feature(exemplo): adiciona o exemplo" -m "Co-Authored-By: Alguém <a@b.c>" ;;
      token) echo "$CLAUDE_CODE_OAUTH_TOKEN" >exemplo.txt; git add exemplo.txt; git commit -q -m "feature(exemplo): adiciona o exemplo" ;;
      pergunta | pergunta-calada) echo "<pergunta>Qual formato usar?"; echo "Recomendo JSON.</pergunta>" ;;
    esac
    case "${FALSO_MODO:-commit}" in falha | mudo) situacao=3 ;; esac
    git bundle create "$contexto/volta.bundle" refs/heads/loop/volta >/dev/null 2>&1
    case "${FALSO_MODO:-commit}" in mudo | calado | pergunta-calada) ;; *) echo "pronto <tarefa>7</tarefa>" ;; esac
    exit "$situacao" ;;
esac
DOCKER
chmod +x "$falsos/gh" "$falsos/docker"
PATH="$falsos:$PATH"
CLAUDE_CODE_OAUTH_TOKEN=token-falso-123
GIT_AUTHOR_NAME=Teste GIT_AUTHOR_EMAIL=teste@exemplo.invalid
GIT_COMMITTER_NAME=Teste GIT_COMMITTER_EMAIL=teste@exemplo.invalid
export PATH CLAUDE_CODE_OAUTH_TOKEN GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL

# Cria um repositório com remoto local; FALSO_DIR aponta para o registro do caso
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
# As variáveis FALSO_* vão no ambiente de rodar, num subshell, para não vazar para os casos seguintes
rodar() { (cd "$caso/repo" && sh "$cmd" "$@") >"$caso/saida.txt" 2>&1; }
tem_ramo_remoto() { git -C "$caso/origem.git" show-ref -q --verify "refs/heads/$1" && echo sim || echo não; }
voltas_rodadas() { grep -c '^run' "$caso/registro/docker.log" 2>/dev/null; }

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
(FALSO_MODO=commit && export FALSO_MODO && rodar --voltas 1)
confere "$?" 0 "volta completa roda"
confere "$(tem_ramo_remoto feature/loop-autonomo/7)" sim "envia a branch feature/loop-autonomo/7"
confere "$(git -C "$caso/origem.git" log --format=%s -1 feature/loop-autonomo/7)" "feature(exemplo): adiciona o exemplo" "a branch enviada tem o commit da volta"
confere "$(git -C "$caso/origem.git" rev-parse main)" "$main_antes" "não mexe na main do remoto"
confere "$(grep -c -- '--draft --base main --head feature/loop-autonomo/7' "$caso/registro/gh.log")" 1 "abre PR em rascunho da branch para a main"
confere "$(grep -c 'Closes #7' "$caso/registro/pr.md")" 1 "PR fecha a tarefa #7"
# shellcheck disable=SC2016 # crases do Markdown
confere "$(sed -n '/^## Revisão/,/^## Porta sem volta/p' "$caso/registro/pr.md" | grep -c 'ainda não feita: rodar o agente `revisor-de-codigo` antes do merge')" 1 "PR do loop diz que a revisão de código falta"
linha_modelo=$(grep -F -- '- (mudanças tentadas' "$raiz/.github/pull_request_template.md" || echo "o modelo de PR não tem a linha das mudanças tentadas")
confere "$(awk '/^## / { d = ($0 == "## Como testar") } d' "$caso/registro/pr.md" | grep -cxF -- '- rodar as verificações do repositório; antes do merge, escrever o plano de QA ou dizer por que não se aplica (skill github-planejar-qa)')" 1 "PR do loop pede o plano de QA ou o motivo de não se aplicar"
confere "$(awk '/^## / { d = ($0 == "## Como testar") } d' "$caso/registro/pr.md" | grep -cxF -- "$linha_modelo")" 1 "PR do loop cita as mudanças tentadas em Como testar, como o modelo de PR"
confere "$(grep -c -- '--milestone v0.1.0 · Teste' "$caso/registro/gh.log")" 1 "PR leva a milestone da tarefa"
confere "$(jq -r '.[0].spec' "$caso/registro/fila.json")" "#3 Spec do exemplo" "a fila leva o corpo da issue-mãe"
confere "$(grep -c "^run .* 60 opus medium\$" "$caso/registro/docker.log")" 1 "o container recebe o modelo e o esforço sugeridos na tarefa"
confere "$(jq length "$caso/registro/fila.json")" 1 "a fila deixa de fora tarefa bloqueada e com decisão pendente"
confere "$(grep -c '#7 na branch feature/loop-autonomo/7' "$caso/repo/.git/tarefas-executar/progresso.md")" 1 "anota o progresso"
confere "$(grep -c -- '-e CLAUDE_CODE_OAUTH_TOKEN ' "$caso/registro/docker.log")" 1 "passa o token ao container só pelo nome"
confere "$(grep -o -- ' -v ' "$caso/registro/docker.log" | wc -l | tr -d ' ')" 2 "monta só a cópia do repositório e o contexto"
confere "$(grep -c 'GH_TOKEN\|GITHUB_TOKEN\|\.ssh\|\.config/gh' "$caso/registro/docker.log")" 0 "não passa credencial do GitHub ao container"
confere "$(test -e "$caso/repo/.git/tarefas-executar/trava" && echo sim || echo não)" não "solta a trava no fim"
confere "$(git -C "$caso/repo" for-each-ref refs/tarefas-executar | wc -l | tr -d ' ')" 0 "apaga as referências temporárias"

# 3. Modo com humano: branch só local; a execução seguinte não repete a tarefa
preparar com-humano
(FALSO_MODO=commit && export FALSO_MODO && rodar --uma-vez)
confere "$?" 0 "modo com humano roda"
confere "$(git -C "$caso/repo" show-ref -q --verify refs/heads/feature/loop-autonomo/7 && echo sim || echo não)" sim "modo com humano deixa a branch local"
confere "$(tem_ramo_remoto feature/loop-autonomo/7)" não "modo com humano não envia a branch"
confere "$(grep -c 'pr create' "$caso/registro/gh.log")" 0 "modo com humano não abre PR"
(FALSO_MODO=commit && export FALSO_MODO && rodar --voltas 2)
confere "$(voltas_rodadas)" 1 "depois do modo com humano, a tarefa com branch local fica fora da fila"

# 4. Decisão pendente: comenta na tarefa e marca, sem branch
preparar pergunta
(FALSO_MODO=pergunta && export FALSO_MODO && rodar --voltas 1)
confere "$(grep -c 'Recomendo JSON' "$caso/registro/comentario.md")" 1 "comenta a pergunta na tarefa"
confere "$(grep -c 'issue edit 7 --add-label situação: precisa de decisão' "$caso/registro/gh.log")" 1 "marca a tarefa como precisa de decisão"
confere "$(tem_ramo_remoto feature/loop-autonomo/7)" não "pergunta não gera branch"

# 5. Commits descartados: atribuição, token, commit fora da branch da volta, erro do container
for modo in coautor token outra falha nada; do
  preparar "descarte-$modo"
  (FALSO_MODO=$modo && export FALSO_MODO && rodar --voltas 1)
  confere "$(tem_ramo_remoto feature/loop-autonomo/7)" não "modo $modo não envia branch"
  confere "$(grep -c 'pr create' "$caso/registro/gh.log")" 0 "modo $modo não abre PR"
done
confere "$(grep -c 'erro 3' "$base_teste/descarte-falha/saida.txt")" 1 "avisa o erro do container"
confere "$(grep -c 'escreveu o token do Claude' "$base_teste/descarte-token/saida.txt")" 1 "avisa o token num commit"

# 6. Fila vazia (só tarefas bloqueadas ou com decisão pendente): para sem chamar o container
preparar vazia
(FALSO_FILA=vazia && export FALSO_FILA && rodar --voltas 3)
confere "$?" 0 "fila vazia termina sem erro"
confere "$(grep -c 'Nada a fazer' "$caso/saida.txt")" 1 "avisa que não há tarefa"
confere "$(voltas_rodadas)" 0 "não roda o container sem tarefa"

# 7. Consulta de bloqueio que falha deixa a tarefa de fora
preparar api-falha
(FALSO_API=falha && export FALSO_API && rodar --voltas 1)
confere "$(voltas_rodadas)" 0 "tarefa com bloqueio ilegível fica fora da fila"

# 8. Limite de voltas: com uma tarefa só, a segunda volta acha a fila vazia
preparar limite
(FALSO_MODO=commit && export FALSO_MODO && rodar --voltas 3)
confere "$(voltas_rodadas)" 1 "não repete a tarefa já enviada"
confere "$(grep -c 'Nada a fazer' "$caso/saida.txt")" 1 "para quando a fila esvazia"

# 9. Tipo da branch vem do título, mesmo com escopo
preparar bugfix
(FALSO_FILA=bugfix FALSO_MODO=commit && export FALSO_FILA FALSO_MODO && rodar --voltas 1)
confere "$(tem_ramo_remoto bugfix/loop-autonomo/7)" sim "título bugfix(escopo) gera branch bugfix/"

# 10. Opção --base: a volta parte de dev e o PR vai para dev
preparar base-dev
git -C "$caso/repo" checkout -q -b dev
echo dev >"$caso/repo/dev.txt"
git -C "$caso/repo" add dev.txt
git -C "$caso/repo" commit -q -m "chore(repositorio): cria a branch dev"
git -C "$caso/repo" push -q origin dev
git -C "$caso/repo" checkout -q main
dev_antes=$(git -C "$caso/origem.git" rev-parse dev)
main_antes=$(git -C "$caso/origem.git" rev-parse main)
(FALSO_MODO=commit && export FALSO_MODO && rodar --base dev --voltas 1)
confere "$?" 0 "volta com --base dev roda"
confere "$(tem_ramo_remoto feature/loop-autonomo/7)" sim "--base dev envia a branch da tarefa"
confere "$(git -C "$caso/origem.git" merge-base --is-ancestor "$dev_antes" feature/loop-autonomo/7 && echo sim || echo não)" sim "a branch enviada parte de dev"
confere "$(git -C "$caso/origem.git" rev-list --count "$dev_antes..feature/loop-autonomo/7")" 1 "a branch enviada só acrescenta o commit da volta a dev"
confere "$(grep -c -- '--draft --base dev --head feature/loop-autonomo/7' "$caso/registro/gh.log")" 1 "abre PR em rascunho da branch para dev"
confere "$(git -C "$caso/origem.git" rev-parse dev)" "$dev_antes" "não mexe na dev do remoto"
confere "$(git -C "$caso/origem.git" rev-parse main)" "$main_antes" "não mexe na main do remoto com --base dev"

# 11. A tarefa da vez é escolhida antes de abrir o container, por Prioridade; sem sugestão, vale o padrão
vez() { # nome do caso, Prioridade da #6, tarefa esperada e descrição
  preparar "vez-$1"
  (FALSO_FILA=duas FALSO_SEIS=$2 && export FALSO_FILA FALSO_SEIS && rodar --voltas 1)
  confere "$(jq -c 'map(.number)' "$caso/registro/fila.json")" "[$3]" "$4"
}
vez baixa Baixa 7 "Prioridade Alta passa na frente do número menor, e só ela vai para o container"
vez media Média 7 "Alta passa na frente de Média"
vez urgente Urgente 6 "Urgente passa na frente de Alta"
vez empate Alta 6 "no empate, vai a de menor número, mesmo listada depois"
vez sem-prioridade "" 7 "tarefa sem Prioridade vai para o fim"
preparar detalhe-falha
(FALSO_FILA=duas FALSO_DETALHE=1 && export FALSO_FILA FALSO_DETALHE && rodar --voltas 1)
confere "$(jq -c 'map(.number)' "$caso/registro/fila.json")" "[6]" "tarefa com os campos ilegíveis fica de fora"
confere "$(grep -c 'não consegui ler os campos da tarefa #7; ela fica de fora' "$caso/saida.txt")" 1 "e avisa"
preparar so-ela-ilegivel
(FALSO_DETALHE=1 && export FALSO_DETALHE && rodar --voltas 1)
confere "$(grep -c 'Nada a fazer' "$caso/saida.txt")" 1 "só com ela na fila, não há nada a fazer"
preparar sugestao-ilegivel
(FALSO_DETALHE=2 && export FALSO_DETALHE && rodar --voltas 2)
confere "$(voltas_rodadas)" 0 "sugestão que não se consegue ler deixa a tarefa de fora, e não roda no padrão"
confere "$(grep -c 'não consegui ler o modelo sugerido' "$caso/saida.txt")$(grep -c 'não tem o modelo sugerido' "$caso/saida.txt")" 10 "e o aviso diz que a leitura falhou"
for modo in mudo calado; do
  preparar "segue-$modo"
  (FALSO_FILA=duas FALSO_MODO=$modo && export FALSO_FILA FALSO_MODO && rodar --voltas 5)
  confere "$(tr '\n' ' ' <"$caso/registro/ordem")" "7 6 " "modo $modo: a volta que falha não trava a fila"
  confere "$(grep -c '#7' "$caso/repo/.git/tarefas-executar/progresso.md")" 1 "modo $modo: anota a tarefa que falhou"
  confere "$(grep -c 'pr create' "$caso/registro/gh.log")" 0 "modo $modo: não abre PR"
done
preparar pergunta-calada
(FALSO_MODO=pergunta-calada && export FALSO_MODO && rodar --voltas 1)
confere "$(grep -c 'issue comment 7' "$caso/registro/gh.log")$(grep -c 'Recomendo JSON' "$caso/registro/comentario.md")" 11 "pergunta sem dizer a tarefa vai para a tarefa da vez"
preparar outra-tarefa
(FALSO_FILA=duas FALSO_SEIS=Urgente && export FALSO_FILA FALSO_SEIS && rodar --voltas 5)
confere "$(voltas_rodadas)$(grep -c 'indicou a tarefa #7, e não a #6' "$caso/saida.txt")$(grep -c 'pr create' "$caso/registro/gh.log")" 110 "agente que fez outra tarefa: para sem abrir PR"
preparar sem-sugestao
(FALSO_SUGESTAO=nenhuma && export FALSO_SUGESTAO && rodar --voltas 1)
confere "$(grep -c "^run .* 60 - -\$" "$caso/registro/docker.log")" 1 "tarefa sem sugestão roda no padrão do Claude Code"
confere "$(grep -c 'a tarefa #7 não tem o modelo sugerido' "$caso/saida.txt")" 1 "avisa que a tarefa não tem sugestão"

# 12. volta.sh passa ao Claude Code só o que recebeu
mkdir -p "$base_teste/volta/bin" "$base_teste/volta/contexto"
: >"$base_teste/volta/contexto/instrucoes.md"
sed "s|/contexto|$base_teste/volta/contexto|g; s|/trabalho|$base_teste/volta|g" "$raiz/codigos-fontes/plugins/base/loop/volta.sh" >"$base_teste/volta/volta.sh"
printf '#!/bin/sh\nprintf "%%s\\n" "$*" >"%s"\n' "$base_teste/volta/chamada" >"$base_teste/volta/bin/timeout"
printf '#!/bin/sh\nexit 0\n' >"$base_teste/volta/bin/git"
chmod +x "$base_teste/volta/bin/timeout" "$base_teste/volta/bin/git"
volta() { PATH="$base_teste/volta/bin:$PATH" sh "$base_teste/volta/volta.sh" "$@"; cat "$base_teste/volta/chamada"; }
confere "$(volta 60 opus medium)" "3600 claude -p --model opus --effort medium --dangerously-skip-permissions" "volta.sh abre o Claude Code com o modelo e o esforço"
confere "$(volta 60 - -)" "3600 claude -p --dangerously-skip-permissions" "volta.sh sem sugestão não passa opção"
confere "$(volta 60 haiku -)" "3600 claude -p --model haiku --dangerously-skip-permissions" "volta.sh com uma parte só passa só ela"

# Duas execuções no mesmo repositório, com um mkdir que aceita a pasta que já existe, como o do Ubuntu 26.04
# pode fazer quando duas a criam no mesmo instante: a trava não pode depender dele
mkdir "$base_teste/mkdir-falso"
printf '#!/bin/sh\nexec %s -p "$@"\n' "$(command -v mkdir)" >"$base_teste/mkdir-falso/mkdir"
chmod +x "$base_teste/mkdir-falso/mkdir"
preparar duas-execucoes
# shellcheck disable=SC2030,SC2031 # o PATH só vale no subshell, de propósito
(PATH="$base_teste/mkdir-falso:$PATH" FALSO_SEGUNDA="$caso/repo" FALSO_CMD="$cmd" FALSO_TRAVA="$caso/repo/.git/tarefas-executar/trava" && export PATH FALSO_SEGUNDA FALSO_CMD FALSO_TRAVA && rodar --uma-vez)
confere "$?" 0 "duas execuções: a primeira segue"
confere "$(cat "$caso/registro/segunda.codigo")" 1 "duas execuções: a segunda para com erro"
confere "$(grep -c 'outro tarefas-executar já roda' "$caso/registro/segunda.txt")" 1 "duas execuções: a segunda diz que outra já roda"
confere "$(voltas_rodadas)" 1 "duas execuções: a segunda não chega ao container"
confere "$(wc -l <"$caso/registro/segunda.txt" | tr -d ' ')" 1 "duas execuções: a segunda só mostra a mensagem em português"
confere "$(cat "$caso/registro/segunda.trava")" sim "duas execuções: a recusada não apaga a trava da primeira"
confere "$(test -e "$caso/repo/.git/tarefas-executar/trava" && echo sim || echo não)" não "duas execuções: a primeira solta a trava no fim"

# Cada worktree tem a sua pasta dentro de .git, mas a trava é uma só para o repositório inteiro
preparar worktree
git -C "$caso/repo" worktree add -q "$caso/outra" -b outra-pasta
(FALSO_SEGUNDA="$caso/outra" FALSO_CMD="$cmd" FALSO_TRAVA="$caso/repo/.git/tarefas-executar/trava" && export FALSO_SEGUNDA FALSO_CMD FALSO_TRAVA && rodar --uma-vez)
confere "$(cat "$caso/registro/segunda.codigo")" 1 "worktree: a segunda execução para com erro"
confere "$(voltas_rodadas)" 1 "worktree: a segunda não chega ao container"
confere "$(cat "$caso/registro/segunda.trava")" sim "worktree: a recusada não apaga a trava da primeira"

# A limpeza da pasta temporária falha (o falso apaga e responde erro): a trava sai mesmo assim
preparar limpeza-falha
mkdir "$base_teste/rm-falso"
# shellcheck disable=SC2016 # o texto é o script falso, que expande quando roda
printf '#!/bin/sh\nfalha=0\n[ -d "${2:-}/contexto" ] && falha=1\n%s "$@"\nexit "$falha"\n' "$(command -v rm)" >"$base_teste/rm-falso/rm"
chmod +x "$base_teste/rm-falso/rm"
# shellcheck disable=SC2030,SC2031 # o PATH só vale no subshell, de propósito
(PATH="$base_teste/rm-falso:$PATH" && export PATH && rodar --uma-vez)
confere "$?" 0 "limpeza que falha: a execução termina sem erro"
confere "$(test -e "$caso/repo/.git/tarefas-executar/trava" && echo sim || echo não)" não "limpeza que falha: solta a trava"

# Com CDPATH exportado, o cd do .git comum não pode ir para o .git de outra pasta
preparar cdpath
mkdir -p "$base_teste/outra-raiz/.git"
(CDPATH="$base_teste/outra-raiz" && export CDPATH && rodar --uma-vez)
confere "$?" 0 "CDPATH exportado: a execução segue"
confere "$(test -f "$caso/repo/.git/tarefas-executar/progresso.md" && echo sim || echo não)" sim "CDPATH exportado: o progresso fica no .git do repositório"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
