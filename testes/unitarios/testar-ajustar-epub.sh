#!/bin/sh
# Testes do ajustar-epub.sh com um EPUB mínimo: o marco do começo da leitura entra, o alt sai da div da figura e o índice
# ganha as partes do livro. O quarto é simulado (o "quarto inspect" responde o JSON do caso); o jq é o de verdade.
# Uso: sh testes/unitarios/testar-ajustar-epub.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script="$raiz/codigos-fontes/testes-de-livro/ajustar-epub.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# Sem QUARTO_PROJECT_DIR o script lê o _quarto.yml da pasta atual, e o resultado dependeria de onde o teste é chamado
mkdir -p "$tmp/sem-projeto"
export QUARTO_PROJECT_DIR="$tmp/sem-projeto"
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

mkdir -p "$tmp/pacote/EPUB/text" "$tmp/saida"
printf 'application/epub+zip' >"$tmp/pacote/mimetype"
cat >"$tmp/pacote/EPUB/nav.xhtml" <<'X'
<nav epub:type="toc" id="toc"><ol><li><a href="text/ch001.xhtml">Cap 1</a></li></ol></nav>
<nav epub:type="landmarks" id="guide"><ol>
<li><a href="#toc" epub:type="toc">Sumário</a></li>
</ol></nav>
X
cat >"$tmp/pacote/EPUB/content.opf" <<'X'
<package><guide>
</guide></package>
X
cat >"$tmp/pacote/EPUB/text/ch001.xhtml" <<'X'
<section id="sec-introducao" class="level1"><div id="fig-a" class="quarto-float quarto-figure quarto-figure-center" alt="Fluxo em dois passos."><figure><img src="a.png" alt="Fluxo em dois passos."/></figure></div></section>
<div alt="Antes da classe" class="quarto-float" id="fig-b"><img src="b.png" alt="Antes da classe"/></div>
<div id="fig-c" class="quarto-float" alt="Um"></div><div id="fig-d" class="figura" alt="Dois &quot;com aspas&quot;"></div>
<p alt="de outro elemento">texto</p>
X
(cd "$tmp/pacote" && zip -q -X -0 "$tmp/saida/livro.epub" mimetype && zip -q -X -r -D "$tmp/saida/livro.epub" . -x mimetype)

mkdir "$tmp/bin"
cat >"$tmp/bin/quarto" <<'Q'
#!/bin/sh
[ -z "${FALHAR_QUARTO:-}" ] || exit 1
case $1 in
  inspect) cat "$2/inspect.json" ;;
  pandoc) # pandoc -f markdown -t json ARQUIVO: só os títulos "#" com identificador, depois de um "##"
    [ "$3" = markdown ] && [ -f "$6" ] || exit 1
    if grep -q LIXO "$6"; then echo 'não é json'; exit 0; fi
    awk 'antes == "" && /^# .*[{]#[^}]*[}]$/ { sub(/.*[{]#/, ""); sub(/[}]$/, ""); print } { antes = $0 }' "$6" | jq -R '{t:"Header",c:[1,[.,[],[]],[]]}' |
      jq -s --arg m "$(sed -n 's/^title: //p' "$6")" '{meta:(if $m == "" then {} else {title:$m} end),
        blocks:([{t:"Outro",c:[1,["nao-e-titulo",[],[]]]},{t:"Header",c:[2,["subsecao",[],[]],[]]}]+.)}' ;;
  *) exit 1 ;;
esac
Q
chmod +x "$tmp/bin/quarto"
PATH="$tmp/bin:$PATH"; export PATH
# inspeciona PASTA ARQUIVO...: o que o "quarto inspect" responde; titulos ARQUIVO ID...: os títulos "#" dele
inspeciona() {
  pasta=$1; shift
  for f in "$@"; do printf '{"type":"chapter","file":"%s","depth":0}\n' "$f"; done | jq -s '{config:{book:{render:.}}}' >"$pasta/inspect.json"
}
titulos() {
  arquivo=$1; shift; mkdir -p "$(dirname "$arquivo")"
  { echo 'Texto.'; for i in "$@"; do printf '\n# Título {#%s}\n' "$i"; done; } >"$arquivo"
}
inspeciona "$tmp/sem-projeto" index.qmd capitulos/01.qmd
titulos "$tmp/sem-projeto/capitulos/01.qmd" sec-introducao

roda() { QUARTO_PROJECT_OUTPUT_DIR="$tmp/saida" sh "$script" >"$tmp/saida.txt" 2>&1; }
pagina() { unzip -p "$tmp/saida/livro.epub" EPUB/text/ch001.xhtml; }

roda
confere "$?" 0 "ajusta o EPUB mínimo"
confere "$(pagina | grep -c '<div [^>]*class="quarto-float[^>]* alt=')" 0 "tira o alt da div da figura"
confere "$(pagina | grep -c '<div [^>]* alt=')" 0 "tira o alt de qualquer div, antes ou depois da classe e em várias na mesma linha"
confere "$(pagina | grep -c '<img src="a.png" alt="Fluxo em dois passos."/>')" 1 "mantém o alt da img"
confere "$(pagina | grep -c '<p alt="de outro elemento">')" 1 "mantém o alt de outro elemento"
confere "$(unzip -p "$tmp/saida/livro.epub" EPUB/nav.xhtml | grep -c 'epub:type="bodymatter">Início da leitura')" 1 "acrescenta o começo da leitura"
confere "$(unzip -p "$tmp/saida/livro.epub" EPUB/nav.xhtml | grep -c 'href="nav.xhtml#toc" epub:type="toc"')" 1 "completa o endereço do marco do índice"
confere "$(unzip -p "$tmp/saida/livro.epub" EPUB/content.opf | grep -c '<reference type="text" title="Início da leitura" href="text/ch001.xhtml" />')" 1 "acrescenta a referência text ao guide"

roda
confere "$?" 0 "rodar de novo não falha"
confere "$(grep -c 'início da leitura em text/ch001.xhtml' "$tmp/saida.txt")" 1 "rodar de novo diz a mesma página"
confere "$(unzip -p "$tmp/saida/livro.epub" EPUB/nav.xhtml | grep -c 'epub:type="bodymatter">Início da leitura')" 1 "rodar de novo não repete o marco"
confere "$(unzip -p "$tmp/saida/livro.epub" EPUB/content.opf | grep -c '<reference type="text"')" 1 "rodar de novo não repete a referência text"

# Chamado de dentro de um livro com partes, vale a pasta do projeto, e não a atual
mkdir -p "$tmp/outro livro"
printf 'book:\n  chapters:\n    - part: "I"\n      chapters: [a.qmd]\n' >"$tmp/outro livro/_quarto.yml"
# Um quarto que falha: se o script ler o _quarto.yml desta pasta, o ajuste sai com erro
mkdir -p "$tmp/quarto-que-falha"
printf '#!/bin/sh\nexit 1\n' >"$tmp/quarto-que-falha/quarto"
chmod +x "$tmp/quarto-que-falha/quarto"
(cd "$tmp/outro livro" && PATH="$tmp/quarto-que-falha:$PATH" QUARTO_PROJECT_OUTPUT_DIR="$tmp/saida" sh "$script" >"$tmp/saida.txt" 2>&1)
confere "$?" 0 "de dentro de outro livro com partes, ajusta o mesmo EPUB"

# Caminho com espaço e acento
mkdir -p "$tmp/pasta com espaço/ação"
cp "$tmp/saida/livro.epub" "$tmp/pasta com espaço/ação/livro.epub"
(cd "$tmp/pacote" && zip -q -X -0 "$tmp/pasta com espaço/ação/livro.epub" mimetype >/dev/null)
QUARTO_PROJECT_OUTPUT_DIR="$tmp/pasta com espaço/ação" sh "$script" >"$tmp/espaco.txt" 2>&1
confere "$?" 0 "ajusta o EPUB em caminho com espaço e acento"

# Entrada vazia: sem nenhum EPUB na pasta, não faz nada e sai com 0
mkdir -p "$tmp/vazia"
QUARTO_PROJECT_OUTPUT_DIR="$tmp/vazia" sh "$script" >"$tmp/vazia.txt" 2>&1
confere "$?" 0 "sem EPUB na pasta, não falha"
confere "$(wc -c <"$tmp/vazia.txt" | tr -d ' ')" 0 "sem EPUB na pasta, não escreve nada"

# Estrutura que mudou: sem o capítulo de começo, falha com mensagem
sed 's/id="sec-introducao"/id="outro"/' "$tmp/pacote/EPUB/text/ch001.xhtml" >"$tmp/ch.novo" && mv "$tmp/ch.novo" "$tmp/pacote/EPUB/text/ch001.xhtml"
mkdir -p "$tmp/semcap" && (cd "$tmp/pacote" && zip -q -X -0 "$tmp/semcap/livro.epub" mimetype && zip -q -X -r -D "$tmp/semcap/livro.epub" . -x mimetype)
QUARTO_PROJECT_OUTPUT_DIR="$tmp/semcap" sh "$script" >"$tmp/semcap.txt" 2>&1
confere "$?" 1 "sem o capítulo de começo, falha"
confere "$(grep -c 'nenhuma página do EPUB abre com o título de capitulos/01.qmd: .* (procurei id="sec-introducao")' "$tmp/semcap.txt")" 1 "sem o capítulo de começo, diz o motivo"

# O começo da leitura é a página com o primeiro título "#" do primeiro capítulo de capitulos/, com qualquer identificador.
monta_livro() {
  rm -rf "$tmp/livro"; mkdir -p "$tmp/livro/pacote/EPUB/text" "$tmp/livro/saida"
  printf 'application/epub+zip' >"$tmp/livro/pacote/mimetype"
  printf '<nav epub:type="toc"></nav>\n<nav epub:type="landmarks"><ol>\n<li><a href="#toc" epub:type="toc">Sumário</a></li>\n</ol></nav>\n' >"$tmp/livro/pacote/EPUB/nav.xhtml"
  printf '<package><guide>\n</guide></package>\n' >"$tmp/livro/pacote/EPUB/content.opf"
  printf '<section id="prefacio" class="level1"><section id="sec-contar" class="level2"></section></section>\n' >"$tmp/livro/pacote/EPUB/text/ch001.xhtml"
  printf '<section id="sec-contar" class="level1 unnumbered"><a href="#sec-outro">x</a></section>\n' >"$tmp/livro/pacote/EPUB/text/ch002.xhtml"
  printf '<section id="sec-outro" class="level1"></section>\n' >"$tmp/livro/pacote/EPUB/text/ch003.xhtml"
  refaz_livro
  inspeciona "$tmp/livro" index.qmd extras/capitulos/x.qmd ./capitulos/01-contar.qmd capitulos/02-outro.qmd
  titulos "$tmp/livro/capitulos/01-contar.qmd" sec-contar sec-outro
  titulos "$tmp/livro/extras/capitulos/x.qmd" prefacio
  titulos "$tmp/livro/capitulos/02-outro.qmd" sec-outro
}
refaz_livro() { rm -f "$tmp/livro/saida/l.epub"; (cd "$tmp/livro/pacote" && zip -q -X -0 "$tmp/livro/saida/l.epub" mimetype && zip -q -X -r -D "$tmp/livro/saida/l.epub" . -x mimetype); }
roda_livro() { QUARTO_PROJECT_DIR="$tmp/livro" QUARTO_PROJECT_OUTPUT_DIR="$tmp/livro/saida" sh "$script" >"$tmp/saida.txt" 2>&1; }
comeco() { unzip -p "$tmp/livro/saida/l.epub" EPUB/content.opf | sed -n 's/.*<reference type="text"[^>]*href="\([^"]*\)".*/\1/p'; }
nao_muda() { # descrição, mensagem esperada
  antes=$(cksum <"$tmp/livro/saida/l.epub")
  roda_livro
  confere "$?" 1 "$1: falha"
  confere "$(grep -c "$2" "$tmp/saida.txt")" 1 "$1: diz o motivo"
  confere "$(cksum <"$tmp/livro/saida/l.epub")" "$antes" "$1: o EPUB fica como estava"
}

monta_livro
roda_livro
confere "$?" 0 "livro sem introdução: ajusta o EPUB"
confere "$(comeco)" text/ch002.xhtml "o começo é o primeiro título do primeiro capítulo, mesmo com ./ no caminho, segundo título e pasta parecida antes"
confere "$(unzip -p "$tmp/livro/saida/l.epub" EPUB/nav.xhtml | grep -c '<a href="text/ch002.xhtml" epub:type="bodymatter">')" 1 "o marco do índice aponta para o mesmo capítulo"

# A parte com arquivo próprio não vira página, mesmo dentro de capitulos/
monta_livro
jq '.config.book.render |= [{type:"part",file:"capitulos/parte.qmd",depth:0}] + .' "$tmp/livro/inspect.json" >"$tmp/livro/novo" && mv "$tmp/livro/novo" "$tmp/livro/inspect.json"
titulos "$tmp/livro/capitulos/parte.qmd" sec-outro
roda_livro
confere "$(comeco)" text/ch002.xhtml "o arquivo de uma parte não é o primeiro capítulo"

# O identificador vale como texto, e não como expressão: o ponto não casa com qualquer letra
monta_livro
printf '<section id="sec-c-1" class="level1"></section>\n' >"$tmp/livro/pacote/EPUB/text/ch003.xhtml"
printf '<section id="sec-c.1" class="level1"></section>\n' >"$tmp/livro/pacote/EPUB/text/ch002.xhtml"; refaz_livro
titulos "$tmp/livro/capitulos/01-contar.qmd" sec-c.1
roda_livro
confere "$(comeco)" text/ch002.xhtml "identificador com ponto"

# Guide com duas referências text: a mensagem usa a primeira
monta_livro
printf '<package><guide>\n<reference type="text" title="a" href="text/ch002.xhtml" />\n<reference type="text" title="b" href="text/ch003.xhtml" />\n</guide></package>\n' >"$tmp/livro/pacote/EPUB/content.opf"; refaz_livro
roda_livro
confere "$(grep -c 'início da leitura em text/ch002.xhtml$' "$tmp/saida.txt")" 1 "guide com duas referências: vale a primeira"
confere "$(grep -c 'ch003' "$tmp/saida.txt")" 0 "guide com duas referências: a segunda não entra na mensagem"

monta_livro
printf 'title: No YAML\n\n# Segundo {#sec-contar}\n' >"$tmp/livro/capitulos/01-contar.qmd"
nao_muda "título no YAML" 'capitulos/01-contar.qmd com title: no YAML'
monta_livro
titulos "$tmp/livro/capitulos/01-contar.qmd" sec-ausente
nao_muda "título que não abre nenhuma página" 'ponha nele um identificador'

monta_livro
inspeciona "$tmp/livro" index.qmd capitulos/01.ipynb
printf '{"cells":[{"cell_type":"code","source":["# Código {#prefacio}"]},{"cell_type":"markdown","source":["Texto."]},{"cell_type":"markdown","source":["# Caderno {#sec-outro}"]},{"cell_type":"markdown","source":"# Depois {#sec-contar}"}]}' >"$tmp/livro/capitulos/01.ipynb"
roda_livro
confere "$(comeco)" text/ch003.xhtml "capítulo em .ipynb: o primeiro título das células de texto, e não o das de código"
monta_livro
inspeciona "$tmp/livro" index.qmd capitulos/01.ipynb
printf 'não é um notebook' >"$tmp/livro/capitulos/01.ipynb"
nao_muda "notebook que não é JSON" 'não consegui ler o notebook'


monta_livro
inspeciona "$tmp/livro" index.qmd extras/capitulos/x.qmd
nao_muda "livro sem capítulo em capitulos/" 'nenhum capítulo de capitulos/'
monta_livro
titulos "$tmp/livro/capitulos/01-contar.qmd"
nao_muda "capítulo sem título #" 'capitulos/01-contar.qmd sem título'
monta_livro
printf '<section id="sec-contar" class="level1"></section>\n' >"$tmp/livro/pacote/EPUB/text/ch003.xhtml"; refaz_livro
nao_muda "título em duas páginas" 'mais de uma página'
monta_livro
rm "$tmp/livro/capitulos/01-contar.qmd"
nao_muda "o quarto pandoc falha" 'o quarto pandoc não leu capitulos/01-contar.qmd'
monta_livro
echo LIXO >"$tmp/livro/capitulos/01-contar.qmd"
nao_muda "saída do quarto pandoc que não é JSON" 'a saída do quarto pandoc não é o JSON esperado'

# Sem o jq ou sem o quarto no PATH, diz o motivo
for falta in jq quarto; do
  monta_livro
  rm -rf "$tmp/sem-ferramenta"; mkdir "$tmp/sem-ferramenta"
  for c in sh mktemp unzip zip grep sed awk mv cp cat rm mkdir dirname basename head tail wc jq; do ln -s "$(command -v "$c")" "$tmp/sem-ferramenta/$c"; done
  ln -s "$tmp/bin/quarto" "$tmp/sem-ferramenta/quarto"
  rm "$tmp/sem-ferramenta/$falta"
  PATH="$tmp/sem-ferramenta" QUARTO_PROJECT_DIR="$tmp/livro" QUARTO_PROJECT_OUTPUT_DIR="$tmp/livro/saida" "$tmp/sem-ferramenta/sh" "$script" >"$tmp/saida.txt" 2>&1
  confere "$?" 1 "sem o $falta: falha"
  confere "$(grep -c 'precisa do quarto e do jq' "$tmp/saida.txt")" 1 "sem o $falta: diz o motivo"
done


# A contracapa na última página: a chave contracapa do _quarto.yml, pela resposta do "quarto inspect"
com_contracapa() { # com_contracapa ARQUIVO: livro novo, com a chave e a imagem
  monta_livro
  printf '<package><manifest>\n  </manifest>\n  <spine toc="ncx">\n    <itemref idref="ch003_xhtml" />\n  </spine>\n<guide>\n</guide></package>\n' >"$tmp/livro/pacote/EPUB/content.opf"
  refaz_livro
  printf 'contracapa: %s\n' "$1" >"$tmp/livro/_quarto.yml"
  jq -c --arg c "$1" '.config.contracapa = $c' "$tmp/livro/inspect.json" >"$tmp/i.json" && mv "$tmp/i.json" "$tmp/livro/inspect.json"
  mkdir -p "$tmp/livro/$(dirname "$1")"; printf 'imagem' >"$tmp/livro/$1"
}
do_livro() { unzip -p "$tmp/livro/saida/l.epub" "EPUB/$1" 2>/dev/null; }
com_contracapa "capa/volume-1/contracapa.jpg"
printf 'TITULO_1="Não entra"\nCONTRA_TITULO_1="Uma linguagem"\nCONTRA_TITULO_2=" "\nCONTRA_TEXTO_1="C & <C++>."\nCONTRA_TEXTO_2="Fim."\nPAGINAS="9"\n' >"$tmp/livro/capa/volume-1/dados.env"
roda_livro
confere "$?:$(grep -c ' e contracapa no fim$' "$tmp/saida.txt")" "0:1" "contracapa: entra e avisa"
confere "$(do_livro content.opf | grep -B 1 '</spine>' | head -n 1)" '    <itemref idref="contracapa_xhtml" />' "contracapa: é a última página do livro"
confere "$(do_livro content.opf | grep -c '^    <item id="contracapa_xhtml" href="text/contracapa.xhtml" media-type="application/xhtml+xml" />$')$(do_livro content.opf | grep -c '^    <item id="contracapa_imagem" href="media/contracapa.jpg" media-type="image/jpeg" />$')" 11 "contracapa: a página e a imagem estão no manifesto"
confere "$(do_livro media/contracapa.jpg)" imagem "contracapa: a imagem entra no pacote"
confere "$(do_livro text/contracapa.xhtml | grep -c '<img src="../media/contracapa.jpg" alt="Contracapa: Uma linguagem. C &amp; &lt;C++&gt;. Fim." />')" 1 "contracapa: o texto alternativo é o texto dela, só o dela"
confere "$(do_livro nav.xhtml | grep -c contracapa)" 0 "contracapa: fica fora do índice"
confere "$(do_livro text/contracapa.xhtml | grep -c 'img { [^}]*; -amzn-page-align: all; }')" 1 "contracapa: a imagem anula as margens do Kindle"
antes=$(do_livro content.opf)
roda_livro
confere "$?:$(grep -c ' e contracapa no fim$' "$tmp/saida.txt")" "0:1" "contracapa: rodar de novo não falha"
confere "$(do_livro content.opf)" "$antes" "contracapa: rodar de novo não a repete"
com_contracapa "capa/volume-1/contracapa.png"
roda_livro
confere "$?:$(do_livro content.opf | grep -c 'href="media/contracapa.png" media-type="image/png"'):$(do_livro text/contracapa.xhtml | grep -c 'alt="Contracapa" />')" "0:1:1" "contracapa em PNG e sem dados.env"
confere "$(grep -c . "$tmp/saida.txt")" 1 "contracapa sem dados.env não deixa aviso"
com_contracapa "capa/volume-1/contracapa.jpeg"
roda_livro
confere "$?:$(do_livro content.opf | grep -c 'href="media/contracapa.jpeg" media-type="image/jpeg"')" "0:1" "contracapa em .jpeg"
for fim in . '!' '?' …; do
  com_contracapa "capa/volume-1/contracapa.jpg"
  printf 'CONTRA_TITULO_1="Uma"\nCONTRA_TITULO_2="linguagem%s"\nCONTRA_TEXTO_1="Fim."\n' "$fim" >"$tmp/livro/capa/volume-1/dados.env"
  roda_livro
  confere "$(do_livro text/contracapa.xhtml | grep -cF "alt=\"Contracapa: Uma linguagem$fim Fim.\" />")" 1 "contracapa: chamada que termina em $fim não ganha ponto"
done
com_contracapa "capa/volume-1/contracapa.jpg"
printf 'CONTRA_TITULO_1=" "\nCONTRA_TITULO_2=" "\nCONTRA_TEXTO_1="Fim."\n' >"$tmp/livro/capa/volume-1/dados.env"
roda_livro
confere "$(do_livro text/contracapa.xhtml | grep -c 'alt="Contracapa: Fim." />')" 1 "contracapa: sem a chamada, só o texto"
com_contracapa "capa/volume-1/contracapa.jpg"
printf 'CONTRA_TITULO_1=" "\nCONTRA_TITULO_2="Fim."\n' >"$tmp/livro/capa/volume-1/dados.env"
roda_livro
confere "$(do_livro text/contracapa.xhtml | grep -c 'alt="Contracapa: Fim. *" />')" 1 "contracapa: linha em branco no começo não deixa espaço"
com_contracapa "capa/volume-1/contracapa.jpg"
mv "$tmp/livro/capa/volume-1/contracapa.jpg" "$tmp/guardada.jpg"
roda_livro # ajusta o começo da leitura, sem a contracapa
mv "$tmp/guardada.jpg" "$tmp/livro/capa/volume-1/contracapa.jpg"
printf 'não é json' >"$tmp/livro/inspect.json"
roda_livro
confere "$?:$(grep -c 'a saída do quarto inspect não é o JSON esperado' "$tmp/saida.txt")" "1:1" "contracapa: resposta que não é JSON não passa em silêncio"
rm -f "$tmp/livro/inspect.json"
com_contracapa "capa/volume-1/contracapa.jpg"
mv "$tmp/livro/capa/volume-1/contracapa.jpg" "$tmp/guardada.jpg"
roda_livro # ajusta o começo da leitura, sem a contracapa
mv "$tmp/guardada.jpg" "$tmp/livro/capa/volume-1/contracapa.jpg"
FALHAR_QUARTO=1; export FALHAR_QUARTO
roda_livro
confere "$?:$(grep -c 'o quarto inspect falhou' "$tmp/saida.txt")" "1:1" "contracapa: quarto inspect que falha não passa em silêncio"
unset FALHAR_QUARTO
com_contracapa "capa/volume-1/contracapa.gif"
roda_livro
confere "$?:$(grep -c 'a contracapa é .jpg ou .png' "$tmp/saida.txt")" "1:1" "contracapa em outro formato falha"
com_contracapa "capa/volume-1/contracapa.jpg"
rm "$tmp/livro/capa/volume-1/contracapa.jpg"
roda_livro
confere "$?:$(do_livro content.opf | grep -c contracapa):$(grep -c 'contracapa' "$tmp/saida.txt")" "0:0:0" "sem o arquivo da contracapa, o livro termina como antes"
com_contracapa "capa/volume-1/contracapa.jpg"
mv "$tmp/livro/_quarto.yml" "$tmp/livro/_quarto-kdp.yml"
roda_livro
confere "$?:$(do_livro content.opf | grep -c 'idref="contracapa_xhtml"')" "0:1" "contracapa declarada só no perfil também entra"
com_contracapa "capa/volume-1/contracapa.jpg"
sed '/<\/spine>/d' "$tmp/livro/pacote/EPUB/content.opf" >"$tmp/o" && cp "$tmp/o" "$tmp/livro/pacote/EPUB/content.opf"; refaz_livro
roda_livro
confere "$?:$(grep -c 'a contracapa não entrou no content.opf' "$tmp/saida.txt")" "1:1" "contracapa: estrutura que mudou falha, com o motivo"

# Partes do livro no índice. monta_partes cria o EPUB (título, prefácio, três capítulos, um solto e um apêndice) e o
# _quarto.yml do projeto; o primeiro argumento troca o endereço da subseção do capítulo 1.
monta_partes() {
  rm -rf "$tmp/partes"; mkdir -p "$tmp/partes/pacote/EPUB/text" "$tmp/partes/saida"
  printf 'application/epub+zip' >"$tmp/partes/pacote/mimetype"
  {
    printf '<nav epub:type="toc" id="toc"><ol class="toc"><li id="toc-li-1"><a href="text/ch001.xhtml#p">Prefácio</a></li>'
    printf '<li id="toc-li-2"><a href="text/ch002.xhtml#sec-introducao">Um</a><ol class="toc"><li id="toc-li-3"><a href="text/ch002.xhtml#%s">1.1</a></li></ol></li>' "${1:-s}"
    printf '<li id="toc-li-4"><a href="text/ch003.xhtml#b">Dois</a></li><li id="toc-li-5"><a href="text/ch004.xhtml#c">Três</a></li>'
    printf '<li id="toc-li-6"><a href="text/ch005.xhtml#d">Solto</a></li><li id="toc-li-7"><a href="text/ch006.xhtml#e">Apêndice</a></li></ol></nav>\n'
    printf '<nav epub:type="landmarks" id="guide"><ol>\n<li><a href="#toc" epub:type="toc">Sumário</a></li>\n</ol></nav>\n'
  } >"$tmp/partes/pacote/EPUB/nav.xhtml"
  {
    printf '<ncx><navMap>\n<navPoint id="navPoint-0"><content src="text/title_page.xhtml" /></navPoint>\n'
    printf '<navPoint id="navPoint-1"><content src="text/ch001.xhtml#p" /></navPoint>\n'
    printf '<navPoint id="navPoint-2"><content src="text/ch002.xhtml#sec-introducao" />\n<navPoint id="navPoint-3"><content src="text/ch002.xhtml#%s" /></navPoint>\n</navPoint>\n' "${1:-s}"
    for n in 4:ch003.xhtml#b 5:ch004.xhtml#c 6:ch005.xhtml#d 7:ch006.xhtml#e; do
      printf '<navPoint id="navPoint-%s"><content src="text/%s" /></navPoint>\n' "${n%%:*}" "${n#*:}"
    done
    printf '</navMap></ncx>\n'
  } >"$tmp/partes/pacote/EPUB/toc.ncx"
  printf '<package><guide>\n</guide></package>\n' >"$tmp/partes/pacote/EPUB/content.opf"
  printf '<section id="sec-introducao" class="level1"></section>\n' >"$tmp/partes/pacote/EPUB/text/ch002.xhtml"
  (cd "$tmp/partes/pacote" && zip -q -X -0 "$tmp/partes/saida/l.epub" mimetype && zip -q -X -r -D "$tmp/partes/saida/l.epub" . -x mimetype)
  titulos "$tmp/partes/capitulos/01.qmd" sec-introducao
  printf 'book:\n  chapters:\n    - part: "x"\n' >"$tmp/partes/_quarto.yml"
  cat >"$tmp/partes/inspect.json" <<'J'
{"config":{"book":{"render":[
 {"type":"chapter","file":"index.qmd","depth":0},
 {"type":"part","text":"Parte I · Antes do C\\#","depth":0},
 {"type":"chapter","file":"capitulos/01.qmd","depth":1},
 {"type":"chapter","file":"capitulos/02.ipynb","depth":1},
 {"type":"part","text":"Parte II <&> \"aspas\"","depth":0},
 {"type":"chapter","file":"capitulos/03.qmd","depth":1},
 {"type":"chapter","file":"capitulos/04.qmd","depth":0},
 {"type":"appendix","text":"Appendices {.unnumbered}","depth":0},
 {"type":"chapter","file":"apendices/a.qmd","depth":1}
]}}}
J
}
troca_json() { jq -c "$1" "$tmp/partes/inspect.json" >"$tmp/partes/novo.json" && mv "$tmp/partes/novo.json" "$tmp/partes/inspect.json"; }
roda_partes() { PATH="$tmp/bin:$PATH" QUARTO_PROJECT_DIR="$tmp/partes" QUARTO_PROJECT_OUTPUT_DIR="$tmp/partes/saida" sh "$script" >"$tmp/saida.txt" 2>&1; }
indice() { unzip -p "$tmp/partes/saida/l.epub" "EPUB/$1"; }
juntas() { indice "$1" | tr -d '\n' | sed 's/  */ /g'; }
tem() { case "$1" in *"$2"*) echo sim ;; *) echo nao ;; esac; }

monta_partes
roda_partes
confere "$?" 0 "agrupa um livro com partes"
nav=$(juntas nav.xhtml)
confere "$(tem "$nav" '<li id="toc-li-parte-1"><a href="text/ch002.xhtml#sec-introducao">Parte I · Antes do C#</a><ol class="toc"><li id="toc-li-2">')" sim "nav: a parte aponta para o primeiro capítulo e sai sem a barra do YAML"
confere "$(tem "$nav" '<a href="text/ch003.xhtml#b">Dois</a></li></ol></li><li id="toc-li-parte-2"><a href="text/ch004.xhtml#c">Parte II &lt;&amp;&gt; &quot;aspas&quot;</a><ol class="toc"><li id="toc-li-5">')" sim "nav: a parte 1 fecha depois do seu último capítulo, e a 2 escapa <, >, & e aspas"
confere "$(tem "$nav" 'Três</a></li></ol></li><li id="toc-li-6">')" sim "nav: o capítulo solto fica fora das partes"
confere "$(tem "$nav" 'Solto</a></li><li id="toc-li-7">')" sim "nav: o apêndice fica no primeiro nível"
confere "$(indice nav.xhtml | grep -o 'toc-li-parte-' | wc -l | tr -d ' ')" 2 "nav: duas partes"
ncx=$(juntas toc.ncx)
confere "$(tem "$ncx" '<navPoint id="navPoint-parte-1"> <navLabel> <text>Parte I · Antes do C#</text> </navLabel> <content src="text/ch002.xhtml#sec-introducao" /> <navPoint id="navPoint-2">')" sim "ncx: a parte envolve os capítulos"
confere "$(tem "$ncx" '<content src="text/ch003.xhtml#b" /></navPoint> </navPoint><navPoint id="navPoint-parte-2">')" sim "ncx: a parte 1 fecha antes da 2"
confere "$(tem "$ncx" '<content src="text/ch004.xhtml#c" /></navPoint> </navPoint><navPoint id="navPoint-6">')" sim "ncx: o capítulo solto fica fora"
confere "$(tem "$nav" 'href="text/ch002.xhtml" epub:type="bodymatter">Início da leitura')" sim "o começo da leitura continua no capítulo, e não na parte"

antes=$(indice nav.xhtml; indice toc.ncx)
roda_partes
confere "$?" 0 "partes: rodar de novo não falha"
confere "$(indice nav.xhtml; indice toc.ncx)" "$antes" "partes: rodar de novo não repete o agrupamento"

monta_partes as-tres-parte-1
roda_partes
confere "$(indice nav.xhtml | grep -o 'id="toc-li-parte-' | wc -l | tr -d ' ')" 2 "título com \"parte-\" no endereço não conta como já agrupado (nav)"
confere "$(indice toc.ncx | grep -o 'id="navPoint-parte-' | wc -l | tr -d ' ')" 2 "título com \"parte-\" no endereço não conta como já agrupado (ncx)"

monta_partes
printf 'book:\n  chapters:\n    - index.qmd\n' >"$tmp/partes/_quarto.yml"
antes=$(indice toc.ncx)
FALHAR_QUARTO=1; export FALHAR_QUARTO
roda_partes
confere "$?" 1 "livro sem partes: sem o quarto, falha"
unset FALHAR_QUARTO
roda_partes
confere "$(indice toc.ncx)" "$antes" "livro sem partes: o toc.ncx não muda"
confere "$(indice nav.xhtml | grep -c 'toc-li-parte')" 0 "livro sem partes: o nav.xhtml não ganha parte"

# A parte do perfil (_quarto-x.yml) também conta, e a parte que vai até o fim dos capítulos não engole o apêndice.
monta_partes
mv "$tmp/partes/_quarto.yml" "$tmp/partes/_quarto-kdp.yml"
printf 'book:\n' >"$tmp/partes/_quarto.yml"
troca_json '.config.book.render |= map(if .file == "capitulos/04.qmd" then .depth = 1 else . end)'
roda_partes
confere "$?" 0 "partes declaradas só no perfil: roda"
nav=$(juntas nav.xhtml)
confere "$(tem "$nav" 'Solto</a></li></ol></li><li id="toc-li-7">')" sim "a última parte fecha antes dos apêndices"

falha_sem_mudar() { # descrição, mensagem esperada
  antes=$(cksum <"$tmp/partes/saida/l.epub")
  roda_partes
  confere "$?" 1 "$1: falha"
  confere "$(grep -c "$2" "$tmp/saida.txt")" 1 "$1: diz o motivo"
  confere "$(cksum <"$tmp/partes/saida/l.epub")" "$antes" "$1: o EPUB fica como estava"
}
refaz_epub() { (cd "$tmp/partes/pacote" && rm -f "$tmp/partes/saida/l.epub" && zip -q -X -0 "$tmp/partes/saida/l.epub" mimetype && zip -q -X -r -D "$tmp/partes/saida/l.epub" . -x mimetype); }

monta_partes
troca_json '.config.book.render += [{"type":"chapter","file":"b.qmd","depth":1}]'
falha_sem_mudar "um capítulo a mais que o índice" 'nav.xhtml não bate com os capítulos'
monta_partes
printf '<ncx><navMap>\n<navPoint id="navPoint-1"><content src="text/ch001.xhtml#p" /></navPoint>\n</navMap></ncx>\n' >"$tmp/partes/pacote/EPUB/toc.ncx"
refaz_epub
falha_sem_mudar "só o toc.ncx não bate" 'toc.ncx não bate com os capítulos'
monta_partes
rm "$tmp/partes/pacote/EPUB/toc.ncx"
refaz_epub
falha_sem_mudar "EPUB sem toc.ncx" 'sem toc.ncx'
monta_partes
FALHAR_QUARTO=1; export FALHAR_QUARTO
falha_sem_mudar "o quarto inspect falha" 'o quarto inspect falhou'
unset FALHAR_QUARTO
monta_partes
printf 'não é json' >"$tmp/partes/inspect.json"
falha_sem_mudar "saída do quarto que não é JSON" 'não é o JSON esperado'

monta_partes
troca_json '.config.book.render |= map(if .type == "part" then {type:"part",file:"p.qmd",depth:0} else . end)'
antes=$(indice toc.ncx)
roda_partes
confere "$?" 0 "parte com arquivo próprio não derruba o livro"
confere "$(grep -c 'parte com arquivo próprio (p.qmd) não é suportada' "$tmp/saida.txt")" 1 "parte com arquivo próprio: avisa"
confere "$(indice toc.ncx)" "$antes" "parte com arquivo próprio: o índice não muda"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
