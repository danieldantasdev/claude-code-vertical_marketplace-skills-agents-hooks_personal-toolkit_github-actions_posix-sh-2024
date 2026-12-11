#!/bin/sh
# Aplica o conjunto padrão de rótulos (em português) a um repositório e remove os rótulos
# padrão do GitHub em inglês. Uso: aplicar-rotulos.sh dono/repositorio
# POSIX sh. Requer gh autenticado.

set -eu

[ $# -eq 1 ] || { printf 'uso: %s dono/repositorio\n' "$0" >&2; exit 1; }
repo=$1
base_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
tab=$(printf '\t')

while IFS="$tab" read -r nome cor descricao; do
  [ -n "$nome" ] || continue
  gh label create "$nome" --repo "$repo" --color "$cor" --description "$descricao" --force >/dev/null
  printf 'rótulo: %s\n' "$nome"
done <"$base_dir/rotulos.tsv"

for padrao in bug documentation duplicate enhancement 'good first issue' 'help wanted' invalid question wontfix; do
  gh label delete "$padrao" --repo "$repo" --yes >/dev/null 2>&1 && printf 'removido: %s\n' "$padrao"
done
exit 0
