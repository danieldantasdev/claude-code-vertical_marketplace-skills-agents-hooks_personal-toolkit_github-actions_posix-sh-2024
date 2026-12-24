#!/bin/sh
# Confere o formato das specs de documentacoes/especificacoes/ (skill github-criar-spec): o cabeçalho
# (issue-mãe com link, situação e "Descreve:"), as seções obrigatórias e, na spec "em vigor", se
# cada caminho de "Descreve" ainda existe. Na spec "em andamento", o caminho pode ainda não ter nascido.
# Não confere se o texto continua verdadeiro: isso é da revisão.
# Uso: conferir-specs.sh [PASTA_DO_REPOSITORIO]
# Saída: uma linha "ARQUIVO: problema" por achado. Código 0 sem achado, 1 com achado, 2 em erro de uso.
set -eu

raiz=${1:-.}
[ -d "$raiz" ] || { echo "conferir-specs: pasta não encontrada: $raiz" >&2; exit 2; }
pasta=$raiz/documentacoes/especificacoes
[ -d "$pasta" ] || exit 0

achados=0
achado() { printf '%s: %s\n' "$1" "$2"; achados=$((achados + 1)); }

for spec in "$pasta"/*.md; do
  [ -f "$spec" ] || continue
  [ -r "$spec" ] || { echo "conferir-specs: não foi possível ler $spec" >&2; exit 2; }
  nome=documentacoes/especificacoes/${spec##*/}
  # o cabeçalho vai até a primeira seção
  cabecalho=$(sed '/^## /,$d' "$spec")

  # o número do texto e o do link são o mesmo
  printf '%s\n' "$cabecalho" | grep -q '^- \*\*Issue-mãe:\*\* \[#\([0-9][0-9]*\)\](https://github\.com/[^/]*/[^/]*/issues/\1)$' ||
    achado "$nome" "falta a linha \"- **Issue-mãe:** [#N](link da issue N)\" no cabeçalho"

  situacao=$(printf '%s\n' "$cabecalho" | sed -n 's/^- \*\*Situação:\*\* //p')
  case $situacao in
    "em andamento" | "em vigor") ;;
    *) achado "$nome" "a situação é \"em andamento\" ou \"em vigor\", e veio \"$situacao\"" ;;
  esac

  # um item por linha; cada um é só um caminho entre crases
  itens=$(printf '%s\n' "$cabecalho" | sed -n 's/^- \*\*Descreve:\*\* //p' | tr ',' '\n' | sed 's/^ *//; s/ *$//')
  [ -n "$itens" ] || achado "$nome" "falta a linha \"- **Descreve:**\" com os caminhos"
  while IFS= read -r item; do
    [ -n "$itens" ] || break
    # shellcheck disable=SC2016 # as crases são o texto procurado, não expansão
    caminho=$(printf '%s\n' "$item" | sed -n 's/^`\([^`][^`]*\)`$/\1/p')
    if [ -z "$caminho" ]; then
      achado "$nome" "em \"Descreve\", cada item é só um caminho entre crases, e veio: $item"
    elif [ "$situacao" = "em vigor" ] && [ ! -e "$raiz/$caminho" ]; then
      achado "$nome" "está em vigor e descreve um caminho que não existe: $caminho"
    fi
  done <<FIM
$itens
FIM

  for secao in "Problema" "Solução" "Histórias de uso" "Decisões" "Testes" "Fora do escopo"; do
    grep -qxF "## $secao" "$spec" || achado "$nome" "falta a seção \"## $secao\""
  done
done

[ "$achados" -eq 0 ]
