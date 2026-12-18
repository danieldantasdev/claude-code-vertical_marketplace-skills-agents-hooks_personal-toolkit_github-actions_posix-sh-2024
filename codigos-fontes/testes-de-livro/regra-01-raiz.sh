#!/bin/sh
# Regra 1: na raiz do livro só ficam codigos-fontes/, documentacoes/, testes/, os .md em
# maiúsculas, a licença e os arquivos e pastas que começam com ponto.
# Uso: sh regra-01-raiz.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
iniciar "${1:-.}" "${2:-}"

restantes=$(arquivos_do_livro | cut -d/ -f1 | sort -u | grep -Ev '^(\.[^.].*|[A-Z_]+\.md|LICENSE|codigos-fontes|documentacoes|testes)$' || true)
if [ -z "$restantes" ]; then
  ok "raiz organizada"
else
  falha "itens fora do padrão na raiz: $(echo "$restantes" | tr '\n' ' ')"
fi
terminar
