#!/bin/sh
# Roda os três tipos de teste de um livro: unitários, de integração e de arquitetura. É o mesmo
# caminho do CI (modelo-testes-livro.yml) e da máquina local.
# Uso: sh executar-todos.sh <raiz-do-livro> [pasta-do-quarto]
# Na máquina local: sh <clone-do-repositório-central>/codigos-fontes/testes-de-livro/executar-todos.sh .
set -eu
aqui=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
reprovados=0
sh "$aqui/executar-unitarios.sh" "${1:-.}" || reprovados=$((reprovados + 1))
sh "$aqui/executar-integracoes.sh" "${1:-.}" || reprovados=$((reprovados + 1))
sh "$aqui/executar-arquitetura.sh" "${1:-.}" "${2:-}" || reprovados=$((reprovados + 1))
if [ "$reprovados" -gt 0 ]; then
  printf 'Testes do livro: %s tipo(s) reprovado(s)\n' "$reprovados"
  exit 1
fi
echo "Testes do livro: os três tipos passaram"
