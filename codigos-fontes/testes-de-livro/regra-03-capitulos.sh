#!/bin/sh
# Regra 3: todo capítulo e apêndice listado no _quarto.yml existe, e todo .qmd do projeto
# está listado (nenhum fica órfão).
# Uso: sh regra-03-capitulos.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
iniciar "${1:-.}" "${2:-}"

if [ ! -f "$pasta/_quarto.yml" ]; then
  falha "$pasta/_quarto.yml não existe"
  terminar
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
grep -oE '[A-Za-z0-9_./-]+\.qmd' "$pasta/_quarto.yml" | sort -u >"$tmp/listados"
textos_qmd | sed "s|^$pasta/||" | sort -u >"$tmp/existentes"

faltando=$(comm -23 "$tmp/listados" "$tmp/existentes")
orfaos=$(comm -13 "$tmp/listados" "$tmp/existentes")
if [ -z "$faltando" ]; then ok "todo arquivo listado no _quarto.yml existe"; else falha "listados no _quarto.yml e ausentes: $(echo "$faltando" | tr '\n' ' ')"; fi
if [ -z "$orfaos" ]; then ok "nenhum .qmd órfão"; else falha ".qmd fora do _quarto.yml: $(echo "$orfaos" | tr '\n' ' ')"; fi
terminar
