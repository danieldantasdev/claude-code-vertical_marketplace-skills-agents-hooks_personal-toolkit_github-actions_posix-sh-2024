#!/bin/sh
# Regra 6: toda imagem dos textos existe e tem descrição em texto (fig-alt), e toda figura
# citada com @fig-... foi definida com {#fig-...}.
# Uso: sh regra-06-figuras.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
iniciar "${1:-.}" "${2:-}"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sem_arquivo=""
sem_alt=""
: >"$tmp/definidas"
: >"$tmp/citadas"
for arquivo in $(textos_qmd); do
  sem_codigo "$arquivo" >"$tmp/texto"
  grep -E '^!\[.*\]\([^)]+\)' "$tmp/texto" | while IFS= read -r linha; do
    caminho=$(printf '%s' "$linha" | sed -E 's/^!\[.*\]\(([^)[:space:]]+)[^)]*\).*/\1/')
    case "$caminho" in http://* | https://*) ;; *) [ -f "$(dirname -- "$arquivo")/$caminho" ] || echo "arquivo $arquivo: $caminho" >>"$tmp/sem_arquivo" ;; esac
    printf '%s' "$linha" | grep -qE 'fig-alt="[^"]+"' || echo "$arquivo: $caminho" >>"$tmp/sem_alt"
  done
  grep -oE '\{#fig-[A-Za-z0-9_-]+' "$tmp/texto" | sed 's/^{#//' >>"$tmp/definidas" || true
  grep -oE '(^|[^A-Za-z0-9_])@fig-[A-Za-z0-9_-]+' "$tmp/texto" | sed -E 's/^[^@]*@//; s/-+$//' >>"$tmp/citadas" || true
done
sort -u "$tmp/definidas" -o "$tmp/definidas"
sort -u "$tmp/citadas" -o "$tmp/citadas"
sem_definicao=$(comm -13 "$tmp/definidas" "$tmp/citadas")
sem_arquivo=$(cat "$tmp/sem_arquivo" 2>/dev/null || true)
sem_alt=$(cat "$tmp/sem_alt" 2>/dev/null || true)
if [ -z "$sem_arquivo" ]; then ok "toda imagem citada existe"; else falha "imagens que não existem: $(echo "$sem_arquivo" | tr '\n' ';')"; fi
if [ -z "$sem_alt" ]; then ok "toda imagem tem fig-alt"; else falha "imagens sem fig-alt: $(echo "$sem_alt" | tr '\n' ';')"; fi
if [ -z "$sem_definicao" ]; then ok "toda figura citada foi definida"; else falha "figuras citadas e não definidas: $(echo "$sem_definicao" | tr '\n' ' ')"; fi
terminar
