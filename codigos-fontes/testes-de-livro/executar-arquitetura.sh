#!/bin/sh
# Roda as regras de arquitetura de um livro (regra-*.sh desta pasta). A regra 7 é opcional e só roda com
# REGRAS_OPCIONAIS=1; a regra 9 também, e só roda com REGRA_CAPA=1 (a entrada regra-capa do modelo).
# Uso: sh executar-arquitetura.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
aqui=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
reprovadas=0
for regra in "$aqui"/regra-*.sh; do
  printf '== %s\n' "$(basename "$regra" .sh)"
  sh "$regra" "${1:-.}" "${2:-}" || reprovadas=$((reprovadas + 1))
done
if [ "$reprovadas" -gt 0 ]; then
  printf 'Arquitetura: %s regra(s) reprovada(s)\n' "$reprovadas"
  exit 1
fi
echo "Arquitetura: todas as regras passaram"
