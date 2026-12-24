#!/bin/sh
# Confere as fórmulas de um EPUB pronto. Reprova a que o Quarto não converteu, que sai como código LaTeX no
# meio do texto (o render só avisa e termina com status 0), e a que usa elemento MathML fora da lista que a
# Amazon KDP publica como aceita (endereço e data da consulta no ADR016 do repositório central).
# Livro sem fórmula passa. Usado pelo modelo-livro-quarto.yml quando formula-quebrada-reprova é true.
# POSIX sh; usa unzip e awk.
#
# Uso: conferir-formulas-do-epub.sh ARQUIVO.epub
# Sai com 0 se as fórmulas estão certas, 1 se achou fórmula quebrada, 2 se faltar argumento, arquivo ou unzip.

set -u

if [ $# -ne 1 ]; then
  echo "uso: conferir-formulas-do-epub.sh ARQUIVO.epub" >&2
  exit 2
fi
[ -f "$1" ] || { echo "erro: o EPUB não existe: $1" >&2; exit 2; }
command -v unzip >/dev/null 2>&1 || { echo "erro: unzip não encontrado" >&2; exit 2; }

pasta=$(mktemp -d) || exit 2
trap 'rm -rf "$pasta"' EXIT
unzip -qo "$1" -d "$pasta" || { echo "erro: não consegui abrir $1" >&2; exit 2; }

ACEITOS='annotation maligngroup malignmark math menclose mfenced mfrac mi mlabeledtr mmultiscripts mn mo mover mpadded mphantom mroot mrow ms mspace msqrt mstyle msub msubsup msup mtable mtd mtext mtr munder munderover semantics'

# Cada registro do awk é uma tag, com o texto que vem depois dela.
find "$pasta" -type f \( -name '*.xhtml' -o -name '*.html' \) | sort | while IFS= read -r arquivo; do
  awk -v aceitos="$ACEITOS" -v nome="${arquivo##*/}" '
    function limpa(t) { gsub(/[ \t\r\n]+/, " ", t); sub(/^ /, "", t); sub(/ $/, "", t); return t }
    BEGIN { RS = "<"; n = split(aceitos, l, " "); for (i = 1; i <= n; i++) aceito[l[i]] = 1 }
    {
      fim = index($0, ">"); tag = substr($0, 1, fim - 1); texto = substr($0, fim + 1)
      elemento = tag; sub(/[ \t\r\n\/].*$/, "", elemento); sub(/^[A-Za-z]+:/, "", elemento)
      if (tag ~ /^span[ \t\r\n]/ && tag ~ /class="([^"]* )?math[ "]/) { print "QUEBRADA " nome ": o Quarto não converteu " limpa(texto); next }
      if (elemento == "math") { dentro = 1; total++; ruins = ""; tex = "" }
      if (!dentro) next
      if (tag ~ /^\/([A-Za-z]+:)?math$/) {
        if (ruins != "") print "QUEBRADA " nome ": elemento fora da lista da KDP (" substr(ruins, 3) ")" (tex != "" ? " em " tex : "")
        dentro = 0; next
      }
      if (elemento == "" || tag ~ /^[!?]/) next
      if (elemento == "annotation") tex = limpa(texto)
      if (!(elemento in aceito) && index(ruins ", ", ", " elemento ", ") == 0) ruins = ruins ", " elemento
    }
    END { print "TOTAL " total + 0 }
  ' "$arquivo"
done >"$pasta/resultado"

quebradas=$(grep -c '^QUEBRADA ' "$pasta/resultado")
if [ "$quebradas" -gt 0 ]; then
  echo "::error::O EPUB tem fórmula quebrada ($quebradas ocorrência(s)):"
  sed -n 's/^QUEBRADA //p' "$pasta/resultado"
  exit 1
fi
echo "ok: $(awk '/^TOTAL / { s += $2 } END { print s + 0 }' "$pasta/resultado") fórmula(s) convertida(s) em ${1##*/}"
