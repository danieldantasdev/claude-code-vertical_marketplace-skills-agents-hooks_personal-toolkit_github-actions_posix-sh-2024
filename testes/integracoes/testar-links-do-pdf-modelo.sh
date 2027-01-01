#!/bin/sh
# Compila o cabeçalho LaTeX do PDF do modelo de livro e confere para que página, e a que altura,
# vai cada entrada do sumário, e que o número da parte sai uma vez só, separado do nome na abertura.
# Precisa do pdflatex com KOMA-Script, TikZ e hyperref no PATH (o TinyTeX do Quarto fica em
# ~/Library/TinyTeX/bin/*/ no macOS); sem eles, pula (no CI, reprova).
# Não roda o Quarto, que gera o livro com o lualatex: a forma dos títulos sem número está escrita
# aqui, e uma mudança no que o Quarto gera não é acusada.
# Uso: sh testes/integracoes/testar-links-do-pdf-modelo.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
modelo="$raiz/codigos-fontes/plugins/base/modelos/livro/quarto/codigos-fontes/_quarto.yml"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

if ! command -v pdflatex >/dev/null 2>&1 || ! command -v kpsewhich >/dev/null 2>&1 ||
  ! kpsewhich scrbook.cls >/dev/null || ! kpsewhich tikz.sty >/dev/null || ! kpsewhich hyperref.sty >/dev/null; then
  [ "${CI:-}" = true ] && { echo "FALHA falta o pdflatex, o KOMA-Script, o TikZ ou o hyperref"; exit 1; }
  echo "pulado: falta o pdflatex, o KOMA-Script, o TikZ ou o hyperref no PATH"
  exit 0
fi

# Extrai o include-in-header do PDF
awk '/^      - text: \|$/ { f = 1; next } f && $0 !~ /^          / && $0 != "" { exit } f { sub(/^          /, ""); print }' "$modelo" >"$tmp/cabecalho.tex"
[ -s "$tmp/cabecalho.tex" ] || { echo "FALHA não achei o include-in-header em $modelo"; exit 1; }

# Mesma forma que o Quarto dá aos títulos sem número: \chapter* seguido de \addcontentsline.
# Cada âncora criada vai para o log com a página em que caiu e o quanto a página já tinha de texto.
cat >"$tmp/livro.tex" <<'F'
\documentclass[paper=a5]{scrbook}
\usepackage[utf8]{inputenc}
\input{cabecalho.tex}
\usepackage{hyperref}
\makeatletter
\let\ancoraoriginal\hyper@anchorstart
\def\hyper@anchorstart#1{\typeout{ANCORA #1 PAGINA \arabic{page} ALTURA \the\pagetotal}\ancoraoriginal{#1}}
\makeatother
\newcommand{\semnumero}[1]{\chapter*{#1}\addcontentsline{toc}{chapter}{#1}Texto.}
\begin{document}
\tableofcontents
\semnumero{Prefacio}
\semnumero{Agradecimentos}
\clearpage
\showboxbreadth=1000 \showboxdepth=100 \tracingoutput=1
\part{Parte I · Antes do C\#}
\part{Parte II · Dois · nomes}
\clearpage
\tracingoutput=0
\chapter{Numerado}
Texto.
\section{Uma secao}
Texto.
\semnumero{Referencias}
\end{document}
F
(cd "$tmp" && pdflatex -interaction=nonstopmode -halt-on-error livro.tex >saida.txt 2>&1) ||
  { echo "FALHA o LaTeX não compilou"; tail -20 "$tmp/saida.txt"; exit 1; }

# destino <tipo> <título> [altura]: "certo" se a âncora da entrada do sumário caiu na página impressa
# ao lado dela e, com altura, no alto dela
destino() {
  linha=$(grep "^\\\\contentsline {$1}.*$2}" "$tmp/livro.toc")
  pagina=$(printf '%s\n' "$linha" | sed 's/.*}{\([0-9]*\)}{[^{}]*}%$/\1/')
  ancora=$(printf '%s\n' "$linha" | sed 's/.*{\([^{}]*\)}%$/\1/')
  achada=$(grep -F "ANCORA $ancora PAGINA $pagina ALTURA ${3:-}" "$tmp/livro.log")
  if [ -n "$achada" ]; then echo certo; else echo "errado:$ancora"; fi
}

for titulo in Prefacio Agradecimentos Numerado Referencias; do
  confere "$(destino chapter "$titulo" 0.0pt)" certo "o sumário leva ao alto da página de $titulo"
done
confere "$(destino part 'Parte I · Antes do C.#')" certo "o sumário leva à página da parte"
confere "$(grep -c '^\\contentsline {part}{\\nonumberline Parte I · Antes do C\\#}' "$tmp/livro.toc")" 1 "o sumário mostra o número da parte uma vez só, o do título"
# a página da parte vai descrita no log, uma letra por linha: "|" marca o espaço entre o número e o nome
abertura=$(awk '/^Completed box being shipped out/ { f = 1 } /\\glue 20\.0$/ && f { printf "|" } f && /^\.+\\[A-Z][A-Z0-9]*\/.* .$/ { printf "%s", $NF }' "$tmp/livro.log")
case $abertura in 'ParteI|AntesdoC#'*'ParteII|Dois|nomes'*) abertura=certa ;; esac
confere "$abertura" certa "a abertura da parte traz o número numa linha e o nome em outra, e cada ponto do título vira quebra de linha"
# 5B3BB0 em RGB, no intervalo de 0 a 1, como o LaTeX o grava no PDF; antes de cada título há um desses
confere "$(sed -n '/^Completed box being shipped out/,$p' "$tmp/livro.log" | grep -c 'pdfcolorstack 0 push {0\.35686 0\.23137 0\.6902 rg')" 2 "a abertura das duas partes sai no tom do rótulo"
confere "$(grep -c 'Numerado}.*{chapter\.1}%$' "$tmp/livro.toc")" 1 "o capítulo numerado continua com a âncora dele"

[ "$falhas" -eq 0 ] || { echo "$falhas falha(s)"; exit 1; }
