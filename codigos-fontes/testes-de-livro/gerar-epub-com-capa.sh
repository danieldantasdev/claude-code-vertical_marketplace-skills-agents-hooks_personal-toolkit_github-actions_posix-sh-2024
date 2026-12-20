#!/bin/sh
# Gera um segundo EPUB do livro, com a capa dentro, e o copia para a pasta de saída com
# "-com-capa" antes de ".epub" no nome (sem isso, os dois EPUBs teriam o mesmo nome). O EPUB sem
# capa, o que vai à Amazon KDP, continua como está: este render usa outra pasta (_book/com-capa).
# Roda dentro da pasta do livro (onde fica o _quarto.yml). Usado pelo modelo-livro-quarto.yml
# quando a entrada capa-do-epub está preenchida.
# POSIX sh.
#
# Uso: gerar-epub-com-capa.sh [--referencia-reprova] [--citacao-reprova] CAPA SAIDA
#   CAPA   caminho da imagem, relativo à pasta do livro
#   SAIDA  pasta que recebe o EPUB com capa
# As opções passam para o renderizar-conferindo.sh, que reprova o render com aviso de referência
# ou de citação não resolvida. Sai com o status do render se ele falhar, 1 se faltar a capa ou o
# EPUB, 2 se faltar argumento.

set -u

opcoes=
while [ $# -gt 0 ]; do
  case "$1" in
    --referencia-reprova | --citacao-reprova) opcoes="$opcoes $1"; shift ;;
    *) break ;;
  esac
done
if [ $# -ne 2 ]; then
  echo "uso: gerar-epub-com-capa.sh [--referencia-reprova] [--citacao-reprova] CAPA SAIDA" >&2
  exit 2
fi
capa=$1
saida=$2

if [ ! -f "$capa" ]; then
  echo "::error::A capa do EPUB não existe: $capa (o caminho é relativo à pasta do livro)."
  exit 1
fi

aqui=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
pasta=_book/com-capa
rm -rf "$pasta"

# As opções não têm espaço, então a divisão de palavras de $opcoes é segura.
# shellcheck disable=SC2086
if [ -n "$opcoes" ]; then
  sh "$aqui/renderizar-conferindo.sh" $opcoes quarto render --to epub -M "epub-cover-image:$capa" --output-dir "$pasta" || exit $?
else
  quarto render --to epub -M "epub-cover-image:$capa" --output-dir "$pasta" || exit $?
fi

arquivo=$(find "$pasta" -maxdepth 1 -name '*.epub' -print | head -1)
if [ -z "$arquivo" ]; then
  echo "::error::O render com capa não gerou nenhum EPUB em $pasta."
  exit 1
fi
nome=$(basename "$arquivo" .epub)
mkdir -p "$saida"
cp "$arquivo" "$saida/$nome-com-capa.epub"
echo "ok: $nome-com-capa.epub"
