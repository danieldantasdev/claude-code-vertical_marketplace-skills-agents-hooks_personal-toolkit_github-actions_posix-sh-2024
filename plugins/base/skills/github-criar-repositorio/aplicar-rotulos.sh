#!/bin/sh
# Aplica o conjunto padrão de rótulos (em português, em rotulos.tsv) a um repositório e remove
# os demais rótulos que não estão em uso, como os padrões do GitHub em inglês. Rótulo fora do
# padrão que já marca alguma issue ou PR é mantido, com aviso, para não perder informação.
# Uso: aplicar-rotulos.sh dono/repositorio
# POSIX sh. Requer gh autenticado.

set -eu

[ $# -eq 1 ] || { printf 'uso: %s dono/repositorio\n' "$0" >&2; exit 1; }
repo=$1
base_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
tabela="$base_dir/rotulos.tsv"
tab=$(printf '\t')

while IFS="$tab" read -r nome cor descricao; do
  [ -n "$nome" ] || continue
  gh label create "$nome" --repo "$repo" --color "$cor" --description "$descricao" --force >/dev/null
  printf 'rótulo: %s\n' "$nome"
done <"$tabela"

gh label list --repo "$repo" --limit 500 --json name --jq '.[].name' | while IFS= read -r existente; do
  if cut -f1 "$tabela" | grep -Fxq -- "$existente"; then
    continue
  fi
  usos=$(gh issue list --repo "$repo" --state all --label "$existente" --limit 1 --json number --jq length)
  usos_pr=$(gh pr list --repo "$repo" --state all --label "$existente" --limit 1 --json number --jq length)
  if [ "$usos" -eq 0 ] && [ "$usos_pr" -eq 0 ]; then
    gh label delete "$existente" --repo "$repo" --yes >/dev/null
    printf 'removido: %s\n' "$existente"
  else
    printf 'aviso: mantido "%s", fora do padrão mas em uso\n' "$existente" >&2
  fi
done
exit 0
