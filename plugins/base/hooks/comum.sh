# Funções comuns dos hooks (POSIX sh). Incluir com: . "$(dirname -- "$0")/comum.sh"
# Os hooks falham abertos: sem jq ou com entrada inesperada, saem com 0 e não bloqueiam nada.
# shellcheck disable=SC2034 # COMANDO e DIRETORIO são lidos pelos scripts que incluem este arquivo

ler_entrada() {
  ENTRADA=$(cat)
  command -v jq >/dev/null 2>&1 || exit 0
  COMANDO=$(printf '%s' "$ENTRADA" | jq -r '.tool_input.command // empty' 2>/dev/null) || exit 0
  DIRETORIO=$(printf '%s' "$ENTRADA" | jq -r '.cwd // empty' 2>/dev/null) || DIRETORIO=""
  [ -n "$COMANDO" ] || exit 0
}

# Verdadeiro se o comando contém o padrão (regex estendida, sem diferenciar maiúsculas).
comando_contem() {
  printf '%s\n' "$COMANDO" | grep -Eiq -- "$1"
}

eh_git_commit() { comando_contem 'git([[:space:]]+[^[:space:]]+)*[[:space:]]+commit'; }
eh_git_push() { comando_contem 'git([[:space:]]+[^[:space:]]+)*[[:space:]]+push'; }

# Bloqueia a chamada: a mensagem vai para o Claude pelo stderr, e o código 2 impede o comando.
bloquear() {
  printf 'Bloqueado pelo plugin base: %s\n' "$1" >&2
  exit 2
}
