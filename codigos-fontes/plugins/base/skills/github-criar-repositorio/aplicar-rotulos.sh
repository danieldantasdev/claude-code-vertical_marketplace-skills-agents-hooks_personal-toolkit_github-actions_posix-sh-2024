#!/bin/sh
# Aplica os rótulos padrão (em português) a um repositório: os comuns (rotulos/comum.tsv) e os de
# área de cada conjunto pedido (rotulos/<conjunto>.tsv). Remove os demais rótulos que não estão em
# uso, como os padrões do GitHub em inglês; rótulo fora do padrão que já marca alguma issue ou PR é
# mantido, com aviso.
# Uso: aplicar-rotulos.sh [--manter-extras] dono/repositorio [conjunto...]
#   --manter-extras: só cria os rótulos padrão que faltam; não altera nem remove os que existem
#   conjuntos: backend/dotnet, frontend/node, livro/quarto, sem-tipo (repositório só com o comum), repositorio-central (sem conjunto, só os comuns)
# POSIX sh. Requer gh autenticado.

set -eu

manter_extras=0
[ "${1-}" = --manter-extras ] && { manter_extras=1; shift; }
[ $# -ge 1 ] || { printf 'uso: %s [--manter-extras] dono/repositorio [conjunto...]\n' "$0" >&2; exit 1; }
repo=$1; shift
base_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pasta="$base_dir/rotulos"
tab=$(printf '\t')
padrao=$(mktemp)
trap 'rm -f "$padrao"' EXIT

cat "$pasta/comum.tsv" >"$padrao"
for conjunto in "$@"; do
  [ -f "$pasta/$conjunto.tsv" ] || { printf 'erro: conjunto desconhecido: %s\n' "$conjunto" >&2; exit 1; }
  cat "$pasta/$conjunto.tsv" >>"$padrao"
done

ja_tem=""
if [ "$manter_extras" -eq 1 ]; then
  ja_tem=$(gh label list --repo "$repo" --limit 500 --json name --jq '.[].name') || { printf 'erro: não consegui ler os rótulos\n' >&2; exit 1; }
fi

while IFS="$tab" read -r nome cor descricao; do
  [ -n "$nome" ] || continue
  if [ "$manter_extras" -eq 1 ] && printf '%s\n' "$ja_tem" | grep -Fxq -- "$nome"; then continue; fi
  gh label create "$nome" --repo "$repo" --color "$cor" --description "$descricao" --force >/dev/null
  printf 'rótulo: %s\n' "$nome"
done <"$padrao"

[ "$manter_extras" -eq 0 ] || exit 0

gh label list --repo "$repo" --limit 500 --json name --jq '.[].name' | while IFS= read -r existente; do
  if cut -f1 "$padrao" | grep -Fxq -- "$existente"; then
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
