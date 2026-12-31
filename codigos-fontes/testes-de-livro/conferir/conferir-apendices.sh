#!/bin/sh
# Confere os números e as chaves que os apêndices A e D repetem do referencias.bib e dos capítulos.
# Uso: conferir-apendices.sh [referencias.bib] [apêndice-a] [apêndice-d] [pasta-dos-capítulos]
# Achados, que falham (status 1):
#  - um "N entradas" na prosa do apêndice D diferente da quantidade de entradas do referencias.bib;
#  - o "X páginas da internet, Y artigos e Z trabalho" do apêndice D diferente da contagem por tipo (@online, @article,
#    @inproceedings);
#  - a soma da coluna "Entradas" da tabela de famílias do apêndice D diferente do total do .bib (a tabela sem essa coluna não é conferida);
#  - o "reúne N linhas" do resumo do apêndice A diferente do número de linhas das tabelas dele;
#  - a chave [@chave] de uma linha do apêndice A que não aparece no capítulo citado na própria linha (com mais de um
#    capítulo na coluna "Cap.", basta aparecer em um deles);
#  - linha do apêndice A sem nenhuma chave na coluna "Fonte", vazia, só com texto ou só com referência cruzada (os
#    prefixos de prefixos-do-quarto.sh, com a primeira letra minúscula ou maiúscula), que não é fonte;
#  - linha de tabela do apêndice A sem as quatro colunas (por exemplo, com "|" dentro do marco), e valor que não é número
#    na coluna "Entradas" da tabela de famílias do apêndice D.
# Não vê a tabela "Entradas citadas por capítulo" do apêndice D (nem qualquer tabela depois da de famílias), nem número ou data
# escritos à mão em outro lugar, nem se a fonte sustenta o marco da linha: só confere que a chave aparece no capítulo. Todo
# "N entradas" da prosa do apêndice D (fora de tabela) é comparado com o total, seja qual for a frase; "1 entrada" no singular
# não é visto. Linha do apêndice A sem referência de capítulo
# na coluna "Cap." é achado. A coluna traz a referência cruzada ([-@sec-...]), e o capítulo é o arquivo com {#sec-...}. Os tipos do .bib fora dos três acima entram no total, mas não na frase "X páginas...".

. "$(dirname -- "$0")/../prefixos-do-quarto.sh"

bib=${1:-codigos-fontes/referencias.bib}
ap_a=${2:-codigos-fontes/apendices/a-linha-do-tempo.qmd}
ap_d=${3:-codigos-fontes/apendices/d-fontes.qmd}
caps=${4:-codigos-fontes/capitulos}
[ -f "$bib" ] || { echo "bibliografia não encontrada: $bib" >&2; exit 2; }
[ -f "$ap_a" ] || { echo "apêndice A não encontrado: $ap_a" >&2; exit 2; }
[ -f "$ap_d" ] || { echo "apêndice D não encontrado: $ap_d" >&2; exit 2; }
[ -d "$caps" ] || { echo "pasta dos capítulos não encontrada: $caps" >&2; exit 2; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
achados="$tmp/achados"
: >"$achados"

# Tipo de cada entrada do .bib, em minúsculas, sem @comment, @string e @preamble.
awk '
  /^[ \t]*%/ { next }
  /^@[A-Za-z]+[ \t]*\{/ {
    tipo = tolower($0); sub(/^@/, "", tipo); sub(/[ \t]*\{.*/, "", tipo)
    if (tipo != "comment" && tipo != "string" && tipo != "preamble") print tipo
  }
' "$bib" >"$tmp/tipos"
total=$(wc -l <"$tmp/tipos" | tr -d ' ')
n_online=$(grep -cx 'online' "$tmp/tipos")
n_artigo=$(grep -cx 'article' "$tmp/tipos")
n_congresso=$(grep -cx 'inproceedings' "$tmp/tipos")

# Apêndice D: "N entradas" na prosa (fora de tabela).
grep -v '^|' "$ap_d" | grep -oE '[0-9]+ entradas' | sed 's/ entradas//' | while read -r n; do
  [ "$n" = "$total" ] || echo "apêndice D diz $n entradas, e o referencias.bib tem $total" >>"$achados"
done

# Apêndice D: "X páginas da internet, Y artigos e Z trabalho(s)".
frase=$(grep -v '^|' "$ap_d" | grep -oE '[0-9]+ páginas da internet, [0-9]+ artigos? e [0-9]+ trabalhos?' | head -1)
if [ -n "$frase" ]; then
  # shellcheck disable=SC2046 # a frase vira palavras de propósito (os números)
  set -- $(printf '%s\n' "$frase" | grep -oE '[0-9]+')
  if [ "$1" != "$n_online" ] || [ "$2" != "$n_artigo" ] || [ "$3" != "$n_congresso" ]; then
    echo "apêndice D diz $1 páginas da internet, $2 artigos e $3 trabalho(s), e o referencias.bib tem $n_online, $n_artigo e $n_congresso" >>"$achados"
  fi
fi

# Apêndice D: soma da coluna "Entradas" da tabela de famílias (só quando a tabela tem essa coluna).
soma=$(awk -F'|' '
  /^\| Família \|/ { for (i = 2; i < NF; i++) { h = $i; gsub(/^ +| +$/, "", h); if (h == "Entradas") col = i }; dentro = 1; next }
  dentro && /^\| ---/ { next }
  dentro && /^\|/ { if (col) { v = $col; gsub(/ /, "", v); if (v ~ /^[0-9]+$/) { s += v; n++ } }; next }
  dentro { exit }
  END { if (n > 0) print s }
' "$ap_d")
awk -F'|' '
  /^\| Família \|/ { for (i = 2; i < NF; i++) { h = $i; gsub(/^ +| +$/, "", h); if (h == "Entradas") col = i }; dentro = 1; next }
  dentro && /^\| ---/ { next }
  dentro && /^\|/ { if (col) { v = $col; gsub(/ /, "", v); if (v !~ /^[0-9]+$/) print "valor que não é número na tabela de famílias do apêndice D: " v }; next }
  dentro { exit }
' "$ap_d" >>"$achados"
if [ -n "$soma" ] && [ "$soma" != "$total" ]; then
  echo "a tabela de famílias do apêndice D soma $soma entradas, e o referencias.bib tem $total" >>"$achados"
fi

# Apêndice A: linhas das tabelas (| data | marco | cap | fonte |), sem cabeçalho nem separador.
awk -F'|' '/^\| / && !/^\| ---/ && !/^\| Data \|/ && NF == 6' "$ap_a" >"$tmp/linhas"
awk -F'|' '/^\| / && !/^\| ---/ && !/^\| Data \|/ && NF != 6 { print "linha de tabela do apêndice A sem as quatro colunas: " substr($0, 1, 60) }' "$ap_a" >>"$achados"
linhas=$(wc -l <"$tmp/linhas" | tr -d ' ')
resumo=$(grep -oE 'reúne [0-9]+ linhas' "$ap_a" | grep -oE '[0-9]+' | head -1)
if [ -n "$resumo" ] && [ "$resumo" != "$linhas" ]; then
  echo "apêndice A diz $resumo linhas, e as tabelas têm $linhas" >>"$achados"
fi

# Apêndice A: a chave de cada linha aparece no capítulo da linha.
while IFS= read -r linha; do
  cap=$(printf '%s\n' "$linha" | awk -F'|' '{ print $4 }')
  fonte=$(printf '%s\n' "$linha" | awk -F'|' '{ print $5 }')
  marco=$(printf '%s\n' "$linha" | awk -F'|' '{ gsub(/^ +| +$/, "", $3); print substr($3, 1, 50) }')
  chaves=$(printf '%s\n' "$fonte" | grep -oE '@[A-Za-z0-9_][A-Za-z0-9_:.+/-]*' | sed 's/^@//; s/[.:]*$//' | awk -v cruzada="^($prefixos_do_quarto)-" 'tolower(substr($0, 1, 1)) substr($0, 2) !~ cruzada')
  [ -n "$chaves" ] || echo "linha do apêndice A sem chave na coluna \"Fonte\": $marco" >>"$achados"
  ids=$(printf '%s\n' "$cap" | grep -oE 'sec-[A-Za-z0-9_-]+')
  if [ -z "$ids" ]; then echo "linha do apêndice A sem referência de capítulo: $marco" >>"$achados"; continue; fi
  : >"$tmp/citadas"
  for id in $ids; do
    arq=$(grep -lE "\{#$id([ }])" "$caps"/*.qmd 2>/dev/null | head -1)
    if [ -z "$arq" ]; then echo "linha do apêndice A cita o capítulo $id, que não existe: $marco" >>"$achados"; continue; fi
    grep -hoE '@[A-Za-z0-9_][A-Za-z0-9_:.+/-]*' "$arq" | sed 's/^@//; s/[.:]*$//' >>"$tmp/citadas"
  done
  for k in $chaves; do
    grep -qxF "$k" "$tmp/citadas" || echo "a chave $k da linha \"$marco\" do apêndice A não aparece no capítulo $(printf '%s' "$ids" | tr '\n' ' ')" >>"$achados"
  done
done <"$tmp/linhas"

if [ -s "$achados" ]; then
  cat "$achados"
  exit 1
fi
exit 0
