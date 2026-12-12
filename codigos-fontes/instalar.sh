#!/bin/sh
# Instala o repositório central nesta máquina:
#   1. liga ~/.claude/CLAUDE.md ao codigos-fontes/claude-md/CLAUDE.md deste clone (com backup se já existir um arquivo);
#   2. ativa os hooks do git deste clone (.githooks: proteção local da main);
#   3. registra o marketplace e instala o plugin base no escopo do usuário.
# Rodar de dentro do clone: sh codigos-fontes/instalar.sh

set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/.." && pwd)
origem="$raiz/codigos-fontes/claude-md/CLAUDE.md"
destino="$HOME/.claude/CLAUDE.md"
repo="danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024"

mkdir -p "$HOME/.claude"

if [ -L "$destino" ] && [ "$(readlink "$destino")" = "$origem" ]; then
  printf 'CLAUDE.md global já aponta para este clone.\n'
else
  if [ -e "$destino" ] || [ -L "$destino" ]; then
    backup="$destino.backup-$(date +%Y%m%d%H%M%S)"
    mv "$destino" "$backup"
    printf 'CLAUDE.md global anterior guardado em %s\n' "$backup"
  fi
  ln -s "$origem" "$destino"
  printf 'CLAUDE.md global ligado a %s\n' "$origem"
fi

git -C "$raiz" config core.hooksPath .githooks
printf 'Hooks do git ativados neste clone (.githooks: proteção local da main).\n'

if command -v claude >/dev/null 2>&1; then
  claude plugin marketplace add "$repo" || printf 'aviso: o marketplace pode já estar registrado\n' >&2
  claude plugin install base@danieldantasdev || printf 'aviso: não consegui instalar o plugin base\n' >&2
else
  printf 'aviso: comando claude não encontrado; registre o marketplace depois com:\n  claude plugin marketplace add %s\n  claude plugin install base@danieldantasdev\n' "$repo" >&2
fi

printf 'Pronto.\n'
