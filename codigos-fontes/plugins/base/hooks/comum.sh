# Funções comuns dos hooks (POSIX sh). Incluir com: . "$(dirname -- "$0")/comum.sh"
# Os hooks falham abertos: sem jq ou com entrada inesperada, saem com 0 e não bloqueiam nada.
# shellcheck disable=SC2034 # COMANDO, COMANDO_SEM_HEREDOC e DIRETORIO são lidos pelos scripts que incluem este arquivo

ler_entrada() {
  ENTRADA=$(cat)
  command -v jq >/dev/null 2>&1 || exit 0
  COMANDO=$(printf '%s' "$ENTRADA" | jq -r '.tool_input.command // empty' 2>/dev/null) || exit 0
  DIRETORIO=$(printf '%s' "$ENTRADA" | jq -r '.cwd // empty' 2>/dev/null) || DIRETORIO=""
  [ -n "$COMANDO" ] || exit 0
  tirar_corpos_de_heredoc
}

# COMANDO_SEM_HEREDOC: o comando sem o corpo dos heredocs que escrevem texto (por exemplo
# "cat > arquivo <<EOF"), para que um texto que só cita git ou gh não pareça uma chamada.
# Só sai o corpo cuja marca de fim aparece mais adiante, numa linha só com ela; heredoc aberto
# sem fechar, "<<" dentro de aspas e heredoc lido por um shell (sh, bash, zsh, eval, source),
# cujo corpo é executado, ficam como estão. Falhando o awk, vale o comando inteiro.
tirar_corpos_de_heredoc() {
  COMANDO_SEM_HEREDOC=$(printf '%s\n' "$COMANDO" | awk '
    { linha[NR] = $0 }
    END {
      i = 1
      while (i <= NR) {
        print linha[i]
        marca = ""
        if (match(linha[i], /<<-?[ \t]*["'"'"']?[A-Za-z_][A-Za-z0-9_.-]*/) && substr(linha[i], RSTART - 1, 1) != "<" &&
            linha[i] !~ /(^|[^A-Za-z0-9_])(sh|bash|zsh|dash|ksh|eval|source)([^A-Za-z0-9_]|$)/) {
          marca = substr(linha[i], RSTART, RLENGTH)
          sub(/^<<-?[ \t]*["'"'"']?/, "", marca)
        }
        fim = 0
        if (marca != "") {
          for (j = i + 1; j <= NR; j++) {
            corpo = linha[j]; sub(/^\t+/, "", corpo)
            if (corpo == marca) { fim = j; break }
          }
        }
        if (fim) i = fim + 1; else i++
      }
    }') || COMANDO_SEM_HEREDOC=$COMANDO
  [ -n "$COMANDO_SEM_HEREDOC" ] || COMANDO_SEM_HEREDOC=$COMANDO
}

# Verdadeiro se o texto inteiro do comando contém o padrão (regex estendida, sem diferenciar
# maiúsculas). Serve para o que pode estar dentro de um heredoc, como a mensagem de um commit.
comando_contem() {
  printf '%s\n' "$COMANDO" | grep -Eiq -- "$1"
}

# Verdadeiro se o comando, sem o corpo dos heredocs de texto, contém o padrão. Serve para
# reconhecer a chamada (git commit, git push, gh pr create) e as opções dela.
chamada_contem() {
  printf '%s\n' "$COMANDO_SEM_HEREDOC" | grep -Eiq -- "$1"
}

eh_git_commit() { chamada_contem 'git([[:space:]]+[^[:space:]]+)*[[:space:]]+commit'; }
eh_git_push() { chamada_contem 'git([[:space:]]+[^[:space:]]+)*[[:space:]]+push'; }

# Bloqueia a chamada: a mensagem vai para o Claude pelo stderr, e o código 2 impede o comando.
bloquear() {
  printf 'Bloqueado pelo plugin base: %s\n' "$1" >&2
  exit 2
}
