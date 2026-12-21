#!/bin/sh
# Roda as conferências de texto do livro: todo conferir-*.sh da pasta conferir/ deste repositório. Cada conferência roda
# com a raiz do livro como pasta de trabalho e sem argumento, porque lê os arquivos e as listas do livro por caminho
# relativo (codigos-fontes/scripts/*.txt, documentacoes/glossario.md e assim por diante). Todas rodam, mesmo que uma
# falhe, e o status é 1 se alguma falhou. É o mesmo caminho do CI (modelo-testes-livro.yml) e da máquina local.
# Uso: sh executar-conferencias.sh <raiz-do-livro>
# Na máquina local: sh <clone-do-repositório-central>/codigos-fontes/testes-de-livro/executar-conferencias.sh .
set -eu
aqui=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
raiz=$(CDPATH='' cd -- "${1:-.}" 2>/dev/null && pwd) || { printf 'Raiz do livro inválida: %s\n' "${1:-.}" >&2; exit 2; }
cd "$raiz"
reprovadas=0
rodou=0
for conferencia in "$aqui"/conferir/conferir-*.sh; do
  [ -f "$conferencia" ] || continue
  rodou=1
  printf '== %s\n' "$(basename "$conferencia")"
  sh "$conferencia" || reprovadas=$((reprovadas + 1))
done
if [ "$rodou" -eq 0 ]; then
  printf 'Nenhuma conferência em %s/conferir\n' "$aqui" >&2
  exit 2
fi
if [ "$reprovadas" -gt 0 ]; then
  printf 'Conferências: %s reprovada(s)\n' "$reprovadas"
  exit 1
fi
echo "Conferências: todas passaram"
