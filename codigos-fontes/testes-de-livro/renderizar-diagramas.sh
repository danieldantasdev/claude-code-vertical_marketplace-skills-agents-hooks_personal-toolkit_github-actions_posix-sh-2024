#!/bin/sh
# Mostra no navegador os diagramas Mermaid de documentacoes/diagramas/, renderizados com o mermaid.min.js do Quarto,
# sem enviar o texto a serviço externo. Serve para ver o desenho (setas, rótulos, caixas) e o erro de sintaxe antes do PR.
# Uso, a partir da raiz do repositório do livro: sh <clone-do-repositório-central>/codigos-fontes/testes-de-livro/renderizar-diagramas.sh [porta]
#   --preparar PASTA   só monta a página em PASTA e sai (usado pelo teste)
# A variável MERMAID_JS aponta para outro mermaid.min.js; sem ela, o script procura o do Quarto. Precisa do python3.

raiz=$(pwd)
diagramas=$raiz/documentacoes/diagramas
aqui=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pagina=$aqui/renderizar-diagramas.html
[ -d "$diagramas" ] || { echo "sem pasta de diagramas: $diagramas" >&2; exit 2; }

js=${MERMAID_JS:-}
if [ -z "$js" ] && command -v quarto >/dev/null 2>&1; then
  share=$(quarto --paths 2>/dev/null | sed -n 2p)
  [ -n "$share" ] && js=$share/formats/html/mermaid/mermaid.min.js
fi
[ -f "$js" ] || { echo "mermaid.min.js não encontrado: instale o Quarto ou defina MERMAID_JS" >&2; exit 2; }

montar() { # pasta
  mkdir -p "$1/d"
  cp "$js" "$1/mermaid.min.js"
  cp "$pagina" "$1/index.html"
  (cd "$diagramas" && find . -mindepth 2 -maxdepth 2 -name '*.md' | sed 's|^\./|d/|' | sort) >"$1/lista.txt"
  (cd "$diagramas" && find . -mindepth 2 -maxdepth 2 -name '*.md' | while IFS= read -r f; do mkdir -p "$1/d/$(dirname "$f")"; cp "$f" "$1/d/$f"; done)
}

if [ "${1:-}" = "--preparar" ]; then
  [ -n "${2:-}" ] || { echo "falta a pasta de --preparar" >&2; exit 2; }
  montar "$2"
  exit 0
fi

command -v python3 >/dev/null 2>&1 || { echo "python3 não encontrado" >&2; exit 2; }
porta=${1:-8765}
case "$porta" in
  '' | *[!0-9]*) echo "porta inválida: $porta" >&2; exit 2 ;;
esac
tmp=$(mktemp -d) || exit 2
trap 'rm -rf "$tmp"' EXIT
trap 'exit 1' INT TERM
montar "$tmp"
echo "Abra http://127.0.0.1:$porta/index.html (acrescente ?f=parte-do-nome para ver um só). Ctrl+C encerra."
cd "$tmp" && python3 -m http.server "$porta" --bind 127.0.0.1 >/dev/null
