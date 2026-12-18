#!/bin/sh
# Funções comuns das regras de arquitetura de livro. Uso: . "$(dirname -- "$0")/comum.sh"
# Cada regra recebe a raiz do repositório do livro e, opcionalmente, a pasta do projeto Quarto.

falhas=0
ok() { printf 'ok    %s\n' "$1"; }
falha() { printf 'FALHA %s\n' "$1"; falhas=$((falhas + 1)); }

# iniciar <raiz> [pasta]: entra na raiz do livro e define $pasta (padrão: codigos-fontes).
iniciar() {
  raiz=$(CDPATH='' cd -- "${1:-.}" 2>/dev/null && pwd) || { echo "Raiz do livro inválida: ${1:-.}" >&2; exit 2; }
  pasta=${2:-codigos-fontes}
  cd "$raiz" || exit 2
}

# terminar: sai com 1 se alguma verificação falhou.
terminar() {
  if [ "$falhas" -eq 0 ]; then exit 0; fi
  exit 1
}

# arquivos_do_livro: os arquivos versionados; sem git, todos os arquivos da raiz.
arquivos_do_livro() {
  if git rev-parse --git-dir >/dev/null 2>&1; then
    git ls-files
  else
    find . -type f -not -path './.git/*' | sed 's|^\./||'
  fi
}

# textos_qmd: os .qmd do projeto Quarto (sem a saída gerada nem os parciais que começam com _).
textos_qmd() {
  find "$pasta" -name '*.qmd' -not -path '*/_book/*' -not -path '*/.quarto/*' -not -name '_*' | sort
}

# sem_codigo <arquivo>: o texto do .qmd sem blocos de código e sem código em linha.
sem_codigo() {
  awk '/^```/ { dentro = !dentro; next } !dentro { gsub(/`[^`]*`/, ""); print }' "$1"
}
