#!/bin/sh
# Testes do passo "Conferir que cada formato gerou o seu arquivo" de modelo-livro-quarto.yml.
# Uso: sh testes/unitarios/testar-conferencia-formatos-modelo.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
modelo="$raiz/.github/workflows/modelo-livro-quarto.yml"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# Extrai o script do passo
awk '/- name: Conferir que cada formato gerou o seu arquivo/ { f = 1 } f && /run: \|/ { r = 1; next } r && /^      # |^      - / { exit } r { sub(/^          /, ""); print }' "$modelo" >"$tmp/passo.sh"
[ -s "$tmp/passo.sh" ] || { echo "FALHA não achei o passo da conferência em $modelo"; exit 1; }

# roda FORMATOS CAPA: devolve "código|saída" com os arquivos que existem em $tmp/livro
roda() {
  saida=$(env SAIDA="$tmp/livro" FORMATOS="$1" CAPA="$2" sh "$tmp/passo.sh" 2>&1)
  echo "$?|$saida"
}
codigo() { echo "${1%%|*}"; }
tem() { case "$1" in *"$2"*) echo sim ;; *) echo não ;; esac; }
arquivos() { rm -rf "$tmp/livro"; mkdir -p "$tmp/livro"; for a in "$@"; do : >"$tmp/livro/$a"; done; }

arquivos livro.epub livro.pdf
r=$(roda "epub pdf" "")
confere "$(codigo "$r")" 0 "sem capa-do-epub, os formatos gerados passam"

arquivos livro.pdf
r=$(roda "epub pdf" "")
confere "$(codigo "$r")" 1 "falta o EPUB, falha"

arquivos livro.epub livro-com-capa.epub livro.pdf
r=$(roda "epub pdf" "capa/capa.jpg")
confere "$(codigo "$r")" 0 "com capa-do-epub, os dois EPUBs e o PDF passam"
confere "$(tem "$r" 'ok: livro-com-capa.epub')" sim "mostra o EPUB com capa"

arquivos livro.epub livro.pdf
r=$(roda "epub pdf" "capa/capa.jpg")
confere "$(codigo "$r")" 1 "com capa-do-epub e sem o EPUB com capa, falha"
confere "$(tem "$r" '::error::capa-do-epub preenchida')" sim "a mensagem de erro cita capa-do-epub"

arquivos livro-com-capa.epub livro.pdf
r=$(roda "epub pdf" "capa/capa.jpg")
confere "$(codigo "$r")" 1 "só o EPUB com capa, sem o EPUB da KDP, falha"
confere "$(tem "$r" 'O formato epub não gerou nenhum arquivo')" sim "a mensagem de erro cita o formato epub"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
