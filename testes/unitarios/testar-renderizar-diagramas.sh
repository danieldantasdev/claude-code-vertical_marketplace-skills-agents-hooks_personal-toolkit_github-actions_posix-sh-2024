#!/bin/sh
# Testa codigos-fontes/testes-de-livro/renderizar-diagramas.sh com uma pasta de diagramas de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-renderizar-diagramas.sh
# shellcheck disable=SC2015,SC2016,SC2319 # "A && B || C" do fecho, crases em aspas simples e o $? da linha seguinte a um teste são de propósito, como no teste do livro

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/renderizar-diagramas.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0

verificar() { # descrição, status esperado, status obtido
  if [ "$2" = "$3" ]; then printf 'ok: %s\n' "$1"; else printf 'FALHOU: %s (esperado %s, obtido %s)\n' "$1" "$2" "$3"; falhas=$((falhas + 1)); fi
}

# Repositório de exemplo: dois diagramas, a página e um mermaid.min.js de mentira.
mkdir -p "$tmp/r/documentacoes/diagramas/contexto" "$tmp/r/documentacoes/diagramas/estados" "$tmp/r/codigos-fontes/scripts"
printf '# A\n\n```mermaid\nflowchart TD\n  a --> b\n```\n' >"$tmp/r/documentacoes/diagramas/contexto/a.md"
printf '# B\n\n```mermaid\nflowchart TD\n  b --> c\n```\n' >"$tmp/r/documentacoes/diagramas/estados/b.md"
printf '# Índice\n' >"$tmp/r/documentacoes/diagramas/README.md"
printf '// falso\n' >"$tmp/falso.js"

(cd "$tmp/r" && MERMAID_JS="$tmp/falso.js" sh "$script" --preparar "$tmp/saida")
verificar "monta a página e sai com 0" 0 $?
[ -f "$tmp/saida/index.html" ] && [ -f "$tmp/saida/mermaid.min.js" ]
verificar "copia a página e o mermaid.min.js" 0 $?
n=$(wc -l <"$tmp/saida/lista.txt" | tr -d ' ')
verificar "lista só os arquivos de diagrama, sem o README" 2 "$n"
grep -qx 'd/contexto/a.md' "$tmp/saida/lista.txt" && [ -f "$tmp/saida/d/contexto/a.md" ]
verificar "copia o diagrama para a pasta d/" 0 $?

(cd "$tmp/r" && MERMAID_JS="$tmp/nao-existe.js" sh "$script" --preparar "$tmp/saida2" 2>/dev/null)
verificar "sem mermaid.min.js, sai com 2" 2 $?

(cd "$tmp/r" && MERMAID_JS="$tmp/falso.js" sh "$script" --preparar 2>/dev/null)
verificar "--preparar sem pasta sai com 2" 2 $?
[ ! -e /d ]
verificar "--preparar sem pasta não cria nada na raiz do sistema" 0 $?

(cd "$tmp/r" && MERMAID_JS="$tmp/falso.js" sh "$script" porta-errada 2>/dev/null)
verificar "porta que não é número sai com 2" 2 $?

cmp -s "$tmp/r/documentacoes/diagramas/contexto/a.md" "$tmp/saida/d/contexto/a.md"
verificar "a cópia do diagrama é igual ao original" 0 $?

mkdir "$tmp/com espaco" && cp -R "$tmp/r/." "$tmp/com espaco/"
(cd "$tmp/com espaco" && MERMAID_JS="$tmp/falso.js" sh "$script" --preparar "$tmp/saida4")
verificar "funciona numa pasta com espaço no nome" 0 $?

# Entrada vazia: pasta sem a pasta de diagramas.
mkdir "$tmp/vazio"
(cd "$tmp/vazio" && MERMAID_JS="$tmp/falso.js" sh "$script" --preparar "$tmp/saida3" 2>/dev/null)
verificar "sem pasta de diagramas, sai com 2" 2 $?

if [ "$falhas" -eq 0 ]; then echo "todos os testes passaram"; else echo "$falhas teste(s) falharam"; exit 1; fi
