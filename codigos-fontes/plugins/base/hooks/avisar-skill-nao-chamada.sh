#!/bin/sh
# Avisa quando o commit ou a criação do PR roda sem a skill do passo ter sido chamada na conversa, e
# barra o merge nesse caso, porque depois dele o aviso chega tarde. Só conta a chamada feita depois da
# criação da última branch. O resumo automático tira as skills da conversa e devolve as chamadas num
# anexo, logo depois: a que o anexo não lista deixa de contar. O hook vê o nome no anexo, e não se o texto voltou inteiro. A criação
# só é ignorada quando há como provar que foi em outro repositório, de um destes jeitos; na dúvida, conta:
# - pelo nome: ele está escrito no comando e não é branch nem aparece no reflog do repositório do passo. No PR e
#   no merge, ela ainda conta se foi criada num clone com o mesmo endereço no GitHub, quando a pasta se lê no comando
# - pela pasta, quando o nome vem de variável ou de worktree add, ou não se sabe o repositório do passo (-R, GH_REPO,
#   a URL do PR, o GraphQL e o gh api sem o endereço da conversa): o próprio comando entrou nela antes (cd, pushd ou
#   git -C, com o caminho completo, o do mktemp ou uma variável definida uma vez só ali; o que pode não ter rodado,
#   como o cd num if já fechado, num pipe ou numa função, não prova nada), e ela é de outro repositório ou é uma pasta
#   temporária que não existe mais ou não é repositório. No PR e no merge, o outro não pode ter o mesmo endereço no
#   GitHub nem, quando não se sabe o repositório do passo, endereço nenhum, e o comando não pode clonar para uma
#   pasta que não existe mais. Fora de um repositório, a conversa trabalha em clones, e a criação conta.
# Limites: o worktree ou o clone do repositório do passo numa pasta temporária, já removido, é tomado por um
# ensaio. A pasta do cd que falhou, ou que não rodou porque falhou o comando antes do &&, é tomada pela da
# criação, e a variável trocada por um arquivo que o comando carrega (. arquivo) fica com o valor escrito.
# O aviso chega ao agente junto do resultado do comando. Sem o arquivo da conversa ou com ele
# ilegível, não avisa nem barra. Dentro de um agente (agent_id) não avisa, e no merge vale a skill
# chamada na conversa principal ou na do agente; sem achar a do agente, não barra.
# O merge só conta onde é comando: o texto entre aspas não conta, salvo depois de sh -c ou eval, nem o
# corpo de um heredoc sem sh, bash, zsh, dash, ksh, eval ou source na linha; o shell seguido do arquivo
# que ele roda, ou de uma variável entre aspas, não entra nessa conta. A skill chamada na mesma mensagem
# do merge não conta, porque o agente ainda não a leu quando escreveu o comando; sem achar a mensagem do
# comando na conversa, conta.
# Não vê o merge dentro de um script, de uma variável ou de um alias, o texto que chega a um shell de outro
# jeito (echo ... | sh, <<<, su -c, ssh, ". /dev/stdin"), a mutação lida de um arquivo nem o merge feito
# sem o gh.
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada

# Junta a linha que termina em barra invertida com a seguinte
COMANDO_SEM_HEREDOC=$(printf '%s\n' "$COMANDO_SEM_HEREDOC" | awk '{ if (sub(/\\$/, " ")) printf "%s", $0; else print }')
partes=$(partes_do_comando)
[ -n "$partes" ] || exit 0
partes=$(printf '%s\n' "$partes" | grep -Ev -- '[[:space:]](--help|--dry-run)([[:space:]]|$)')
parte_contem() { printf '%s\n' "$partes" | grep -Eq -- "$1"; }

# O comando sem comentários nem heredoc que nenhum shell lê, com o que está dentro de $( ), de crases e de
# sh -c ou eval em linhas próprias e, no texto entre aspas, com "_" no lugar de espaço, separador e aspa.
# Aspa que não fecha: o comando como veio
sem_texto_entre_aspas() {
  printf '%s\n' "$COMANDO_SEM_HEREDOC" | LC_ALL=C awk '
    BEGIN { comeco = "(^|[^A-Za-z0-9_.-])" }
    # um shell que pode ler o heredoc da linha: o que roda um arquivo de script não conta
    function shell_le(l) {
      gsub(/[0-9]*[<>]/, ">", l)
      if (l ~ comeco "(ba|z|da|k)?sh[ \t]+(ba|z|da|k)?sh([^A-Za-z0-9_./-]|$)") return 1
      if (l !~ /\/dev\/(stdin|fd)/) gsub(comeco "(ba|z|da|k)?sh[ \t]+(-[abd-np-rt-zA-NP-Z]+[ \t]+)*[\"\047]?([A-Za-z0-9_.~/]|[$][A-Za-z0-9_{}]+[\"/])", " ", l)
      return l ~ comeco "((ba|z|da|k)?sh|eval|source)([^A-Za-z0-9_./-]|$)"
    }
    function neutro(c) { return c ~ /[ \t\n;&|"\047]/ ? "_" : c }
    function abre(t, f, c) { nivel++; texto[nivel] = t; fim[nivel] = f; escapa[nivel] = f != "\047" || c; feito[nivel] = "" }
    function fecha(no_lugar) {
      saida = saida feito[nivel] "\n"
      nivel--; feito[nivel] = feito[nivel] no_lugar
    }
    # guarda na fila o que está entre as aspas que começam em i, e deixa i na que fecha
    function guarda(aspa,   c, p) {
      p = ""
      for (i++; i <= n && (c = substr(t, i, 1)) != aspa; i++) {
        if (c == "\\" && aspa == "\"" && substr(t, i + 1, 1) ~ /["\\$`]/) c = substr(t, ++i, 1)
        p = p c
      }
      fila[++ultimo] = p
    }
    marca != "" {
      guardado = guardado $0 "\n"; corpo = $0; sub(/^\t+/, "", corpo)
      if (corpo == marca) marca = guardado = ""
      next
    }
    {
      inteiro = inteiro $0 "\n"
      if (match($0, /<<-?[ \t]*["\047]?[A-Za-z_][A-Za-z0-9_.-]*/) && substr($0, RSTART - 1, 1) != "<") {
        marca = substr($0, RSTART, RLENGTH); sub(/^<<-?[ \t]*["\047]?/, "", marca)
        if (shell_le(substr($0, 1, RSTART - 1) "<" substr($0, RSTART + RLENGTH))) marca = ""
      }
    }
    END {
      inteiro = inteiro guardado
      fila[ultimo = 1] = inteiro
      for (vez = 1; vez <= ultimo; vez++) {
        t = fila[vez]; n = length(t); nivel = -1; abre(0, "")
        for (i = 1; i <= n; i++) {
          c = substr(t, i, 1); dois = substr(t, i, 2)
          if (c == fim[nivel]) { fecha(texto[nivel] ? feito[nivel] c : "X"); continue }
          if (c == "\\" && escapa[nivel]) { feito[nivel] = feito[nivel] neutro(substr(t, ++i, 1)); continue }
          if (dois == "$(" && fim[nivel] != "\047") { i++; abre(0, ")"); continue }
          if (c == "`" && fim[nivel] != "\047") { abre(0, "`"); continue }
          if (texto[nivel]) { feito[nivel] = feito[nivel] neutro(c); continue }
          if (c == "(") { abre(0, ")"); continue }
          if (c == "#" && (i == 1 || substr(t, i - 1, 1) ~ /[ \t\n;&|(]/)) { while (i < n && substr(t, i + 1, 1) != "\n") i++; continue }
          if (c ~ /["\047]/) {
            if (feito[nivel] ~ /(^|[^A-Za-z0-9_.])((ba|z|da|k)?sh["\047]?([ \t]+[-+][^ \t]*o[ \t]+[a-z]+|[ \t]+[-+][^ \t]+)*[ \t]+-[A-Za-z]*c[A-Za-z]*([ \t]+[-+][^ \t]*o[ \t]+[a-z]+|[ \t]+[-+][^ \t]+)*|eval([ \t]+--)?)[ \t]+[$]?$/) { guarda(c); feito[nivel] = feito[nivel] "X" }
            else { feito[nivel] = feito[nivel] c; abre(1, c, substr(t, i - 1, 1) == "$") }
            continue
          }
          feito[nivel] = feito[nivel] c
        }
        for (; nivel > 0; fecha(" ")) if (texto[nivel]) aberta = 1
        saida = saida feito[0] "\n"
      }
      printf "%s", aberta ? inteiro : saida
    }'
}

fim="([[:space:])\"']|\$)"
valor="([^[:space:]\"']|\"[^\"]*\"|'[^']*')+"
git="^git([[:space:]]+((-[Cc]|--git-dir|--work-tree|--namespace)[[:space:]]+$valor|-[^[:space:]Cc][^[:space:]]*))*[[:space:]]+"
pr="^gh[[:space:]]+pr([[:space:]]+(-R|--repo)[[:space:]=]*$valor)*[[:space:]]+"
api='^gh[[:space:]]+api[[:space:]](.*[[:space:]])?["'"'"']?[^[:space:]]*/pulls'
metodo='[[:space:]](-X|--method)[[:space:]=]*["'"'"']?'
graphql() { parte_contem '^gh[[:space:]]+api[[:space:]]+graphql' && chamada_contem "$1[[:space:]]*\\("; }
passos=""
parte_contem "${git}commit$fim" && passos="git-criar-commit"
pela_api=""
if graphql createPullRequest ||
  printf '%s\n' "$partes" | grep -E -- "$api$fim" | grep -Ev -- "${metodo}GET" |
    grep -Eq -- "${metodo}POST|[[:space:]](-f|-F|--field|--raw-field|--input)([[:space:]=]|\$)"; then
  pela_api=1; passos="$passos github-criar-pr"
elif parte_contem "${pr}(create|new)$fim"; then
  passos="$passos github-criar-pr"
fi
mescla=""
case $COMANDO in
  *merge*|*PullRequest*)
    inteiro=$COMANDO_SEM_HEREDOC
    COMANDO_SEM_HEREDOC=$(sem_texto_entre_aspas)
    partes=$(partes_do_comando | grep -Ev -- '[[:space:]](--help|-h|--disable-auto)([[:space:]]|$)')
    COMANDO_SEM_HEREDOC=$inteiro
    repo="([[:space:]]+(-R|--repo)[[:space:]]*$valor)*"
    fim="([[:space:]<>\"']|\$)"
    if printf '%s\n' "$partes" | grep -E -- "$api/[^[:space:]/]+/merge([/?]|$fim)" | grep -Eiq -- "${metodo}PUT" ||
      { parte_contem '^gh[[:space:]]+api[[:space:]]+graphql' && comando_contem '(mergePullRequest|enablePullRequestAutoMerge|enqueuePullRequest)[[:space:]]*\('; }; then
      mescla=1 pela_api=1
    elif parte_contem "^gh${repo}[[:space:]]+pr${repo}[[:space:]]+merge$fim"; then
      mescla=1
    fi
    [ -z "$mescla" ] || passos="$passos github-mesclar-pr" ;;
esac
[ -n "$passos" ] || exit 0

conversa=$(printf '%s' "$ENTRADA" | jq -r '.transcript_path // empty' 2>/dev/null)
[ -f "$conversa" ] && [ -r "$conversa" ] || exit 0
atual=$(printf '%s' "$ENTRADA" | jq -r '.tool_use_id // empty' 2>/dev/null)
agente=$(printf '%s' "$ENTRADA" | jq -r '.agent_id // empty' 2>/dev/null)
set -- "$conversa"
if [ -n "$agente" ]; then
  [ -n "$mescla" ] || exit 0
  passos=github-mesclar-pr
  conversa="${conversa%.jsonl}/subagents/agent-$agente.jsonl"
  [ -r "$conversa" ] || exit 0
  set -- "$@" "$conversa"
fi

# O comando é gravado na conversa logo depois de o hook começar, e o que veio antes dele, antes: no merge,
# procura por ele durante 3 segundos, para não barrar quem acabou de chamar a skill. A mensagem é a do comando
mensagem=""
if [ -n "$mescla" ]; then
  for espera in 1 1 1 0; do
    linha=$(grep -F "\"id\":\"$atual\"" "$conversa") && break
    sleep "$espera"
  done
  mensagem=$(printf '%s\n' "$linha" | jq -r '.message.id // empty' 2>/dev/null)
fi

# Uma linha por evento: "chama <skill>", "resumo", "devolve <skill>" (o anexo do resumo) e
# "cria <nomes>", com o comando em JSON depois de uma tabulação (criação de branch)
eventos=$(grep -hE '"name": ?"(Skill|Bash)"|"compact_boundary"|"invoked_skills"|<command-name>' "$@" |
  jq -Rr --arg atual "$atual" --arg mensagem "$mensagem" '
    def sem_corpos(linha): gsub("\\\\\n"; " ") | gsub("<<-?[ \t]*[\"\u0027]?(?<m>[A-Za-z_][A-Za-z0-9_.-]*)(?<resto>[^\n]*)\n(?:[^\n]*\n)*?[ \t]*\\k<m>(?=\n|$)"; linha);
    def sem_texto: sem_corpos("");
    # nomes das branches criadas, ou "?" quando alguma criação não tem o nome escrito no comando
    def nomes: sem_texto |
      if test("worktree[ \t]+add") then "?" else
        ([scan("switch[^\n;&|]*?[ \t](?:-[a-zA-Z]*[cC]|--create|--force-create)|checkout[^\n;&|]*?[ \t]-[a-zA-Z]*[bB]|develop[ \t]")] | length) as $criacoes |
        [scan("(?:switch[^\n;&|]*?[ \t](?:-[a-zA-Z]*[cC]|--create|--force-create)|checkout[^\n;&|]*?[ \t]-[a-zA-Z]*[bB]|develop[ \t][^\n;&|]*?--name)(?:[ \t]+|=)([^ \t\n;&|()<>]+)") |
          .[0] | gsub("^[\"\u0027]|[\"\u0027]$"; "")] |
        if length != $criacoes or any(.[]; test("^[A-Za-z0-9_][A-Za-z0-9_./-]*$") | not) then "?" else join(" ") end
      end;
    def cria_branch: sem_texto | test("(^|[;&|(\n])[ \t]*((then|do|else|env|sudo|[A-Za-z_][A-Za-z0-9_]*=[^ \t\n]*)[ \t]+)*(" +
      "git([ \t]+-C[ \t]+([^ \t\"\u0027]|\"[^\"]*\"|\u0027[^\u0027]*\u0027)+)?[ \t]+" +
        "(switch[^\n;&|]*[ \t](-[a-zA-Z]*[cC]|--create|--force-create)|checkout[^\n;&|]*[ \t]-[a-zA-Z]*[bB]|worktree[ \t]+add[^\n;&|]*[ \t]-[bB])" +
      "|gh[ \t]+issue[ \t]+develop[ \t][^\n;&|]*(--checkout|[ \t]-c))([ \t=\n;&|)<>]|$)");
    fromjson? | objects |
    if .subtype? == "compact_boundary" then "resumo"
    elif .type == "attachment" then
      .attachment | objects | select(.type == "invoked_skills") | .skills[]? | objects | .name | strings | "devolve " + .
    elif .type == "assistant" then
      (.message.id == $mensagem) as $junto |
      .message.content[]? | objects | select(.type == "tool_use" and .id != $atual) |
      if .name == "Skill" and $junto then empty
      elif .name == "Skill" then "chama " + (.input.skill | strings)
      elif .name == "Bash" and ((.input.command // "") | cria_branch) then "cria " + (.input.command | nomes) + "\t" + (.input.command | sem_corpos(.resto | ltrimstr("\"") | ltrimstr("\u0027")) | tojson)
      else empty end
    elif .type == "user" then
      .message.content | if type == "array" then .[] | .text? // empty else . end | strings |
      select(startswith("<command-")) | capture("<command-name>/?(?<v>[^<]+)</command-name>") | "chama " + .v
    else empty end' 2>/dev/null) || exit 0
arvores_de() { # as pastas do repositório e dos worktrees dele; falha fora de um repositório
  arvores=$(git -C "$1" worktree list --porcelain 2>/dev/null) || return 1
  printf '%s\n' "$arvores" | sed -n 's/^worktree //p'
}
enderecos_de() { # dono/repositório de cada endereço que não é uma pasta desta máquina; falha sem nenhum
  git -C "$1" config --get-regexp '^remote\..*\.(push)?url$' 2>/dev/null | sed 's/^[^ ]* //' | grep -Ev '^([/.~]|file:)' |
    sed -E -e 's#/*$##' -e 's/\.git$//' -e 's#^.*[/:]([^/:]+/[^/:]+)$#\1#' | grep .
}
# O passo feito pelo gh api é no repositório da conversa ou no de um cd do comando: todo caminho repos/.../pulls
# traz {owner}/{repo}, o endereço do da conversa ou uma variável com ele ou com a resposta do gh repo view
api_daqui() {
  ! comando_contem '(createPullRequest|mergePullRequest|enablePullRequestAutoMerge|enqueuePullRequest)[[:space:]]*\(' || return 1
  caminho="repos/[^[:space:]\"'\`]+/pulls"
  ! printf '%s\n' "$COMANDO_SEM_HEREDOC" | sed -E "s#$caminho##g" | grep -q '/pulls' || return 1
  alvos=$(printf '%s\n' "$COMANDO_SEM_HEREDOC" | grep -Eo -- "$caminho" | sed -e 's#^repos/##' -e 's#/pulls$##' | sort -u)
  while IFS= read -r alvo; do
    case $alvo in
      '{owner}/{repo}'|:owner/:repo) continue ;;
      \$*)
        variavel=$(printf '%s\n' "$alvo" | sed -nE 's/^[$][{]?([A-Za-z_][A-Za-z0-9_]*)[}]?$/\1/p')
        [ "$(printf '%s\n' "$COMANDO_SEM_HEREDOC" | grep -Eo -- "(^|[[:space:];&|(\"'])${variavel:-_}([^[:alnum:]_]|\$)" | wc -l)" -eq 1 ] || return 1
        alvo=$(printf '%s\n' "$COMANDO_SEM_HEREDOC" | grep -Eo -- "(^|[[:space:];&|(])$variavel=([$][(][^)]*[)]|[^[:space:];&|)]*)" |
          sed -E -e 's/^[^=]*=//' -e "s/^[\"'](.*)[\"']\$/\1/") ;;
    esac
    printf '%s\n' "$alvo" | grep -Eqx "[$][(]gh repo view --json nameWithOwner (--jq|-q) ['\"]?[.]nameWithOwner['\"]?( 2>/dev/null)?[)]" && continue
    enderecos_de "$DIRETORIO" | grep -qixF -- "$alvo" || return 1
  done <<ALVOS
$alvos
ALVOS
}
# Repositórios do passo: o da conversa e os citados no comando por cd ou git -C, com os worktrees de
# cada um, que têm o próprio reflog. Outra forma de apontar o repositório, ou um caminho que não leva
# a um (ou que vem de variável), deixa a dúvida, e não há como provar nada
repositorios() {
  [ -z "$pela_api" ] || api_daqui || return 1
  ! printf '%s\n' "$COMANDO_SEM_HEREDOC" | sed -E 's/(^|[;&|([:space:]])git[[:space:]]+-C[[:space:]]/\1git /g' |
    grep -Eq -e '(^|[;&|([:space:]])((-C|--repo|--git-dir|--work-tree|pushd)([[:space:]=]|$)|-R)' \
      -e 'GIT_DIR=|GIT_WORK_TREE=|GH_REPO=|gh[[:space:]]+pr[^;&|]*https://' \
      -e "[\"'\`](cd|pushd)[[:space:]]" || return 1
  printf '%s\n' "$DIRETORIO" "$(printf '%s\n' "$COMANDO_SEM_HEREDOC" |
    grep -Eo -- "(^|[;&|(]|[[:space:]])(cd|git[[:space:]]+-C)[[:space:]]+(\"[^\"]*\"|'[^']*'|[^[:space:];&|)]+)" |
    sed -E -e 's/^[;&|([:space:]]*(cd|git[[:space:]]+-C)[[:space:]]+//' -e "s/^[\"']//" -e "s/[\"']\$//")" |
    while IFS= read -r pasta; do
      case $pasta in '') continue ;; /*) ;; *) pasta=$DIRETORIO/$pasta ;; esac
      arvores_de "$pasta" || exit 1
    done
}
pastas=$(repositorios) || pastas=""

daqui=$(arvores_de "$DIRETORIO") || daqui=""

enderecos_do_passo() { # lista inteira antes de quem a lê, que pode parar no primeiro
  printf '%s\n' "$pastas" | while IFS= read -r pasta; do enderecos_de "$pasta"; done | sort -u | grep .
}
mesmo_endereco() { # a pasta é de um repositório com um endereço de um dos repositórios do passo
  publicos=$(enderecos_de "$1") || return 1
  enderecos_do_passo | grep -qixF -- "$publicos"
}
clona_daqui() { # o comando clona de um endereço de um dos repositórios do passo
  publicos=$(enderecos_do_passo) || return 1
  printf '%s\n' "$COMANDO_SEM_HEREDOC" | grep -E '[[:space:]]clone[[:space:]]' | grep -qiF -- "$publicos"
}
de_fora() { # a pasta em que um comando criou a branch é de um repositório que não pode ser o do passo
  case $1 in /*) ;; *) return 1 ;; esac
  existe=$1
  [ -d "$1" ] || case $1 in */../*) return 1 ;; esac
  until [ -d "$existe" ]; do
    # a pasta de um worktree apagada sem o git saber continua na lista dele
    ! printf '%s\n' "${pastas:-$daqui}" | grep -qxF -- "$(printf '%s\n' "$existe" "/private$existe")" || return 1
    existe=$(dirname -- "$existe")
  done
  if dela=$(arvores_de "$existe"); then
    ! printf '%s\n' "$dela" | grep -qxF -- "${pastas:-$daqui}" || return 1
    # o PR e o merge podem ser de uma branch enviada do clone para o mesmo endereço
    [ "$passos" != git-criar-commit ] || return 0
    enderecos_de "$existe" >/dev/null || return 0
    [ -n "$pastas" ] || return 1
    ! mesmo_endereco "$existe"
    return
  fi
  # a pasta do mktemp pode existir ainda, e o clone dela ter o endereço do passo
  [ "$passos" = git-criar-commit ] || ! printf '%s\n' "$COMANDO_SEM_HEREDOC" | grep -Eq '[[:space:]]clone[[:space:]]' || return 1
  case $1 in /tmp/*|/var/tmp/*|/var/folders/*|/private/tmp/*|/private/var/tmp/*|/private/var/folders/*) return 0 ;; esac
  return 1
}
criada_fora() { # o comando de COMANDO_SEM_HEREDOC só cria branch nas pastas de locais, todas de outro repositório
  # a conversa fora de um repositório trabalha em clones, e o apagado pode ter sido o da tarefa
  [ -n "$pastas$daqui" ] || return 1
  # o commit numa pasta que não se sabe qual é pode ser na do ensaio
  case "$passos,$pastas" in *git-criar-commit*,) return 1 ;; esac
  # o "<<" que sobra é de um heredoc de marca fora do comum, com o corpo ainda no texto
  ! printf '%s\n' "$COMANDO_SEM_HEREDOC" | grep -Eq 'gh[[:space:]]+issue[[:space:]]+develop|(^|[^<])<<([^<]|$)' || return 1
  while IFS= read -r local; do de_fora "$local" || return 1; done <<LOCAIS
$locais
LOCAIS
}
criada_aqui() { # nomes das branches de um comando, ou "?", e o comando em JSON
  if [ "$1" != "?" ]; then
    for nome in $1; do
      printf '%s\n' "${pastas:-$daqui}" | while IFS= read -r pasta; do
        if git -C "$pasta" rev-parse -q --verify "refs/heads/$nome" >/dev/null 2>&1 ||
          git -C "$pasta" reflog show --format=%gs HEAD 2>/dev/null |
          awk -v n="$nome" '$0 ~ /^checkout: / && $NF == n { achou = 1 } END { exit !achou }'; then
          exit 1
        fi
      done || return 0
    done
    [ -z "$pastas" ] || [ "$passos" != git-criar-commit ] || return 1
  fi
  # de um heredoc, nem o corpo que um shell lê: a pasta serve de prova, e o texto de um script não prova nada
  COMANDO_SEM_HEREDOC=$(printf '%s' "$2" | jq -r .) || return 0
  locais=$(alvos_do_git nova-branch | sort -u)
  if [ "$1" != "?" ] && [ -n "$pastas" ]; then
    while IFS= read -r local; do
      if [ -d "$local" ]; then ! mesmo_endereco "$local"; else ! clona_daqui; fi || return 0
    done <<LOCAIS
$locais
LOCAIS
    return 1
  fi
  ! criada_fora
}
# A última criação que conta, procurada da mais nova para a mais antiga, e só entre as que vieram depois de uma
# skill do passo: examinar todas demora segundos numa conversa longa
tab=$(printf '\t')
corte=$(printf '%s\n' "$eventos" | awk -v passos=" $passos " '
  $1 == "chama" { nome = $2; sub(/^base:/, "", nome); if (index(passos, " " nome " ")) chamou = 1 }
  $1 == "cria" && chamou { linha[++n] = NR "\t" substr($0, 6) }
  END { for (; n; n--) print linha[n] }' | while IFS= read -r linha; do
  criacao=${linha#*"$tab"}
  if criada_aqui "${criacao%%"$tab"*}" "${criacao#*"$tab"}"; then echo "${linha%%"$tab"*}"; break; fi
done)
# Sobra, sem o prefixo do plugin, a skill chamada depois dela e que nenhum resumo tirou
chamadas=$(printf '%s\n' "$eventos" | awk -v corte="${corte:-0}" '
  NR <= corte { next }
  { nome = $0; sub(/^[a-z]+ (base:)?/, "", nome) }
  $1 == "resumo" { split("", presente) }
  $1 == "chama" { chamada[nome] = 1; presente[nome] = 1 }
  $1 == "devolve" && nome in chamada { presente[nome] = 1 }
  END { for (nome in presente) print nome }')

faltam=""
for skill in $passos; do
  printf '%s\n' "$chamadas" | grep -qx -- "$skill" || faltam="$faltam${faltam:+, }$skill"
done
[ -n "$faltam" ] || exit 0

case $faltam in
  *github-mesclar-pr)
    bloquear "o merge é feito com a skill github-mesclar-pr, e ela não foi chamada desde a criação da última branch, só foi chamada nesta mesma mensagem ou não está entre as que o último resumo da conversa devolveu. Chame a skill, leia o que ela pede, faça o que falta e só então rode o comando de novo." ;;
esac

jq -n --arg s "$faltam" '{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext:
  ("Aviso do plugin base (o comando não foi bloqueado): ele faz um passo que tem skill, e ela não foi chamada desde a criação da branch, ou não está entre as que o último resumo da conversa devolveu: " + $s + ". Chame a skill agora, compare o que ela pede com o que foi feito e corrija o que faltou antes de seguir.")}}'
exit 0
