#!/bin/sh
# Roda depois da geração do livro (post-render do _quarto.yml) e acrescenta ao EPUB o que o Quarto não gera:
# o marco "começo da leitura" (landmark bodymatter e referência text do guide) e o endereço completo do
# marco do índice. Sem os dois, o Kindle abre o livro na capa e o Kindle Previewer mostra
# "Start Reading" e "Table of Contents" como "Not Specified". Também tira o atributo alt que o Quarto
# copia do fig-alt para a div de cada figura (o EPUB 3 só aceita alt em img; a img já leva o seu);
# alt não é atributo válido em nenhuma div, então sai de qualquer uma.
# Só mexe em EPUB; sem EPUB, não faz nada.
# Pode rodar mais de uma vez sobre o mesmo arquivo. Falha, com mensagem, se a estrutura do EPUB mudar.
# O começo da leitura é o capítulo que contém o identificador abaixo.
set -eu

inicio='id="sec-introducao"'
pasta=${QUARTO_PROJECT_OUTPUT_DIR:-_book}

trabalho=$(mktemp -d)
trap 'rm -rf "$trabalho"' EXIT HUP INT TERM

falha() { echo "ajustar-epub: $1" >&2; exit 1; }

for epub in "$pasta"/*.epub; do
  [ -f "$epub" ] || continue
  epub=$(cd "$(dirname "$epub")" && pwd)/$(basename "$epub")
  pacote="$trabalho/pacote"
  rm -rf "$pacote"; mkdir "$pacote"
  (cd "$pacote" && unzip -q "$epub")

  nav="$pacote/EPUB/nav.xhtml"
  opf="$pacote/EPUB/content.opf"
  [ -f "$nav" ] && [ -f "$opf" ] || falha "$epub sem nav.xhtml ou content.opf"

  capitulos=$(grep -l -F "$inicio" "$pacote"/EPUB/text/*.xhtml || true)
  [ -n "$capitulos" ] || falha "nenhum capítulo com $inicio"
  [ "$(printf '%s\n' "$capitulos" | wc -l)" -eq 1 ] || falha "mais de um capítulo com $inicio"
  destino="text/$(basename "$capitulos")"

  grep -q 'epub:type="landmarks"' "$nav" || falha "nav.xhtml sem a lista de landmarks"
  grep -q 'epub:type="toc"' "$nav" || falha "nav.xhtml sem o marco do índice"
  grep -q '</guide>' "$opf" || falha "content.opf sem guide"

  if ! grep -q 'epub:type="bodymatter">Início da leitura' "$nav"; then
    awk -v destino="$destino" '
      /epub:type="landmarks"/ { dentro = 1 }
      dentro && /<\/ol>/ && !feito {
        print "    <li>"
        print "      <a href=\"" destino "\" epub:type=\"bodymatter\">Início da leitura</a>"
        print "    </li>"
        feito = 1
      }
      { print }
    ' "$nav" > "$trabalho/nav.novo"
    mv "$trabalho/nav.novo" "$nav"
  fi
  sed 's|href="#toc" epub:type="toc"|href="nav.xhtml#toc" epub:type="toc"|' "$nav" > "$trabalho/nav.novo"
  mv "$trabalho/nav.novo" "$nav"

  if ! grep -q '<reference type="text"' "$opf"; then
    awk -v destino="$destino" '
      /<\/guide>/ && !feito {
        print "    <reference type=\"text\" title=\"Início da leitura\" href=\"" destino "\" />"
        feito = 1
      }
      { print }
    ' "$opf" > "$trabalho/opf.novo"
    mv "$trabalho/opf.novo" "$opf"
  fi

  for pagina in "$pacote"/EPUB/text/*.xhtml; do
    sed -E 's/(<div [^>]*) alt="[^"]*"/\1/g' "$pagina" > "$trabalho/pagina.nova"
    mv "$trabalho/pagina.nova" "$pagina"
  done

  grep -q "epub:type=\"bodymatter\">Início da leitura" "$nav" || falha "o landmark bodymatter não entrou"
  grep -q 'href="nav.xhtml#toc" epub:type="toc"' "$nav" || falha "o marco do índice não foi ajustado"
  grep -q '<reference type="text"' "$opf" || falha "a referência text não entrou no guide"
  ! grep -q -E '<div [^>]* alt=' "$pacote"/EPUB/text/*.xhtml || falha "ainda há div com alt"

  novo="$trabalho/novo.epub"
  rm -f "$novo"
  (cd "$pacote" && zip -q -X -0 "$novo" mimetype && zip -q -X -r -D -9 "$novo" . -x mimetype)
  mv "$novo" "$epub"
  echo "ajustar-epub: $(basename "$epub") com início da leitura em $destino"
done
