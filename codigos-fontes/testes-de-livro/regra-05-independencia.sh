#!/bin/sh
# Regra 5: um exemplo de <pasta>/codigo/ não referencia outro (todo ProjectReference fica
# dentro da pasta do próprio exemplo), e o código dos testes não depende dos capítulos nem
# referencia os exemplos por projeto (os testes copiam o exemplo e rodam o dotnet).
# Uso: sh regra-05-independencia.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
iniciar "${1:-.}" "${2:-}"

fora=""
if [ -d "$pasta/codigo" ]; then
  for exemplo in "$pasta"/codigo/*/; do
    [ -d "$exemplo" ] || continue
    base=$(CDPATH='' cd -- "$exemplo" && pwd)
    find "$exemplo" -name '*.csproj' -not -path '*/bin/*' -not -path '*/obj/*' | while IFS= read -r projeto; do
      grep -oE 'ProjectReference[[:space:]]+Include="[^"]+"' "$projeto" | sed -E 's/^[^"]*"//; s/"$//; s|\\|/|g' | while IFS= read -r caminho; do
        alvo=$(CDPATH='' cd -- "$(dirname -- "$projeto")/$(dirname -- "$caminho")" 2>/dev/null && pwd) || alvo=""
        case "$alvo/" in
          "$base"/*) ;;
          *) echo "$projeto -> $caminho" ;;
        esac
      done
    done
  done >"${TMPDIR:-/tmp}/regra05.$$" || true
  fora=$(cat "${TMPDIR:-/tmp}/regra05.$$" 2>/dev/null || true)
  rm -f "${TMPDIR:-/tmp}/regra05.$$"
fi
if [ -z "$fora" ]; then ok "nenhum exemplo referencia projeto de fora da própria pasta"; else falha "referência para fora da pasta do exemplo: $(echo "$fora" | tr '\n' ';')"; fi

dependem=""
if [ -d testes ]; then
  dependem=$(find testes -type f \( -name '*.cs' -o -name '*.csproj' \) -not -path '*/bin/*' -not -path '*/obj/*' -exec grep -lE 'capitulos/|\.qmd|ProjectReference[^>]*codigo' {} + 2>/dev/null || true)
fi
if [ -z "$dependem" ]; then ok "os testes não dependem dos capítulos nem referenciam exemplos por projeto"; else falha "testes que dependem dos capítulos ou de projetos de exemplo: $(echo "$dependem" | tr '\n' ' ')"; fi
terminar
