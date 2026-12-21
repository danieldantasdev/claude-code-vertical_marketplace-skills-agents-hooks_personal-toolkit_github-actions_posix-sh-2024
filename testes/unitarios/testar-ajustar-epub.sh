#!/bin/sh
# Testes do ajustar-epub.sh com um EPUB mínimo: o marco do começo da leitura entra e o alt sai da div da figura.
# Uso: sh testes/unitarios/testar-ajustar-epub.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script="$raiz/codigos-fontes/testes-de-livro/ajustar-epub.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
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
<section id="sec-introducao"><div id="fig-a" class="quarto-float quarto-figure quarto-figure-center" alt="Fluxo em dois passos."><figure><img src="a.png" alt="Fluxo em dois passos."/></figure></div></section>
<div alt="Antes da classe" class="quarto-float" id="fig-b"><img src="b.png" alt="Antes da classe"/></div>
<div id="fig-c" class="quarto-float" alt="Um"></div><div id="fig-d" class="figura" alt="Dois &quot;com aspas&quot;"></div>
<p alt="de outro elemento">texto</p>
X
(cd "$tmp/pacote" && zip -q -X -0 "$tmp/saida/livro.epub" mimetype && zip -q -X -r -D "$tmp/saida/livro.epub" . -x mimetype)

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
confere "$(unzip -p "$tmp/saida/livro.epub" EPUB/nav.xhtml | grep -c 'epub:type="bodymatter">Início da leitura')" 1 "rodar de novo não repete o marco"
confere "$(unzip -p "$tmp/saida/livro.epub" EPUB/content.opf | grep -c '<reference type="text"')" 1 "rodar de novo não repete a referência text"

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
confere "$(grep -c 'nenhum capítulo com id="sec-introducao"' "$tmp/semcap.txt")" 1 "sem o capítulo de começo, diz o motivo"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
