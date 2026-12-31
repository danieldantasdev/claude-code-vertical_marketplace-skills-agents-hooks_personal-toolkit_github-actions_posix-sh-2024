#!/bin/sh
# Avisa, sem bloquear, quando o commit, a criação do PR ou o merge roda sem a skill do passo ter
# sido chamada na conversa. Só conta a chamada feita depois da criação da última branch. O resumo
# automático tira as skills da conversa e devolve as chamadas num anexo, logo depois: a que o anexo
# não lista deixa de contar. O hook vê o nome no anexo, e não se o texto voltou inteiro. A criação
# só é ignorada quando há como provar que foi em outro repositório: o nome está escrito no comando
# e não é branch nem aparece no reflog do repositório do passo. Na dúvida, conta.
# O aviso chega ao agente junto do resultado do comando. Dentro de um agente (agent_id), sem o
# arquivo da conversa ou com ele ilegível, não diz nada.
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada

# Junta a linha que termina em barra invertida com a seguinte
COMANDO_SEM_HEREDOC=$(printf '%s\n' "$COMANDO_SEM_HEREDOC" | awk '{ if (sub(/\\$/, " ")) printf "%s", $0; else print }')
partes=$(partes_do_comando | grep -Ev -- '[[:space:]](--help|--dry-run|--disable-auto)([[:space:]]|$)')
[ -n "$partes" ] || exit 0
parte_contem() { printf '%s\n' "$partes" | grep -Eq -- "$1"; }

fim="([[:space:])\"']|\$)"
valor="([^[:space:]\"']|\"[^\"]*\"|'[^']*')+"
git="^git([[:space:]]+((-[Cc]|--git-dir|--work-tree|--namespace)[[:space:]]+$valor|-[^[:space:]Cc][^[:space:]]*))*[[:space:]]+"
pr="^gh[[:space:]]+pr([[:space:]]+(-R|--repo)[[:space:]=]*$valor)*[[:space:]]+"
api='^gh[[:space:]]+api[[:space:]](.*[[:space:]])?["'"'"']?[^[:space:]]*/pulls'
metodo='[[:space:]](-X|--method)[[:space:]=]*["'"'"']?'
graphql() { parte_contem '^gh[[:space:]]+api[[:space:]]+graphql' && chamada_contem "$1[[:space:]]*\\("; }
passos=""
parte_contem "${git}commit$fim" && passos="git-criar-commit"
if parte_contem "${pr}(create|new)$fim" || graphql createPullRequest ||
  printf '%s\n' "$partes" | grep -E -- "$api$fim" | grep -Ev -- "${metodo}GET" |
    grep -Eq -- "${metodo}POST|[[:space:]](-f|-F|--field|--raw-field|--input)([[:space:]=]|\$)"; then
  passos="$passos github-criar-pr"
fi
if parte_contem "${pr}merge$fim" || graphql mergePullRequest ||
  printf '%s\n' "$partes" | grep -E -- "$api/[^[:space:]/]+/merge$fim" | grep -Eq -- "${metodo}PUT"; then
  passos="$passos github-mesclar-pr"
fi
[ -n "$passos" ] || exit 0

[ -z "$(printf '%s' "$ENTRADA" | jq -r '.agent_id // empty' 2>/dev/null)" ] || exit 0
conversa=$(printf '%s' "$ENTRADA" | jq -r '.transcript_path // empty' 2>/dev/null)
[ -f "$conversa" ] && [ -r "$conversa" ] || exit 0
atual=$(printf '%s' "$ENTRADA" | jq -r '.tool_use_id // empty' 2>/dev/null)

# Uma linha por evento: "chama <skill>", "resumo", "devolve <skill>" (o anexo do resumo) e
# "cria <nomes>" (criação de branch)
eventos=$(grep -E '"name": ?"(Skill|Bash)"|"compact_boundary"|"invoked_skills"|<command-name>' "$conversa" |
  jq -Rr --arg atual "$atual" '
    def sem_texto: gsub("\\\\\n"; " ") | gsub("<<-?[ \t]*[\"\u0027]?(?<m>[A-Za-z_][A-Za-z0-9_.-]*)[^\n]*\n(?:[^\n]*\n)*?[ \t]*\\k<m>(?=\n|$)"; "");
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
      .message.content[]? | objects | select(.type == "tool_use" and .id != $atual) |
      if .name == "Skill" then "chama " + (.input.skill | strings)
      elif .name == "Bash" and ((.input.command // "") | cria_branch) then "cria " + (.input.command | nomes)
      else empty end
    elif .type == "user" then
      .message.content | if type == "array" then .[] | .text? // empty else . end | strings |
      select(startswith("<command-")) | capture("<command-name>/?(?<v>[^<]+)</command-name>") | "chama " + .v
    else empty end' 2>/dev/null) || exit 0
# Repositórios do passo: o da conversa e os citados no comando por cd ou git -C, com os worktrees de
# cada um, que têm o próprio reflog. Outra forma de apontar o repositório, ou um caminho que não leva
# a um (ou que vem de variável), deixa a dúvida, e não há como provar nada
repositorios() {
  ! printf '%s\n' "$COMANDO_SEM_HEREDOC" | sed -E 's/(^|[;&|([:space:]])git[[:space:]]+-C[[:space:]]/\1git /g' |
    grep -Eq -e '(^|[;&|([:space:]])((-C|--repo|--git-dir|--work-tree|pushd)([[:space:]=]|$)|-R)' \
      -e 'GIT_DIR=|GIT_WORK_TREE=|GH_REPO=|gh[[:space:]]+api[[:space:]]|gh[[:space:]]+pr[^;&|]*https://' \
      -e "[\"'\`](cd|pushd)[[:space:]]" || return 1
  printf '%s\n' "$DIRETORIO" "$(printf '%s\n' "$COMANDO_SEM_HEREDOC" |
    grep -Eo -- "(^|[;&|(]|[[:space:]])(cd|git[[:space:]]+-C)[[:space:]]+(\"[^\"]*\"|'[^']*'|[^[:space:];&|)]+)" |
    sed -E -e 's/^[;&|([:space:]]*(cd|git[[:space:]]+-C)[[:space:]]+//' -e "s/^[\"']//" -e "s/[\"']\$//")" |
    while IFS= read -r pasta; do
      case $pasta in '') continue ;; /*) ;; *) pasta=$DIRETORIO/$pasta ;; esac
      arvores=$(git -C "$pasta" worktree list --porcelain 2>/dev/null) || exit 1
      printf '%s\n' "$arvores" | sed -n 's/^worktree //p'
    done
}
pastas=$(repositorios) || pastas=""

criada_aqui() { # nomes das branches de um comando, ou "?"
  [ -n "$pastas" ] || return 0
  [ "$1" != "?" ] || return 0
  for nome in $1; do
    printf '%s\n' "$pastas" | while IFS= read -r pasta; do
      if git -C "$pasta" rev-parse -q --verify "refs/heads/$nome" >/dev/null 2>&1 ||
        git -C "$pasta" reflog show --format=%gs HEAD 2>/dev/null |
        awk -v n="$nome" '$0 ~ /^checkout: / && $NF == n { achou = 1 } END { exit !achou }'; then
        exit 1
      fi
    done || return 0
  done
  return 1
}
# Sobra, sem o prefixo do plugin, a skill chamada depois da última branch e que nenhum resumo tirou
chamadas=$(printf '%s\n' "$eventos" | while IFS= read -r linha; do
  case $linha in
    ("cria "*) criada_aqui "${linha#cria }" && echo cria ;;
    (*) printf '%s\n' "$linha" ;;
  esac
done | awk '
  { nome = $0; sub(/^[a-z]+ (base:)?/, "", nome) }
  $1 == "cria" { split("", chamada) }
  $1 == "cria" || $1 == "resumo" { split("", presente) }
  $1 == "chama" { chamada[nome] = 1; presente[nome] = 1 }
  $1 == "devolve" && nome in chamada { presente[nome] = 1 }
  END { for (nome in presente) print nome }')

faltam=""
for skill in $passos; do
  printf '%s\n' "$chamadas" | grep -qx -- "$skill" || faltam="$faltam${faltam:+, }$skill"
done
[ -n "$faltam" ] || exit 0

jq -n --arg s "$faltam" '{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext:
  ("Aviso do plugin base (o comando não foi bloqueado): ele faz um passo que tem skill, e ela não foi chamada desde a criação da branch, ou não está entre as que o último resumo da conversa devolveu: " + $s + ". Chame a skill agora, compare o que ela pede com o que foi feito e corrija o que faltou antes de seguir.")}}'
exit 0
