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
# Só mexe em EPUB; sem EPUB, não faz nada.
# Pode rodar mais de uma vez sobre o mesmo arquivo. Falha, com mensagem, se a estrutura do EPUB mudar.
# O começo da leitura é o capítulo que contém o identificador abaixo.
set -eu

inicio='id="sec-introducao"'
pasta=${QUARTO_PROJECT_OUTPUT_DIR:-_book}
projeto=${QUARTO_PROJECT_DIR:-.}

trabalho=$(mktemp -d)
trap 'rm -rf "$trabalho"' EXIT HUP INT TERM

falha() { echo "ajustar-epub: $1" >&2; exit 1; }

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

  novo="$trabalho/novo.epub"
  rm -f "$novo"
  (cd "$pacote" && zip -q -X -0 "$novo" mimetype && zip -q -X -r -D -9 "$novo" . -x mimetype)
  mv "$novo" "$epub"
  echo "ajustar-epub: $(basename "$epub") com início da leitura em $destino"
done
