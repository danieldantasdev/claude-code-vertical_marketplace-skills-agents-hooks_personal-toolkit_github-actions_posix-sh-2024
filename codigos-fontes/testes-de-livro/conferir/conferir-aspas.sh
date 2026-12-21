#!/bin/sh
# Procura nos capítulos, nos apêndices e no prefácio as aspas que a regra do PADROES.md não permite em prosa.
# Uso: conferir-aspas.sh [pasta] [capítulos-com-aviso] [mínimo-de-palavras]
# Dois achados:
#  - citação literal: trecho entre aspas ("..." ou “...”) com o mínimo de palavras (padrão 4), seguido da chave
#    de citação [@chave], salvo o título de obra ou de página (metade ou mais das palavras de três letras ou mais
#    com inicial maiúscula); o capítulo pode ter uma, e a segunda e as seguintes são achado;
#  - tradução entre aspas: trecho entre aspas dentro de parênteses logo depois de um termo em itálico,
#    como *termo* ("tradução"); é achado sempre, porque a tradução vai sem aspas.
# Só conta prosa: fora de bloco de código, de código em linha, de tabela, de título e das seções
# Exemplos, Exercícios e Gabarito, onde a regra permite aspas em frase discutida.
# Sem a pasta como argumento, lê os capítulos, os apêndices e o prefácio (index.qmd).
# Limites: a citação que atravessa duas linhas não é vista, e tradução entre aspas sem itálico antes dela não é acusada.
# Achado em capítulo falha (status 1), salvo o da lista "com aviso", que só avisa.

pasta=$1
avisos=${2:-codigos-fontes/scripts/capitulos-com-aviso.txt}
minimo=${3:-4}

status=0
# Sem a pasta como argumento, lê os capítulos, os apêndices e o prefácio (index.qmd).
if [ -n "$pasta" ]; then
  set -- "$pasta"/*.qmd
else
  [ -d codigos-fontes/apendices ] && [ -f codigos-fontes/index.qmd ] || { echo "apêndices ou prefácio não encontrados em codigos-fontes/" >&2; exit 2; }
  set -- codigos-fontes/capitulos/*.qmd codigos-fontes/apendices/*.qmd codigos-fontes/index.qmd
fi
lidos=0
for arquivo in "$@"; do
  [ -f "$arquivo" ] || continue
  lidos=$((lidos + 1))
  nome=$(basename "$arquivo")
  nivel=erro
  if [ -f "$avisos" ] && grep -qxF "$nome" "$avisos"; then nivel=aviso; fi
  achados=$(LC_ALL=C awk -v nome="$nome" -v nivel="$nivel" -v minimo="$minimo" '
    /^```/ { bloco = !bloco; next }
    bloco { next }
    /^## / { secao = ($0 ~ /^## (Exemplos|Exerc|Gabarito)/); next }
    /^#/ || /^\|/ || secao { next }
    {
      l = $0; gsub(/`[^`]*`/, "", l)
      gsub(/“/, "\"", l); gsub(/”/, "\"", l)
      n = split(l, partes, "\"")
      for (i = 2; i < n; i += 2) {
        palavras = split(partes[i], w, /[ \t]+/)
        if (partes[i - 1] ~ /\*[ ]*\([ ]*$/) {
          print nome ":" FNR ": tradução entre aspas \"" substr(partes[i], 1, 40) "\" [" nivel "]"
        } else if (palavras >= minimo && partes[i + 1] ~ /^[ ,.;:?!)]?[ ]?\[@/) {
          maiusculas = 0; longas = 0
          for (j = 1; j <= palavras; j++) if (length(w[j]) >= 3) { longas++; if (w[j] ~ /^[A-Z]/) maiusculas++ }
          if (longas > 0 && maiusculas * 2 >= longas) continue
          citacoes++
          if (citacoes > 1) print nome ":" FNR ": segunda citação literal \"" substr(partes[i], 1, 40) "\" [" nivel "]"
        }
      }
    }
  ' "$arquivo")
  if [ -n "$achados" ]; then
    echo "$achados"
    [ "$nivel" = erro ] && status=1
  fi
done
[ "$lidos" -gt 0 ] || { echo "nenhum arquivo .qmd encontrado" >&2; exit 2; }
exit $status
