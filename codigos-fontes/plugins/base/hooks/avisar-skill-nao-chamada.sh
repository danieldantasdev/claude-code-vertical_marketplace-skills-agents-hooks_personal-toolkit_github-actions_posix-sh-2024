#!/bin/sh
# Avisa, sem bloquear, quando o commit, a criação do PR ou o merge roda sem a skill do passo ter
# sido chamada na conversa. Só conta a chamada feita depois da criação da última branch e do
# último resumo automático, que tira da conversa o texto da skill. A branch criada em outro
# repositório não conta: o resultado do comando guarda a mesma branch da conversa (gitBranch).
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

# Uma linha por evento: a skill chamada, "inicio" (resumo), "cria" (comando que cria branch) e
# "fim" (resultado de um comando), os dois últimos com o id e a branch da conversa
chamadas=$(grep -E '"name": ?"(Skill|Bash)"|"tool_result"|"compact_boundary"|<command-name>' "$conversa" |
  jq -Rr --arg atual "$atual" '
    def sem_texto: gsub("\\\\\n"; " ") | gsub("<<-?[ \t]*[\"\u0027]?(?<m>[A-Za-z_][A-Za-z0-9_.-]*)[^\n]*\n(?:[^\n]*\n)*?[ \t]*\\k<m>(?=\n|$)"; "");
    def cria_branch: sem_texto | test("(^|[;&|(\n])[ \t]*((then|do|else|env|sudo|[A-Za-z_][A-Za-z0-9_]*=[^ \t\n]*)[ \t]+)*(" +
      "git([ \t]+-C[ \t]+([^ \t\"\u0027]|\"[^\"]*\"|\u0027[^\u0027]*\u0027)+)?[ \t]+" +
        "(switch[^\n;&|]*[ \t](-[a-zA-Z]*[cC]|--create|--force-create)|checkout[^\n;&|]*[ \t]-[a-zA-Z]*[bB]|worktree[ \t]+add[^\n;&|]*[ \t]-[bB])" +
      "|gh[ \t]+issue[ \t]+develop[ \t][^\n;&|]*(--checkout|[ \t]-c))([ \t=\n]|$)");
    fromjson? | objects | (.gitBranch // "") as $branch |
    if .subtype? == "compact_boundary" then "inicio"
    elif .type == "assistant" then
      .message.content[]? | objects | select(.type == "tool_use" and .id != $atual) |
      if .name == "Skill" then .input.skill // empty
      elif .name == "Bash" and ((.input.command // "") | cria_branch) then
        # o worktree novo não muda a branch da conversa
        "cria\t\(.id)\t\(if .input.command | test("worktree[ \t]+add") then "" else $branch end)"
      else empty end
    elif .type == "user" then
      .message.content | if type == "array" then .[] | objects else {text: .} end |
      if .type? == "tool_result" then "fim\t\(.tool_use_id)\t\($branch)"
      else .text? // empty | strings | select(startswith("<command-")) |
        capture("<command-name>/?(?<v>[^<]+)</command-name>") | .v
      end
    else empty end' 2>/dev/null) || exit 0
# A criação cujo resultado tem a mesma branch do comando não aconteceu neste repositório
chamadas=$(printf '%s\n' "$chamadas" | awk -F '\t' '
  $1 == "cria" { linha[++n] = "inicio"; onde[$2] = n; antes[$2] = $3; next }
  $1 == "fim" { if (antes[$2] != "" && antes[$2] == $3) linha[onde[$2]] = ""; next }
  { linha[++n] = $0 }
  END { for (i = 1; i <= n; i++) { if (linha[i] == "inicio") m = 0; else if (linha[i] != "") skill[++m] = linha[i] }
        for (i = 1; i <= m; i++) print skill[i] }')

faltam=""
for skill in $passos; do
  printf '%s\n' "$chamadas" | grep -Eqx -- "(base:)?$skill" || faltam="$faltam${faltam:+, }$skill"
done
[ -n "$faltam" ] || exit 0

jq -n --arg s "$faltam" '{hookSpecificOutput: {hookEventName: "PreToolUse", additionalContext:
  ("Aviso do plugin base (o comando não foi bloqueado): ele faz um passo que tem skill, e ela não foi chamada desde a criação da branch ou o último resumo da conversa: " + $s + ". Chame a skill agora, compare o que ela pede com o que foi feito e corrija o que faltou antes de seguir.")}}'
exit 0
