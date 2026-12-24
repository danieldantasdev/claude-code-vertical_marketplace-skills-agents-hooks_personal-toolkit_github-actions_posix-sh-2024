#!/bin/sh
# Confere as fórmulas de um EPUB pronto. Reprova a que o Quarto não converteu, que sai como código LaTeX no
# meio do texto (o render só avisa e termina com status 0), a que ele nem leu como fórmula, por ter espaço
# colado ao cifrão ($ x $), e a que usa elemento MathML fora da lista que a
# Amazon KDP publica como aceita (endereço e data da consulta no ADR016 do repositório central).
# Livro sem fórmula passa. Não vê o \(x\) e o \[x\], que o Quarto apaga ou troca por parênteses. Usado pelo modelo-livro-quarto.yml quando formula-quebrada-reprova é true.
# POSIX sh; usa unzip e awk.
#
# Uso: conferir-formulas-do-epub.sh ARQUIVO.epub
# Sai com 0 se as fórmulas estão certas, 1 se achou fórmula quebrada, 2 se não conseguiu conferir.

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
find "$pasta" -type f \( -name '*.xhtml' -o -name '*.html' \) >"$pasta/lista"
[ -s "$pasta/lista" ] || { echo "erro: $1 não tem nenhuma página de texto" >&2; exit 2; }
sort -o "$pasta/lista" "$pasta/lista"
while IFS= read -r arquivo; do
  awk -v aceitos="$ACEITOS" -v nome="${arquivo##*/}" '
    function limpa(t) { gsub(/[ \t\r\n]+/, " ", t); sub(/^ /, "", t); sub(/ $/, "", t); return t }
    BEGIN { RS = "<"; n = split(aceitos, l, " "); for (i = 1; i <= n; i++) aceito[l[i]] = 1 }
    {
      fim = index($0, ">"); tag = substr($0, 1, fim - 1); texto = substr($0, fim + 1)
      elemento = tag; sub(/[ \t\r\n\/].*$/, "", elemento); sub(/^[A-Za-z]+:/, "", elemento)
      if (tag ~ /^span[ \t\r\n]/ && tag ~ /class="([^"]* )?math[ "]/) { print "QUEBRADA " nome ": o Quarto não converteu " limpa(texto); next }
      if (elemento == "math") { dentro = 1; total++; ruins = ""; tex = "" }
      if (tag ~ /^(pre|code|script|style)([ \t\r\n]|$)/) codigo++
      if (tag ~ /^\/(pre|code|script|style)$/) codigo--
      # O cifrão com letra antes é moeda (R$, US$).
      fecha = (tag ~ /^\/([A-Za-z]+:)?math$/)
      if ((!dentro || fecha) && !codigo && (texto ~ /(^|[^A-Za-z$])\$[ \t\r\n]/ || texto ~ /(^|[^A-Za-z$])\$[^ \t\r\n$][^$]*[ \t\r\n]\$([^A-Za-z0-9$]|$)/))
        print "QUEBRADA " nome ": cifrão separado da fórmula por espaço em " limpa(texto)
      if (!dentro) next
      if (fecha) {
        if (ruins != "") print "QUEBRADA " nome ": elemento fora da lista da KDP (" substr(ruins, 3) ")" (tex != "" ? " em " tex : "")
        dentro = 0; next
      }
      if (elemento == "" || tag ~ /^[!?]/) next
      if (elemento == "annotation") tex = limpa(texto)
      if (!(elemento in aceito) && index(ruins ", ", ", " elemento ", ") == 0) ruins = ruins ", " elemento
    }
    END { print "TOTAL " total + 0 }
  ' "$arquivo" >>"$pasta/resultado" || { echo "erro: o awk falhou em ${arquivo##*/}" >&2; exit 2; }
done <"$pasta/lista"

quebradas=$(grep -c '^QUEBRADA ' "$pasta/resultado")
if [ "$quebradas" -gt 0 ]; then
  echo "::error::O EPUB tem fórmula quebrada ($quebradas ocorrência(s)):"
  sed -n 's/^QUEBRADA //p' "$pasta/resultado"
  exit 1
fi
total=$(awk '/^TOTAL / { s += $2 } END { print s + 0 }' "$pasta/resultado") || { echo "erro: o awk falhou na soma" >&2; exit 2; }
echo "ok: $total fórmula(s) convertida(s) em ${1##*/}"
