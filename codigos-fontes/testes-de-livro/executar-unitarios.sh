#!/bin/sh
# Roda os testes unitários do livro: todo testar*.sh em testes/unitarios/. Sem nenhum, avisa e passa.
# Uso: sh executar-unitarios.sh <raiz-do-livro>
set -eu
raiz=$(CDPATH='' cd -- "${1:-.}" && pwd)
cd "$raiz"
lista=$(find testes/unitarios -name 'testar*.sh' 2>/dev/null | sort || true)
if [ -z "$lista" ]; then
  echo "Sem testes unitários em testes/unitarios/"
  exit 0
fi
reprovados=0
for teste in $lista; do
  printf '== %s\n' "$teste"
  sh "$teste" || reprovados=$((reprovados + 1))
done
if [ "$reprovados" -gt 0 ]; then
  printf 'Unitários: %s teste(s) reprovado(s)\n' "$reprovados"
  exit 1
fi
echo "Unitários: todos passaram"
