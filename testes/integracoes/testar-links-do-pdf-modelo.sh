#!/bin/sh
# Compila o cabeçalho LaTeX do PDF do modelo de livro e confere para que página, e a que altura,
# vai cada entrada do sumário. Precisa do pdflatex com KOMA-Script, TikZ e hyperref no PATH (o
# TinyTeX do Quarto fica em ~/Library/TinyTeX/bin/*/ no macOS); sem eles, pula (no CI, reprova).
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
\part{Parte}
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
confere "$(destino part Parte)" certo "o sumário leva à página da parte"
confere "$(grep -c 'Numerado}.*{chapter\.1}%$' "$tmp/livro.toc")" 1 "o capítulo numerado continua com a âncora dele"

[ "$falhas" -eq 0 ] || { echo "$falhas falha(s)"; exit 1; }
