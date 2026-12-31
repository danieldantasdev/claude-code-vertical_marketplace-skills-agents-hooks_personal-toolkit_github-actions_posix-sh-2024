#!/bin/sh
# Roda depois da geração do livro (post-render do _quarto.yml) e acrescenta ao EPUB o que o Quarto não gera:
# o marco "começo da leitura" (landmark bodymatter e referência text do guide) e o endereço completo do
# marco do índice. Sem os dois, o Kindle abre o livro na capa e o Kindle Previewer mostra
# "Start Reading" e "Table of Contents" como "Not Specified". Também tira o atributo alt que o Quarto
# copia do fig-alt para a div de cada figura (o EPUB 3 só aceita alt em img; a img já leva o seu);
# alt não é atributo válido em nenhuma div, então sai de qualquer uma.
# Agrupa no índice (nav.xhtml e toc.ncx) os capítulos por parte do _quarto.yml, que o Quarto só monta no PDF; a parte
# aponta para o seu primeiro capítulo, e livro sem partes não muda. Para isso usa o quarto inspect e o jq, na pasta do
# projeto (QUARTO_PROJECT_DIR, que o Quarto define; sem ela, a pasta atual).
# Põe a contracapa na última página: a chave contracapa do _quarto.yml diz onde está a imagem, a partir da pasta do
# projeto. A página fica fora do índice, e o texto alternativo é o texto da contracapa, lido do dados.env ao lado da
# imagem. Sem a chave, ou enquanto a imagem não existe, o livro termina como o Quarto o gerou.
# No Kindle Previewer 4.0.6, só o -amzn-page-align: all na imagem tirou a margem em volta dela; a propriedade não foi
# achada no guia da Amazon.
# Só mexe em EPUB; sem EPUB, não faz nada.
# Pode rodar mais de uma vez sobre o mesmo arquivo. Falha, com mensagem, se a estrutura do EPUB mudar.
# O começo da leitura é o primeiro capítulo de capitulos/ na ordem do "quarto inspect", com qualquer identificador: o
# script lê o primeiro título "#" do arquivo dele com o "quarto pandoc" e procura a página do EPUB que o contém. Precisa
# do quarto e do jq em todo livro.
set -eu

pasta=${QUARTO_PROJECT_OUTPUT_DIR:-_book}
projeto=${QUARTO_PROJECT_DIR:-.}

trabalho=$(mktemp -d)
trap 'rm -rf "$trabalho"' EXIT HUP INT TERM

falha() { echo "ajustar-epub: $1" >&2; exit 1; }

# Escreve a página do EPUB aberto em $1 que contém o primeiro título "#" do primeiro capítulo de capitulos/.
pagina_do_comeco() {
  for ferramenta in quarto jq; do
    command -v "$ferramenta" >/dev/null 2>&1 || falha "o começo da leitura precisa do quarto e do jq"
  done
  quarto inspect "$projeto" >"$trabalho/comeco.json" || falha "o quarto inspect falhou em $projeto"
  capitulo=$(jq -r 'first(.config.book.render[]? | select(.type != "part") | .file // empty | ltrimstr("./") | select(startswith("capitulos/")))' \
    "$trabalho/comeco.json") || falha "a saída do quarto inspect não é o JSON esperado"
  [ -n "$capitulo" ] || falha "nenhum capítulo de capitulos/ no _quarto.yml"
  fonte="$projeto/$capitulo"
  case $capitulo in
    *.ipynb) # as células de texto, lidas como Markdown: o leitor de notebook do pandoc monta outro identificador
      jq -r '.cells[] | select(.cell_type == "markdown") | .source | if type == "array" then add else . end, ""' \
        "$fonte" >"$trabalho/capitulo.md" || falha "não consegui ler o notebook $capitulo"
      fonte="$trabalho/capitulo.md" ;;
  esac
  quarto pandoc -f markdown -t json "$fonte" >"$trabalho/capitulo.json" || falha "o quarto pandoc não leu $capitulo"
  [ "$(jq -r '.meta.title // empty | 1' "$trabalho/capitulo.json" 2>/dev/null)" != 1 ] ||
    falha "$capitulo com title: no YAML: escreva o título do capítulo num \"#\""
  titulo=$(jq -r 'first(.. | objects | select(.t? == "Header" and .c[0] == 1) | .c[1][0])' "$trabalho/capitulo.json") ||
    falha "a saída do quarto pandoc não é o JSON esperado"
  [ -n "$titulo" ] || falha "$capitulo sem título \"#\": escreva-o no próprio arquivo, e não num include"
  paginas=$(grep -l -F "<section id=\"$titulo\" class=\"level1" "$1"/EPUB/text/*.xhtml || true)
  [ -n "$paginas" ] || falha "nenhuma página do EPUB abre com o título de $capitulo: ponha nele um identificador, como {#sec-nome} (procurei id=\"$titulo\")"
  [ "$(printf '%s\n' "$paginas" | wc -l)" -eq 1 ] || falha "mais de uma página do EPUB com o título de $capitulo (id=\"$titulo\")"
  echo "text/$(basename "$paginas")"
}

# Envolve, no índice do arquivo $1 (entre os marcos $3 e $4), as entradas $2 do primeiro nível de cada parte numa
# entrada da parte, que aponta para o primeiro capítulo dela. A página de título não conta como capítulo.
agrupa() {
  awk -v partes="$trabalho/partes.txt" -v tag="$2" -v comeco="$3" -v fim="$4" '
    BEGIN {
      FS = "\t"
      while ((getline linha < partes) > 0) {
        split(linha, c, "\t")
        if (c[1] == "total") total = c[2]; else { np++; de[c[1]] = np; ate[c[2]] = np; titulo[np] = c[3] }
      }
    }
    { doc = doc $0 "\n" }
    END {
      ini = index(doc, comeco); if (!ini) exit 1
      antes = substr(doc, 1, ini - 1); resto = substr(doc, ini)
      f = index(resto, fim); if (!f) exit 1
      miolo = substr(resto, 1, f - 1); depois = substr(resto, f)
      # já agrupado: só o identificador que este script cria, e não um título com "parte" no endereço
      if (index(miolo, "id=\"" (tag == "li" ? "toc-li" : tag) "-parte-")) { printf "%s", doc; exit 0 }
      abre = "<" tag "[ >]"; fecha = "</" tag ">"
      nivel = 0; n = 0; saida = ""
      while (match(miolo, abre "|" fecha)) {
        pre = substr(miolo, 1, RSTART - 1); marca = substr(miolo, RSTART, RLENGTH); miolo = substr(miolo, RSTART + RLENGTH)
        saida = saida pre
        if (marca != fecha) {
          if (nivel == 0) {
            entrada = marca (index(miolo, fecha) ? substr(miolo, 1, index(miolo, fecha)) : miolo)
            titulo_do_livro = (entrada ~ /text\/title_page\.xhtml/)
            if (!titulo_do_livro) {
              n++
              if (n in de) {
                p = de[n]
                if (tag == "li") {
                  match(entrada, /href="[^"]*"/); destino = substr(entrada, RSTART, RLENGTH)
                  saida = saida "<li id=\"toc-li-parte-" p "\"><a " destino ">" titulo[p] "</a><ol class=\"toc\">"
                } else {
                  match(entrada, /<content src="[^"]*"/); destino = substr(entrada, RSTART, RLENGTH)
                  saida = saida "<navPoint id=\"navPoint-parte-" p "\">\n      <navLabel>\n        <text>" titulo[p] "</text>\n      </navLabel>\n      " destino " />\n      "
                }
              }
            }
          }
          nivel++; saida = saida marca
        } else {
          nivel--; saida = saida marca
          if (nivel == 0 && !titulo_do_livro && (n in ate)) saida = saida (tag == "li" ? "</ol></li>" : "\n    </navPoint>")
        }
      }
      if (n != total) exit 1
      printf "%s%s%s%s", antes, saida, miolo, depois
    }
  ' "$1" >"$trabalho/indice.novo" && mv "$trabalho/indice.novo" "$1"
}

# As duas partes do dado $1 do dados.env em $2, numa linha só e prontas para um atributo de HTML.
campo() {
  sed -n "s/^$1_[12]=\"\(.*\)\"\$/\1/p" "$2" | tr '\n' ' ' |
    sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g; s/  */ /g; s/^ //; s/ $//'
}

# Põe a imagem $2 na última página do EPUB aberto em $1.
poe_contracapa() {
  case $2 in
    *.jpg | *.jpeg) tipo=image/jpeg ;;
    *.png) tipo=image/png ;;
    *) falha "a contracapa é .jpg ou .png: $2" ;;
  esac
  imagem="media/contracapa.${2##*.}"
  mkdir -p "$1/EPUB/media"
  cp "$2" "$1/EPUB/$imagem"
  texto=""
  if [ -f "$(dirname "$2")/dados.env" ]; then
    chamada=$(campo CONTRA_TITULO "$(dirname "$2")/dados.env")
    case $chamada in "" | *. | *! | *\? | *…) ;; *) chamada="$chamada." ;; esac
    texto="${chamada:+$chamada }$(campo CONTRA_TEXTO "$(dirname "$2")/dados.env")"
  fi
  cat >"$1/EPUB/text/contracapa.xhtml" <<FIM
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE html>
<html xmlns="http://www.w3.org/1999/xhtml" lang="pt-BR" xml:lang="pt-BR">
<head>
  <meta charset="utf-8" />
  <title>Contracapa</title>
  <style>html, body, div { height: 100%; margin: 0; padding: 0; text-align: center; } img { max-width: 100%; max-height: 100%; -amzn-page-align: all; }</style>
</head>
<body>
  <div><img src="../$imagem" alt="Contracapa${texto:+: $texto}" /></div>
</body>
</html>
FIM
  awk -v imagem="$imagem" -v tipo="$tipo" '
    /<\/manifest>/ {
      print "    <item id=\"contracapa_xhtml\" href=\"text/contracapa.xhtml\" media-type=\"application/xhtml+xml\" />"
      print "    <item id=\"contracapa_imagem\" href=\"" imagem "\" media-type=\"" tipo "\" />"
    }
    /<\/spine>/ { print "    <itemref idref=\"contracapa_xhtml\" />" }
    { print }
  ' "$1/EPUB/content.opf" >"$trabalho/opf.novo"
  mv "$trabalho/opf.novo" "$1/EPUB/content.opf"
  [ "$(grep -c 'contracapa_xhtml' "$1/EPUB/content.opf")" -eq 2 ] || falha "a contracapa não entrou no content.opf"
}

contracapa=""
if grep -q '^contracapa:' "$projeto"/_quarto*.yml 2>/dev/null; then
  for ferramenta in quarto jq; do
    command -v "$ferramenta" >/dev/null 2>&1 || falha "a contracapa precisa do quarto e do jq"
  done
  quarto inspect "$projeto" >"$trabalho/config.json" || falha "o quarto inspect falhou em $projeto"
  contracapa=$(jq -r '.config.contracapa // empty' "$trabalho/config.json") || falha "a saída do quarto inspect não é o JSON esperado"
fi

for epub in "$pasta"/*.epub; do
  [ -f "$epub" ] || continue
  epub=$(cd "$(dirname "$epub")" && pwd)/$(basename "$epub")
  pacote="$trabalho/pacote"
  rm -rf "$pacote"; mkdir "$pacote"
  (cd "$pacote" && unzip -q "$epub")

  nav="$pacote/EPUB/nav.xhtml"
  opf="$pacote/EPUB/content.opf"
  [ -f "$nav" ] && [ -f "$opf" ] || falha "$epub sem nav.xhtml ou content.opf"

  # no EPUB já ajustado, o começo da leitura é o que está no guide
  destino=$(sed -n 's/.*<reference type="text"[^>]*href="\([^"]*\)".*/\1/p' "$opf" | head -n 1)
  [ -n "$destino" ] || destino=$(pagina_do_comeco "$pacote")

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

  # Partes do livro no índice: o Quarto só as monta no PDF. A ordem dos capítulos vem do próprio Quarto ("quarto
  # inspect", que já aplica o perfil do render, o references e a mudança do index para o começo); cada entrada do
  # primeiro nível do índice é um deles. Se a conta não bater, falha em vez de agrupar errado.
  ncx="$pacote/EPUB/toc.ncx"
  if grep -q 'part:' "$projeto"/_quarto*.yml 2>/dev/null; then
    for ferramenta in quarto jq; do
      command -v "$ferramenta" >/dev/null 2>&1 || falha "o livro tem partes: o índice precisa do quarto e do jq"
    done
    quarto inspect "$projeto" >"$trabalho/livro.json" || falha "o quarto inspect falhou em $projeto"
    jq -r '.config.book.render[]? |
      if .type == "part" then (if .file then "arquivo\t" + .file else "parte\t" + (.text | gsub("[\t\n]"; " ")) end)
      elif .file then "capitulo\t" + ((.depth // 0) | tostring)
      else "fim" end' "$trabalho/livro.json" >"$trabalho/ordem.txt" || falha "a saída do quarto inspect não é o JSON esperado"
    arquivo=$(sed -n 's/^arquivo	//p' "$trabalho/ordem.txt" | head -1)
    if [ -n "$arquivo" ]; then
      echo "ajustar-epub: parte com arquivo próprio ($arquivo) não é suportada; o índice fica sem as partes" >&2
    elif grep -q '^parte' "$trabalho/ordem.txt"; then
      awk '
        BEGIN { FS = "\t" }
        function xml(t) { gsub(/&/, "\\&amp;", t); gsub(/</, "\\&lt;", t); gsub(/>/, "\\&gt;", t); gsub(/"/, "\\&quot;", t); return t }
        # o título chega como está no YAML: a barra do Markdown ("C\#") sai, como no PDF
        function limpa(t,   r) {
          while (match(t, /\\[!-\/:-@[-`{-~]/)) { r = r substr(t, 1, RSTART - 1) substr(t, RSTART + 1, 1); t = substr(t, RSTART + 2) }
          return r t
        }
        function fecha_parte() { if (parte != "" && primeiro) printf "%d\t%d\t%s\n", primeiro, n, xml(parte); parte = ""; primeiro = 0 }
        $1 == "parte" { fecha_parte(); parte = limpa($2); next }
        $1 == "capitulo" { if ($2 == 0) fecha_parte(); n++; if (parte != "" && !primeiro) primeiro = n; next }
        { fecha_parte() }
        END { fecha_parte(); print "total\t" n + 0 }
      ' "$trabalho/ordem.txt" >"$trabalho/partes.txt"
      [ -f "$ncx" ] || falha "$epub sem toc.ncx"
      agrupa "$nav" li '<nav epub:type="toc"' '</nav>' || falha "o índice do nav.xhtml não bate com os capítulos do livro"
      agrupa "$ncx" navPoint '<navMap>' '</navMap>' || falha "o índice do toc.ncx não bate com os capítulos do livro"
    fi
  fi

  for pagina in "$pacote"/EPUB/text/*.xhtml; do
    sed -E 's/(<div [^>]*) alt="[^"]*"/\1/g' "$pagina" > "$trabalho/pagina.nova"
    mv "$trabalho/pagina.nova" "$pagina"
  done

  grep -q "epub:type=\"bodymatter\">Início da leitura" "$nav" || falha "o landmark bodymatter não entrou"
  grep -q 'href="nav.xhtml#toc" epub:type="toc"' "$nav" || falha "o marco do índice não foi ajustado"
  grep -q '<reference type="text"' "$opf" || falha "a referência text não entrou no guide"
  ! grep -q -E '<div [^>]* alt=' "$pacote"/EPUB/text/*.xhtml || falha "ainda há div com alt"

  fim=""
  if [ -n "$contracapa" ] && [ -f "$projeto/$contracapa" ] && [ ! -f "$pacote/EPUB/text/contracapa.xhtml" ]; then
    poe_contracapa "$pacote" "$projeto/$contracapa"
  fi
  if [ -f "$pacote/EPUB/text/contracapa.xhtml" ]; then fim=" e contracapa no fim"; fi

  novo="$trabalho/novo.epub"
  rm -f "$novo"
  (cd "$pacote" && zip -q -X -0 "$novo" mimetype && zip -q -X -r -D -9 "$novo" . -x mimetype)
  mv "$novo" "$epub"
  echo "ajustar-epub: $(basename "$epub") com início da leitura em $destino$fim"
done
