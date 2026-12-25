#!/bin/sh
# Acusa o número de capítulo ou a letra de apêndice digitados à mão, no lugar da referência cruzada.
# Uso: conferir-referencias.sh [arquivo.qmd ...]
# Três achados, que falham (status 1):
#  - "capítulo 3", "Capítulos 1 e 2", "cap. 4" ou "apêndice B" em texto, título ou tabela, o número que segue uma referência na
#    mesma lista ("capítulos [-@sec-a] e 9") e o que fica na linha de baixo da palavra;
#  - referência a capítulo, apêndice, seção, tabela ou figura num título, porque os marcadores do PDF perdem o número;
#  - número fora de referência em célula de coluna de tabela chamada "Cap.", "Capítulo" ou "Capítulos".
# Ficam de fora bloco de código, código em linha, comentário HTML de uma linha, a linha de figura (a que começa por "![", cuja descrição pode citar o que
# a figura mostra) e o capítulo de outra obra, quando o número é seguido de " da obra" ou de " de *" (título em itálico).
# Não vê o número em negrito ou itálico, "caps.", "Cap 3" sem ponto, "APÊNDICE" em maiúsculas, o ordinal ("o 3º capítulo")
# nem o cabeçalho de coluna em negrito. No título, só vê @sec-, @apx-, @tbl- e @fig- em minúsculas. Cerca de código só vale na coluna 0, com crases.
# Sem argumento, lê os capítulos, os apêndices e o prefácio (index.qmd); pasta ainda sem .qmd não é erro.

pedidos=$#
if [ "$pedidos" -eq 0 ]; then
  [ -d codigos-fontes/capitulos ] && [ -d codigos-fontes/apendices ] && [ -f codigos-fontes/index.qmd ] || { echo "capítulos, apêndices ou prefácio não encontrados em codigos-fontes/" >&2; exit 2; }
  set -- codigos-fontes/capitulos/*.qmd codigos-fontes/apendices/*.qmd codigos-fontes/index.qmd
fi

status=0
for arq in "$@"; do
  if [ ! -f "$arq" ]; then
    [ "$pedidos" -eq 0 ] && continue
    echo "arquivo não encontrado: $arq" >&2; exit 2
  fi
  awk -v arq="${arq##*/}" '
    /^```/ { codigo = !codigo; next }
    codigo || /^!\[/ { next }
    {
      l = $0
      gsub(/`[^`]*`/, "", l)
      gsub(/<!--([^-]|-[^-])*-->/, "", l)
      if (pendente && l ~ /^[ \t]*([0-9]+|[A-D]([ .,;:)]|$))/) { printf "%s:%d: número digitado na linha de baixo da palavra; use a referência cruzada\n", arq, NR; achou = 1 }
      pendente = (l ~ /(^|[^A-Za-z])((C|c)ap(í|Í|i)tulos?|(A|a)p(ê|Ê|e)ndices?)[ \t]*$/)
      if (l ~ /^#+[ \t].*@(sec|apx|tbl|fig)-/) { printf "%s:%d: referência em título; os marcadores do PDF perdem o número\n", arq, NR; achou = 1 }
      if (l ~ /@(sec|apx)-[A-Za-z0-9-]+\](, | e | a | ou | até )([0-9]+|[A-D]([ .,;:)]|$))/) { printf "%s:%d: número digitado depois de uma referência na mesma lista\n", arq, NR; achou = 1 }
      t = l
      gsub(/(C|c)(ap|AP)(í|Í|i)(tulo|TULO)s?[ \t]+[0-9]+( da obra| de \*)/, "", t)
      if (t ~ /(^|[^A-Za-z])((C|c)(ap|AP)(í|Í|i)(tulo|TULO)s?|(C|c)ap\.)[ \t]+[0-9]+/ ||
          t ~ /(^|[^A-Za-z])(A|a)p(ê|Ê|e)ndices?[ \t]+[A-D]([ .,;:)\]]|$)/) {
        printf "%s:%d: número digitado; use a referência cruzada ([-@sec-...]): %s\n", arq, NR, substr($0, 1, 90); achou = 1
      }
      if (l !~ /^\|/) { col = 0; visto = 0; next }
      n = split(l, c, "|")
      if (!visto) {
        visto = 1; col = 0
        for (i = 2; i < n; i++) { h = c[i]; gsub(/^ +| +$/, "", h); if (h == "Cap." || h == "Capítulo" || h == "Capítulos") col = i }
        next
      }
      celula = col ? c[col] : ""
      gsub(/\[-?@[^]]*\]/, "", celula)
      if (celula ~ /[0-9]/) {
        printf "%s:%d: número de capítulo digitado na tabela; use a referência cruzada ([-@sec-...])\n", arq, NR; achou = 1
      }
    }
    END { exit achou }
  ' "$arq" || status=1
done
exit $status
