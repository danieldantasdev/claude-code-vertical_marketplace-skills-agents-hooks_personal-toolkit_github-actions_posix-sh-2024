#!/bin/sh
# Procura nos capítulos, nos apêndices e no prefácio as chaves de citação e as referências cruzadas que o PADROES.md
# não permite.
# Uso: conferir-citacoes.sh [pasta] [capítulos-com-aviso] [referencias.bib] [máximo-de-chaves]
# Três achados:
#  - parágrafo de prosa com mais chaves [@chave] que o máximo (padrão 3); conta cada chave, também as separadas por ";"
#    dentro de um mesmo colchete. A referência cruzada entre colchetes ([@fig-a; @def-b]) não é chave;
#  - chave citada que não é entrada do referencias.bib (vale em qualquer texto fora de bloco de código e de código em linha,
#    inclusive em tabela, lista, exemplos, exercícios e gabarito);
#  - palavra repetida antes de referência cruzada: "capítulo @sec-x" sai no livro como "capítulo Capítulo 6"; depois de
#    capítulo, apêndice, seção, tabela ou figura (e dos plurais) a referência leva "-" ("capítulo [-@sec-x]"), também as
#    seguintes da mesma lista (", ", " e ", " a ", " ou "), quando a palavra está no plural. A palavra e a referência têm de estar na mesma linha.
#    Não vê outro ligador na lista (" e o ", "; ", " até "), o grupo [-@a; @b], a palavra em negrito ou toda em
#    maiúsculas, nem a palavra no fim de uma linha com a referência na seguinte. Só confere @sec-, @tbl- e @fig-,
#    e não vê a palavra em itálico.
#    Vale em tabela, lista e exercícios.
# A contagem por parágrafo não vê tabela, lista, legenda de figura (a linha que começa por "![", cuja fonte lista as chaves de cada item, como o PADROES.md manda) nem as seções Exemplos, Exercícios e Gabarito (parágrafo = linhas seguidas
# sem linha em branco, título, cerca de código ou linha de bloco ":::").
# Sem a pasta como argumento, lê os capítulos, os apêndices e o prefácio (index.qmd).
# Entram na contagem, como prosa, a legenda de tabela (": legenda") e a nota de rodapé ("[^1]: ..."); a cerca de código só
# é reconhecida na coluna 0 e a cerca "~~~" não é; a chave só vale depois de espaço, ";" ou "[" (e-mail não é chave).
# Limites: a citação narrativa sem colchete (@chave no texto) não é vista; a chave só é conferida contra os nomes de
# entrada do .bib, não contra o conteúdo da entrada; o parágrafo é mostrado pela linha em que começa.
# Achado em capítulo falha (status 1), salvo o da lista "com aviso", que só avisa.

. "$(dirname -- "$0")/../prefixos-do-quarto.sh"

pasta=$1
avisos=${2:-codigos-fontes/scripts/capitulos-com-aviso.txt}
bib=${3:-codigos-fontes/referencias.bib}
maximo=${4:-3}

[ -f "$bib" ] || { echo "bibliografia não encontrada: $bib" >&2; exit 2; }
chaves=$(mktemp)
trap 'rm -f "$chaves"' EXIT
sed -n 's/^@\([A-Za-z]*\)[ 	]*{[ 	]*\([^, 	}]*\).*/\1 \2/p' "$bib" | awk 'tolower($1) !~ /^(comment|string|preamble)$/ && $2 != "" { print $2 }' >"$chaves"
[ -s "$chaves" ] || { echo "nenhuma entrada em $bib" >&2; exit 2; }

status=0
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
  achados=$(LC_ALL=C awk -v nome="$nome" -v nivel="$nivel" -v maximo="$maximo" -v cruzada="^($prefixos_do_quarto)-" '
    FNR == NR { existe[$0] = 1; next }
    function fechar(   resto, grupo, n, partes, i, chave, total, lista, usada) {
      if (texto == "") return
      total = 0; resto = texto
      while (match(resto, /\[[^]]*@[^]]*\]/)) {
        grupo = substr(resto, RSTART, RLENGTH); resto = substr(resto, RSTART + RLENGTH)
        n = split(grupo, partes, /;/)
        for (i = 1; i <= n; i++) {
          if (!match(partes[i], /(^|[ \t[])@[A-Za-z0-9_][A-Za-z0-9_:.-]*/)) continue
          chave = substr(partes[i], RSTART, RLENGTH); sub(/^[^@]*@/, "", chave)
          sub(/[.:]+$/, "", chave)
          if ((tolower(substr(chave, 1, 1)) substr(chave, 2)) ~ cruzada) continue
          total++
          if (!(chave in existe) && !(chave in usada)) { print nome ":" inicio ": chave fora do referencias.bib: " chave " [" nivel "]"; usada[chave] = 1 }
        }
      }
      if (contar && total > maximo) print nome ":" inicio ": parágrafo com " total " chaves, máximo " maximo " [" nivel "]"
      texto = ""
    }
    function repetida(linha,   resto, item, plural) {
      resto = linha
      while (match(resto, "(^|[^A-Za-z])" palavra "[ ~]+" ref)) {
        item = substr(resto, RSTART, RLENGTH); resto = substr(resto, RSTART + RLENGTH)
        sem_hifen(item)
        plural = (item ~ /s[ ~]+[[]?-?@/)
        while (plural && match(resto, "^(, | e | a | ou )" ref)) {
          item = substr(resto, 1, RLENGTH); resto = substr(resto, RLENGTH + 1)
          sem_hifen(item)
        }
      }
    }
    function sem_hifen(item,   alvo) {
      if (item ~ /\[-@[a-z]+-[A-Za-z0-9_-]+\]?$/) return
      match(item, /@[a-z]+-[A-Za-z0-9_-]+/); alvo = substr(item, RSTART, RLENGTH)
      print nome ":" FNR ": palavra repetida antes de " alvo ", use [-" alvo "] [" nivel "]"
    }
    BEGIN {
      palavra = "((C|c)apítulos?|(A|a)pêndices?|(T|t)abelas?|(F|f)iguras?|(S|s)e(ção|ções))"
      ref = "([[]-?)?@(sec|tbl|fig)-[A-Za-z0-9_-]+[]]?"
    }
    /^```/ { fechar(); bloco = !bloco; next }
    bloco { next }
    { semcodigo = $0; gsub(/`[^`]*`/, "", semcodigo); repetida(semcodigo) }
    /^## / { fechar(); secao = ($0 ~ /^## (Exemplos|Exerc|Gabarito)/); next }
    /^#/ || /^:::/ { fechar(); next }
    /^[ \t]*$/ { fechar(); next }
    {
      linha = $0; gsub(/`[^`]*`/, "", linha)
      if (texto == "") { inicio = FNR; contar = !(secao || linha ~ /^\|/ || linha ~ /^!\[/ || linha ~ /^[ \t]*([-*+]|[0-9]+[.)])[ \t]/) }
      texto = texto " " linha
    }
    END { fechar() }
  ' "$chaves" "$arquivo")
  if [ -n "$achados" ]; then
    echo "$achados"
    [ "$nivel" = erro ] && status=1
  fi
done
[ "$lidos" -gt 0 ] || { echo "nenhum arquivo .qmd encontrado" >&2; exit 2; }
exit $status
