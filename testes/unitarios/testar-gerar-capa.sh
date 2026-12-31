#!/bin/sh
# Testes do gerar-capa.sh (codigos-fontes/testes-de-livro/) sem o Quick Look: um qlmanage e um sips
# falsos entram no PATH e guardam o SVG que o script montou, para o teste ler o que o modelo recebeu.
# A pasta da capa é montada aqui (modelo, fontes de mentira, volume e alternativa), como o livro a tem.
# Roda em Linux e no macOS.
# Uso: sh testes/unitarios/testar-gerar-capa.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script="$raiz/codigos-fontes/testes-de-livro/gerar-capa.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# A pasta da capa de mentira: o modelo traz todas as marcas que o script troca.
capa="$tmp/capa"
mkdir -p "$tmp/bin" "$capa/volume-t" "$capa/alternativas" "$capa/fontes"
for fonte in SourceSerif4 Inter JetBrainsMono; do printf 'fonte %s\n' "$fonte" >"$capa/fontes/$fonte.ttf"; done
cat >"$capa/modelo.svg" <<'X'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 2560" width="1600" height="2560">
<style>@font-face{src:url(data:font/ttf;base64,@@FONTE_SERIF@@)} @font-face{src:url(data:font/ttf;base64,@@FONTE_SANS@@)} @font-face{src:url(data:font/ttf;base64,@@FONTE_MONO@@)}</style>
<rect fill="@@FUNDO@@" stroke="@@FILETE@@" opacity="@@REALCE@@"/>
<text fill="@@TINTA@@">@@LINHA_TOPO@@ @@SAGA@@ @@VOLUME@@ @@NUMERO@@</text>
<text fill="@@DESTAQUE@@">@@TITULO_1@@ @@TITULO_2@@ @@APOIO@@ @@AUTOR@@ @@COMENTARIO@@</text>
@@CODIGO@@
</svg>
X
cat >"$capa/volume-t/dados.env" <<'X'
# dados do volume de teste
LINHA_TOPO="Linha"
SAGA="Saga"
VOLUME="Volume T"
TITULO_1="Título um"
TITULO_2="Título dois"
APOIO="Apoio"
AUTOR="Autora"
FUNDO="#102030"
TINTA="#ffffff"
DESTAQUE="#ff8800"
FILETE="#445566"
REALCE="0.5"
COMENTARIO="comentário"
NUMERO="7"
X
printf '<text>codigo do volume</text>\n' >"$capa/volume-t/codigo.svg"

# qlmanage falso: copia o SVG de entrada para a pasta de saída como se fosse a imagem, e guarda uma cópia.
cat >"$tmp/bin/qlmanage" <<'X'
#!/bin/sh
[ "${FALHAR_QLMANAGE:-0}" = 1 ] && exit 1
for ultimo in "$@"; do :; done
saida=
while [ $# -gt 0 ]; do case $1 in -o) saida=$2; shift ;; esac; shift; done
[ "${SEM_IMAGEM:-0}" = 1 ] && exit 0
[ -n "${SEM_IMAGEM_DEPOIS:-}" ] && [ -f "$FALSO_SVG.n" ] && exit 0
cp "$ultimo" "$saida/$(basename "$ultimo").png"
cp "$ultimo" "$FALSO_SVG"
n=$(($(cat "$FALSO_SVG.n" 2>/dev/null || echo 0) + 1)); echo "$n" >"$FALSO_SVG.n"; cp "$ultimo" "$FALSO_SVG.$n"
X
# sips falso: grava o arquivo de --out e anota os argumentos, sem a pasta temporária.
cat >"$tmp/bin/sips" <<'X'
#!/bin/sh
[ "${FALHAR_SIPS:-0}" = 1 ] && exit 1
for a in "$@"; do printf '%s ' "${a##*/}"; done >>"$FALSO_SVG.sips"; echo >>"$FALSO_SVG.sips"
saida=
while [ $# -gt 0 ]; do case $1 in --out) saida=$2; shift ;; esac; shift; done
[ -n "$saida" ] && : >"$saida"
X
# base64 falso: falha quando pedido; senão repassa ao de verdade.
real=$(command -v base64)
cat >"$tmp/bin/base64" <<X
#!/bin/sh
[ "\${FALHAR_BASE64:-0}" = 1 ] && exit 1
exec "$real" "\$@"
X
chmod +x "$tmp/bin/qlmanage" "$tmp/bin/sips" "$tmp/bin/base64"

# roda [argumentos]: guarda a saída e o status; as variáveis FALHAR_*/SEM_IMAGEM passam por env
roda() {
  rm -f "$tmp"/quadrado.svg.*
  env FALSO_SVG="$tmp/quadrado.svg" PATH="$tmp/bin:$PATH" sh "$script" "$@" >"$tmp/saida.txt" 2>&1
  status=$?
}
roda_com() { # roda_com VAR=valor [argumentos]
  ambiente=$1; shift
  env "$ambiente" FALSO_SVG="$tmp/quadrado.svg" PATH="$tmp/bin:$PATH" sh "$script" "$@" >"$tmp/saida.txt" 2>&1
  status=$?
}
mensagem() { grep -c -- "$1" "$tmp/saida.txt"; }

# Argumentos
roda; confere "$status:$(mensagem 'uso: sh gerar-capa.sh')" "1:1" "sem argumento falha e mostra o uso"
roda "$capa" volume-t extra; confere "$status:$(mensagem 'uso: sh gerar-capa.sh')" "1:1" "três argumentos falham"
roda "$tmp/nao-existe" volume-t; confere "$status:$(mensagem 'pasta da capa inexistente')" "1:1" "pasta da capa inexistente falha"
roda "" volume-t; confere "$status:$(mensagem 'pasta da capa inexistente')" "1:1" "pasta da capa vazia falha"
roda "$capa"; confere "$status:$(mensagem 'nome inválido')" "1:1" "só a pasta da capa, sem o alvo, é nome inválido"
roda "$capa" ../x; confere "$status:$(mensagem 'nome inválido')" "1:1" "../x é nome inválido"
roda "$capa" alternativas/../volume-t; confere "$status:$(mensagem 'nome inválido')" "1:1" "alternativas/../volume é nome inválido"
# No sh do macOS, a faixa a-z de um case aceita maiúscula e letra com acento quando o terminal não está em C
for idioma in C pt_BR.UTF-8; do
  for nome in Volume-T voLume-t volume-ç alternativas/B alternativas/bB alternativas/é; do
    roda_com "LC_ALL=$idioma" "$capa" "$nome"; confere "$status:$(mensagem 'nome inválido')" "1:1" "$idioma: $nome é nome inválido"
  done
  roda_com "LC_ALL=$idioma" "$capa" volume-t; confere "$status" 0 "$idioma: volume-t gera a capa"
done
roda "$capa" alternativas/; confere "$status:$(mensagem 'nome inválido')" "1:1" "alternativas/ sem nome é inválido"
roda "$capa" volume-9; confere "$status:$(mensagem 'sem volume-9/dados.env')" "1:1" "volume inexistente falha"
roda "$capa" alternativas/nao-existe; confere "$status:$(mensagem 'sem alternativas/nao-existe.svg')" "1:1" "alternativa inexistente falha"

# Caso certo, com a pasta da capa como argumento
roda "$capa" volume-t; confere "$status" 0 "gera o volume de teste com a pasta da capa como argumento"
confere "$(grep -c '@@' "$tmp/quadrado.svg")" 0 "nenhuma marca sobra no SVG"
confere "$(grep -c '<text>codigo do volume</text>' "$tmp/quadrado.svg")" 1 "o codigo.svg do volume entra no lugar da marca"
confere "$(grep -c "<rect width=\"2560\" height=\"2560\" fill=\"#102030\"/>" "$tmp/quadrado.svg")" 1 "o fundo do quadrado vem do FUNDO do volume"
confere "$([ -f "$capa/volume-t/capa.jpg" ] && echo sim || echo nao)" sim "grava o capa.jpg dentro da pasta da capa"
confere "$(grep -o 'url(data:font/ttf;base64,[A-Za-z0-9+/=]*)' "$tmp/quadrado.svg" | wc -l | tr -d ' ')" 3 "as três fontes entram embutidas"
rm -f "$capa/volume-t/capa.jpg"

# Sem o argumento, a pasta da capa é a do script (a cópia que o livro guarda)
cp "$script" "$capa/gerar-capa.sh"
env FALSO_SVG="$tmp/quadrado.svg" PATH="$tmp/bin:$PATH" sh "$capa/gerar-capa.sh" volume-t >"$tmp/saida.txt" 2>&1; status=$?
confere "$status:$([ -f "$capa/volume-t/capa.jpg" ] && echo sim || echo nao)" "0:sim" "a cópia no livro usa a pasta onde está"
rm -f "$capa/volume-t/capa.jpg"

# De dentro da pasta da capa, o comando documentado nos livros: o volume é um diretório ao lado do script,
# e o argumento único continua sendo o alvo, nunca a pasta
(cd "$capa" && env FALSO_SVG="$tmp/quadrado.svg" PATH="$tmp/bin:$PATH" sh gerar-capa.sh volume-t >"$tmp/saida.txt" 2>&1); status=$?
confere "$status:$([ -f "$capa/volume-t/capa.jpg" ] && echo sim || echo nao)" "0:sim" "de dentro da pasta da capa, sh gerar-capa.sh volume-t gera a capa"
rm -f "$capa/volume-t/capa.jpg"
mkdir -p "$capa/alternativas/dentro"; printf '%s\n' '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 2560" width="1600" height="2560">' '<text>alt</text>' '</svg>' >"$capa/alternativas/dentro.svg"
(cd "$capa" && env FALSO_SVG="$tmp/quadrado.svg" PATH="$tmp/bin:$PATH" sh gerar-capa.sh alternativas/dentro >"$tmp/saida.txt" 2>&1); status=$?
confere "$status:$([ -f "$capa/alternativas/dentro.jpg" ] && echo sim || echo nao)" "0:sim" "de dentro da pasta da capa, sh gerar-capa.sh alternativas/NOME gera a prévia"
rm -f "$capa/gerar-capa.sh" "$capa/alternativas/dentro.svg" "$capa/alternativas/dentro.jpg"; rmdir "$capa/alternativas/dentro"

# Alternativa com um argumento só, pela cópia no livro
mkdir -p "$capa/alternativas"; printf '%s\n' '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 2560" width="1600" height="2560">' '<text>alt</text>' '</svg>' >"$capa/alternativas/um.svg"
cp "$script" "$capa/gerar-capa.sh"
env FALSO_SVG="$tmp/quadrado.svg" PATH="$tmp/bin:$PATH" sh "$capa/gerar-capa.sh" alternativas/um >"$tmp/saida.txt" 2>&1; status=$?
confere "$status:$([ -f "$capa/alternativas/um.jpg" ] && echo sim || echo nao)" "0:sim" "alternativa com um argumento só usa a pasta do script"
rm -f "$capa/gerar-capa.sh" "$capa/alternativas/um.svg" "$capa/alternativas/um.jpg"

# Caminho com espaço
mkdir -p "$tmp/pasta com espaço"; cp -R "$capa" "$tmp/pasta com espaço/capa"
roda "$tmp/pasta com espaço/capa" volume-t; confere "$status" 0 "pasta da capa com espaço no caminho"

# dados.env
cp "$capa/volume-t/dados.env" "$tmp/dados-original"
sed '/^APOIO=/d' "$tmp/dados-original" >"$capa/volume-t/dados.env"
roda "$capa" volume-t; confere "$status:$(mensagem 'não define APOIO')" "1:1" "dados.env sem uma variável falha e diz qual"
cp "$tmp/dados-original" "$capa/volume-t/dados.env"

# Valor com caracteres especiais
# shellcheck disable=SC2016 # o valor de teste leva $( ) e crase literais, que não devem expandir
sed 's/^TITULO_1=.*/TITULO_1="A \& B <c> $(touch executou) `touch executou`"/' "$tmp/dados-original" >"$capa/volume-t/dados.env"
roda "$capa" volume-t; confere "$status" 0 "valor com &, <, \$ e crase passa"
if [ -e "$PWD/executou" ] || [ -e "$tmp/executou" ]; then achou=executou; else achou=nao; fi
confere "$achou" nao "o dados.env não executa comando"
# shellcheck disable=SC2016 # o texto procurado traz $( ) literal
confere "$([ "$(grep -c 'A &amp; B &lt;c&gt; \$(touch executou)' "$tmp/quadrado.svg")" -ge 1 ] && echo sim || echo nao)" sim "escapa & < > e mantém \$( ) literal"
rm -f executou

# Linha fora do formato e chave desconhecida
{ cat "$tmp/dados-original"; printf 'TITULO_1=sem aspas\n'; } >"$capa/volume-t/dados.env"
roda "$capa" volume-t; confere "$status:$(mensagem 'fora do formato')" "1:1" "linha sem aspas falha"
{ cat "$tmp/dados-original"; printf 'DESCONHECIDA="x"\n'; } >"$capa/volume-t/dados.env"
roda "$capa" volume-t; confere "$status:$(mensagem 'variável desconhecida: DESCONHECIDA')" "1:1" "chave desconhecida falha"
for idioma in C pt_BR.UTF-8; do
  for linha in 'tITULO_1="x"' 'ÉTITULO="x"'; do
    { cat "$tmp/dados-original"; printf '%s\n' "$linha"; } >"$capa/volume-t/dados.env"
    roda_com "LC_ALL=$idioma" "$capa" volume-t; confere "$status:$(mensagem 'fora do formato')" "1:1" "$idioma: $linha não começa por maiúscula sem acento"
  done
done

# Valor que o script recusa: marca própria, @@, aspas duplas e barra invertida dentro, chave com espaço
for caso in 'TITULO_1="@@TITULO_1@@"|tem @@' 'TITULO_1="a @@ b"|tem @@' 'TITULO_1="a "b" c"|aspas duplas dentro' 'TITULO_1="a\\nb"|barra invertida' 'LINHA_TOPO SAGA="x"|variável desconhecida'; do
  linha=${caso%%|*}; esperado=${caso#*|}
  sed '/^TITULO_1=/d' "$tmp/dados-original" >"$capa/volume-t/dados.env"
  printf '%s\n' "$linha" >>"$capa/volume-t/dados.env"
  roda "$capa" volume-t; confere "$status:$(mensagem "$esperado")" "1:1" "recusa $linha"
done
cp "$tmp/dados-original" "$capa/volume-t/dados.env"

# Modelo
cp "$capa/modelo.svg" "$tmp/modelo-original"
sed '1s/.*/<svg xmlns="http:\/\/www.w3.org\/2000\/svg">/' "$tmp/modelo-original" >"$capa/modelo.svg"
roda "$capa" volume-t; confere "$status:$(mensagem 'primeira linha')" "1:1" "primeira linha do modelo alterada falha"
sed 's/@@APOIO@@/@@APOIO_ERRADO@@/' "$tmp/modelo-original" >"$capa/modelo.svg"
roda "$capa" volume-t; confere "$status:$(mensagem 'marca @@APOIO_ERRADO@@')" "1:1" "marca desconhecida no modelo falha"
cp "$tmp/modelo-original" "$capa/modelo.svg"

# Fonte ausente e ferramenta que falha: nada disso sai com 0
mv "$capa/fontes/Inter.ttf" "$tmp/Inter.ttf"
roda "$capa" volume-t; confere "$status:$(mensagem 'sem fontes/Inter.ttf')" "1:1" "fonte ausente falha e diz qual"
mv "$tmp/Inter.ttf" "$capa/fontes/Inter.ttf"
roda_com FALHAR_BASE64=1 "$capa" volume-t; confere "$status:$(mensagem 'o base64 falhou')" "1:1" "base64 que falha reprova, e a capa não sai sem a fonte"
rm -f "$capa/volume-t/capa.jpg"
roda_com FALHAR_QLMANAGE=1 "$capa" volume-t; confere "$status" 1 "qlmanage que falha reprova"
confere "$([ -f "$capa/volume-t/capa.jpg" ] && echo sim || echo nao)" nao "qlmanage que falha não deixa capa.jpg"
roda_com SEM_IMAGEM=1 "$capa" volume-t; confere "$status:$(mensagem 'não gerou a imagem')" "1:1" "qlmanage sem imagem reprova"
roda_com FALHAR_SIPS=1 "$capa" volume-t; confere "$status" 1 "sips que falha reprova"

# Alternativa: SVG completo, sem dados.env; o fundo do quadrado é preto
printf '%s\n' '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 2560" width="1600" height="2560">' '<style>@font-face{src:url(../fontes/SourceSerif4.ttf)}' '@font-face{src:url(../fontes/Inter.ttf)}' '@font-face{src:url(../fontes/JetBrainsMono.ttf)}</style>' '<text x="1" y="1">x</text>' '</svg>' >"$capa/alternativas/teste.svg"
roda "$capa" alternativas/teste; confere "$status" 0 "gera a prévia de uma alternativa"
for fonte in SourceSerif4 Inter JetBrainsMono; do
  confere "$(grep -cF "url(data:font/ttf;base64,$(base64 <"$capa/fontes/$fonte.ttf"))" "$tmp/quadrado.svg")" 1 "a alternativa leva a fonte $fonte embutida"
done
confere "$(grep -c 'fill="#000000"/>' "$tmp/quadrado.svg")" 1 "a alternativa usa o fundo preto do quadrado"
confere "$([ -f "$capa/alternativas/teste.jpg" ] && echo sim || echo nao)" sim "grava a prévia da alternativa"

# Os três modelos da capa dos volumes novos
modelos="$raiz/codigos-fontes/testes-de-livro"
novo="$tmp/novo"
mkdir -p "$novo/volume-t" "$novo/fontes"
cp "$modelos/modelo-da-capa.svg" "$novo/modelo.svg"
cp "$capa/fontes/SourceSerif4.ttf" "$novo/fontes/"
cat >"$novo/volume-t/dados.env" <<'X'
COLECAO_NUMERO="1"
LINHA_TOPO="A ORIGEM"
SAGA_NUMERO="2"
SAGA="HISTÓRIAS DA COMPUTAÇÃO"
VOLUME="94"
TITULO_1="Título um"
TITULO_2="Título dois"
TAMANHO_TITULO="211"
TAMANHO_SAGA="37"
APOIO="Apoio um"
APOIO_2="Apoio & dois"
AUTOR="Autora"
FUNDO="#17120b"
CONTRA_TITULO_1="Chamada um"
CONTRA_TITULO_2="Chamada & dois"
CONTRA_TEXTO_1="Um parágrafo da contracapa que passa de quarenta letras e por isso quebra."
CONTRA_TEXTO_2="Segundo & último."
PAGINAS="200"
X
printf '<circle r="7"/>\n' >"$novo/volume-t/desenho.svg"
cp "$novo/volume-t/dados.env" "$tmp/novo.env"
peca() { cat "$tmp/quadrado.svg.$1"; } # o SVG da peça, pela ordem em que saiu
arquivos() { (cd "$novo/volume-t" && for a in *.jpg *.pdf; do [ -f "$a" ] && printf '%s ' "$a"; done); rm -f "$novo"/volume-t/*.jpg "$novo"/volume-t/*.pdf; }
com() { # com DADO=valor...: o dados.env certo com esses dados trocados
  cp "$tmp/novo.env" "$novo/volume-t/dados.env"
  for par in "$@"; do
    grep -v "^${par%%=*}=" "$novo/volume-t/dados.env" >"$tmp/t"; printf '%s="%s"\n' "${par%%=*}" "${par#*=}" >>"$tmp/t"
    cp "$tmp/t" "$novo/volume-t/dados.env"
  done
}

# Só com o modelo.svg sai só a capa digital, e nenhum dado da contracapa nem do impresso é pedido
sed '/^CONTRA_/d; /^PAGINAS=/d' "$tmp/novo.env" >"$novo/volume-t/dados.env"
roda "$novo" volume-t; confere "$status:$(arquivos)" "0:capa.jpg " "só com o modelo da capa sai só a capa digital"
confere "$(grep -c '@@' "$tmp/quadrado.svg")" 0 "a capa digital sai sem marca sobrando"
confere "$(peca 1 | grep -c '^<rect width="1600" height="2560" fill="#17120b"/>$')" 1 "o fundo é a cor da coleção"
confere "$(peca 1 | grep -A 1 'stroke-linecap="round"' | tail -n 1)" '<circle r="7"/>' "o desenho entra no lugar dele"
for texto in "COLEÇÃO 1: A ORIGEM" "Apoio um" "Apoio &amp; dois" "SAGA 2: HISTÓRIAS DA COMPUTAÇÃO" Autora VOL. 94; do
  confere "$(peca 1 | grep -c "^<text .*>$texto</text>$")" 1 "a capa traz o texto $texto"
done
confere "$(peca 1 | grep -c '^\.titulo{font-size:211px;')$(peca 1 | grep -c '^\.saga{font-size:37px;')" 11 "título e saga usam os tamanhos do dados.env"
confere "$(peca 1 | grep -c ' display="inline">')" 1 "com o número, o selo aparece"
com "VOLUME= "; roda "$novo" volume-t; confere "$status:$(peca 1 | grep -c ' display="none">')" "0:1" "sem a confirmação do número, o selo não aparece"
com "VOLUME=VOLUME 94"; roda "$novo" volume-t; confere "$status:$(mensagem 'VOLUME é só o número')" "1:1" "VOLUME com palavra falha"
com "LINHA_TOPO=ABCDEFGHIJKL ÇÃOÇÃOÇÃOÇÃO "; roda "$novo" volume-t; confere "$(peca 1 | grep -c '>COLEÇÃO 1: ABCDEFGHIJKL ÇÃOÇÃOÇÃOÇÃO </text>')" 1 "nome de coleção com 26 letras fica numa linha, contando letra e não byte"
com "LINHA_TOPO=A INTELIGÊNCIA ARTIFICIAL E OS ROBÔS"; roda "$novo" volume-t
confere "$(peca 1 | grep -c '<tspan x="800" dy="-32">COLEÇÃO 1: A INTELIGÊNCIA</tspan><tspan x="800" dy="62">ARTIFICIAL E OS ROBÔS</tspan>')" 1 "nome de coleção longo quebra no espaço mais perto do meio"
com "LINHA_TOPO=PESQUISA & ENSINO"; roda "$novo" volume-t; confere "$(peca 1 | grep -c ">COLEÇÃO 1: PESQUISA &amp; ENSINO</text>")" 1 "nome de coleção com & numa linha só"
for dado in COLECAO_NUMERO SAGA_NUMERO; do
  for valor in "dois" " "; do com "$dado=$valor"; roda "$novo" volume-t; confere "$status:$(mensagem "$dado é um número inteiro")" "1:1" "$dado com \"$valor\" falha"; done
done
cp "$tmp/novo.env" "$novo/volume-t/dados.env"
rm "$novo/volume-t/desenho.svg"; roda "$novo" volume-t; confere "$status:$(mensagem 'sem volume-t/desenho.svg')" "1:1" "sem o desenho falha"
: >"$novo/volume-t/desenho.svg"; roda "$novo" volume-t; confere "$status:$(mensagem 'ou ele está vazio')" "1:1" "desenho vazio falha"
printf '<svg><circle r="7"/></svg>\n' >"$novo/volume-t/desenho.svg"; roda "$novo" volume-t; confere "$status:$(mensagem 'sem a marca <svg>')" "1:1" "desenho com a marca svg falha"
printf '<circle r="7"/>\n' >"$novo/volume-t/desenho.svg"
roda_com FALHAR_BASE64=1 "$novo" volume-t; confere "$status" 1 "base64 que falha reprova também no modelo novo"

# Com os três modelos saem as sete peças
cp "$modelos/modelo-da-contracapa.svg" "$modelos/modelo-da-capa-aberta.svg" "$novo/"
rm -f "$novo"/volume-t/*.jpg
roda "$novo" volume-t
confere "$status:$(arquivos)" "0:capa.jpg contracapa.jpg impressa-aberta-linhas.jpg impressa-contracapa.jpg impressa-frente.jpg impressa-lombada.jpg impressa-aberta.pdf " "com os três modelos saem as sete peças"
confere "$(cat "$tmp"/quadrado.svg.[1-7] | grep -c '@@')" 0 "nenhuma peça sai com marca sobrando"
confere "$(grep -c . "$tmp/quadrado.svg.n"):$(cat "$tmp/quadrado.svg.n")" "1:7" "cada peça é desenhada uma vez"
confere "$(grep '^-c' "$tmp/quadrado.svg.sips" | cut -d ' ' -f 2,3 | tr '\n' ';')" "2560 1600;2560 1920;2556 3724;2556 3724;2482 1750;2482 150;2482 1750;" "os tamanhos das peças, em pixels, com 200 páginas"
confere "$(grep -c '^-s dpiWidth 300 -s dpiHeight 300 -s format pdf .*impressa-aberta.pdf $' "$tmp/quadrado.svg.sips")" 1 "a capa aberta sai em PDF, a 300 pontos por polegada"
confere "$(peca 2 | grep -c '<tspan x="800" dy="0">Um parágrafo da contracapa que passa</tspan><tspan x="800" dy="1.48em">de quarenta letras e por isso quebra.</tspan><tspan x="800" dy="2.4em">Segundo &amp; último.</tspan>')$(peca 2 | grep -c '>Chamada &amp; dois</text>')" 11 "a contracapa traz a chamada e os parágrafos quebrados e equilibrados"
confere "$(peca 2 | grep -c 'desenho\|<circle r="7"/>')" 0 "a contracapa não repete o desenho"
confere "$(peca 1 | grep -c 'width="1600" height="2560" viewBox="0 0 1600 2560"')$(peca 2 | grep -c 'width="1920" height="2560" viewBox="-160 0 1920 2560"')" 11 "a contracapa digital sai mais larga que a capa, com 160 px de fundo de cada lado"
confere "$(peca 3 | grep -c '^<g display="none" fill="none"')$(peca 4 | grep -c '^<g display="inline" fill="none"')$(peca 5 | grep -c '^<g display="none" fill="none"')$(peca 6 | grep -c '^<g display="none" fill="none"')$(peca 7 | grep -c '^<g display="none" fill="none"')" 11111 "as linhas de dobra e de corte só aparecem na peça de conferir"
confere "$(peca 3 | grep -c 'viewBox="-34.31 -34.31 3405.83 2338.25"')$(peca 5 | grep -c 'viewBox="1737.22 0 1600 2269.64"')$(peca 6 | grep -c 'viewBox="1600 0 137.22 2269.64"')$(peca 7 | grep -c 'viewBox="0 0 1600 2269.64"')" 1111 "cada peça impressa é a parte certa da capa aberta, com a sangria só na aberta"
lombada() { # título, selo, tamanho do título, do autor e do selo na lombada, com PAGINAS=$1 e os dados seguintes trocados
  com "PAGINAS=$1"; [ -z "${2:-}" ] || com "PAGINAS=$1" "$2"
  roda "$novo" volume-t; [ "$status" = 0 ] || { echo "erro $status"; return; }
  peca 3 | awk '/rotate\(90\)/ { t = /inline/ ? "titulo" : "vazia" } /translate\(0 150\)/ { s = /inline/ ? "selo" : "sem-selo" }
    /text-anchor:start/ { a = $0; sub(/.*font-size:/, "", a) } /text-anchor:end/ { b = $0; sub(/.*font-size:/, "", b) } /translate\(0 150\)/ { e = $0; sub(/.*scale\(/, "", e); sub(/\).*/, "", e) } END { print t, s, a + 0, b + 0, e }'
}
confere "$(lombada 93)" "vazia sem-selo 26 26 0.350" "com 93 páginas a lombada fica vazia"
confere "$(lombada 94)" "titulo sem-selo 27 27 0.350" "com 94 páginas entram o título e o autor, na letra mínima da KDP"
confere "$(lombada 189)" "titulo sem-selo 56 36 0.350" "com 189 páginas ainda não cabe o selo"
confere "$(lombada 190)" "titulo selo 56 36 0.350" "com 190 páginas entra o selo"
confere "$(lombada 776)" "titulo selo 110 71 0.700" "a letra da lombada cresce com ela, até um limite"
confere "$(lombada 300 'VOLUME= ')" "titulo sem-selo 93 60 0.558" "sem o número confirmado a lombada não tem selo"
confere "$(lombada 300 'TITULO_2=da Computação Confiável e dos Sistemas de Tempo Real')" "titulo selo 43 34 0.558" "título longo diminui para caber na lombada, e o autor o acompanha"
for paginas in 23 777; do com "PAGINAS=$paginas"; roda "$novo" volume-t; confere "$status:$(mensagem 'PAGINAS vai de 24 a 776')" "1:1" "$paginas páginas falha"; done
for paginas in 24 776; do com "PAGINAS=$paginas"; roda "$novo" volume-t; confere "$status" 0 "$paginas páginas passa"; done
com "TITULO_1= " "TITULO_2=da Computação Confiável e dos Sistemas de Tempo Real"; roda "$novo" volume-t; curto=$(peca 3 | grep -c "font-size:55px"); confere "$curto" 1 "título de uma linha só não perde tamanho pelo espaço da outra"
com "TITULO_1=da Computação Confiável e dos Sistemas de Tempo Real" "TITULO_2= "; roda "$novo" volume-t; curto=$(peca 3 | grep -c "font-size:55px"); confere "$curto" 1 "nem com a segunda linha em branco"
cp "$tmp/novo.env" "$novo/volume-t/dados.env"; rm -f "$tmp"/quadrado.svg.*; roda_com SEM_IMAGEM_DEPOIS=1 "$novo" volume-t; confere "$status:$(mensagem "o Quick Look não gerou a imagem")" "1:1" "Quick Look que falha na segunda peça não repete a imagem da primeira"
com "PAGINAS=muitas"; roda "$novo" volume-t; confere "$status:$(mensagem 'PAGINAS é um número inteiro')" "1:1" "PAGINAS com palavra falha"
arquivos >/dev/null
com "PAGINAS= "; roda "$novo" volume-t; confere "$status:$(mensagem 'sem PAGINAS: as peças do livro impresso ficam'):$(arquivos)" "0:1:capa.jpg contracapa.jpg " "sem o número de páginas saem só as duas peças digitais, com aviso"
grep -v '^PAGINAS=' "$tmp/novo.env" >"$novo/volume-t/dados.env"; roda "$novo" volume-t; confere "$status:$(mensagem 'não define PAGINAS')" "1:1" "com a capa aberta, PAGINAS é obrigatório"
com "CONTRA_TEXTO_1= "; roda "$novo" volume-t; confere "$status:$(mensagem 'o texto da contracapa (CONTRA_TEXTO_1) está em branco')" "1:1" "contracapa sem texto falha"
com "CONTRA_TEXTO_2= "; roda "$novo" volume-t; confere "$status:$(peca 2 | grep -c '2.4em')" "0:0" "contracapa de um parágrafo só passa"
for dado in CONTRA_TEXTO_1 CONTRA_TEXTO_2; do
  grep -v "^$dado=" "$tmp/novo.env" >"$novo/volume-t/dados.env"; roda "$novo" volume-t; confere "$status:$(mensagem "não define $dado")" "1:1" "com a contracapa, $dado é obrigatório"
done
com "CONTRA_TEXTO_1=ççççççççççççççççççç aaaaaaaaaaaaaaaaaaaa"; roda "$novo" volume-t; confere "$(peca 2 | grep -c 'dy="0">ççççççççççççççççççç aaaaaaaaaaaaaaaaaaaa</tspan>')" 1 "linha da contracapa com 40 letras não quebra"
com "CONTRA_TEXTO_1=ççççççççççççççççççç aaaaaaaaaaaaaaaaaaaaa"; roda "$novo" volume-t; confere "$(peca 2 | grep -c 'dy="0">ççççççççççççççççççç</tspan>')" 1 "com 41 letras quebra"
linha40="aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
cinco="$linha40 $linha40 $linha40 $linha40 $linha40"
com "CONTRA_TEXTO_1=$cinco" "CONTRA_TEXTO_2=$cinco"; roda "$novo" volume-t; confere "$status" 0 "contracapa com 10 linhas passa"
com "CONTRA_TEXTO_1=$cinco a" "CONTRA_TEXTO_2=$cinco"; roda "$novo" volume-t; confere "$status:$(mensagem 'dá 11 linhas')" "1:1" "contracapa com 11 linhas falha"
cp "$tmp/novo.env" "$novo/volume-t/dados.env"
for modelo in modelo-da-contracapa modelo-da-capa-aberta; do
  sed '1s/width="[0-9]*"/width="9"/' "$modelos/$modelo.svg" >"$novo/$modelo.svg"
  roda "$novo" volume-t; confere "$status:$(mensagem "primeira linha de $modelo.svg")" "1:1" "primeira linha do $modelo alterada falha"
  sed 's/@@CONTRA_TEXTO@@/@@OUTRA@@/' "$modelos/$modelo.svg" >"$novo/$modelo.svg"
  roda "$novo" volume-t; confere "$status:$(mensagem "$modelo.svg tem a marca @@OUTRA@@")" "1:1" "marca desconhecida no $modelo falha"
  cp "$modelos/$modelo.svg" "$novo/"
done
rm "$novo/modelo-da-contracapa.svg" "$novo/modelo-da-capa-aberta.svg"

for tamanho in 21.5 grande; do
  for dado in TAMANHO_TITULO TAMANHO_SAGA; do
    sed "s/^$dado=.*/$dado=\"$tamanho\"/" "$tmp/novo.env" >"$novo/volume-t/dados.env"
    roda "$novo" volume-t; confere "$status:$(mensagem "$dado é um número inteiro")" "1:1" "$dado com $tamanho falha"
  done
done
for dado in APOIO_2 VOLUME; do
  sed "/^$dado=/d" "$tmp/novo.env" >"$novo/volume-t/dados.env"
  roda "$novo" volume-t; confere "$status:$(mensagem "não define $dado")" "1:1" "dado que o modelo usa continua obrigatório: $dado"
done
sed 's/^APOIO=.*/APOIO="  "/' "$tmp/novo.env" >"$novo/volume-t/dados.env"
roda "$novo" volume-t; confere "$status:$(mensagem 'o subtítulo (APOIO) está em branco')" "1:1" "livro sem subtítulo falha"
sed 's/^TITULO_[12]=.*//' "$tmp/novo.env" >"$tmp/sem-titulo.env"
{ cat "$tmp/sem-titulo.env"; printf 'TITULO_1=" "\nTITULO_2=" "\n'; } >"$novo/volume-t/dados.env"
roda "$novo" volume-t; confere "$status:$(mensagem 'o título está em branco')" "1:1" "livro sem título falha"
{ cat "$tmp/sem-titulo.env"; printf 'TITULO_1=" "\nTITULO_2="Ábaco"\n'; } >"$novo/volume-t/dados.env"
roda "$novo" volume-t; confere "$status" 0 "título de uma linha, na segunda, passa"
{ cat "$tmp/sem-titulo.env"; printf 'TITULO_1="Ábaco"\nTITULO_2=" "\n'; } >"$novo/volume-t/dados.env"
roda "$novo" volume-t; confere "$status" 0 "título de uma linha, na primeira, passa"
sed 's/^APOIO_2=.*/APOIO_2=" "/' "$tmp/novo.env" >"$novo/volume-t/dados.env"
roda "$novo" volume-t; confere "$status" 0 "subtítulo de uma linha passa"
cp "$novo/modelo.svg" "$tmp/modelo-novo"
sed 's/@@APOIO@@//' "$tmp/modelo-novo" >"$novo/modelo.svg"
sed '/^APOIO=/d' "$tmp/novo.env" >"$novo/volume-t/dados.env"
roda "$novo" volume-t; confere "$status" 0 "marca de nome parecido não torna o dado obrigatório"
cp "$tmp/modelo-novo" "$novo/modelo.svg"
cp "$tmp/novo.env" "$novo/volume-t/dados.env"
rm -f "$novo/fontes/SourceSerif4.ttf"
roda "$novo" volume-t; confere "$status:$(mensagem 'sem fontes/SourceSerif4.ttf')" "1:1" "a fonte que o modelo usa continua obrigatória"
sed 's/@@FONTE_SERIF@@//' "$tmp/modelo-novo" >"$novo/modelo.svg"
roda "$novo" volume-t; confere "$status" 0 "modelo sem a fonte serifada não a exige"

# FUNDO é obrigatório mesmo sem marca no modelo: ele pinta o quadrado da exportação
sed 's/@@FUNDO@@/#000000/g' "$tmp/modelo-original" >"$capa/modelo.svg"
sed '/^FUNDO=/d' "$tmp/dados-original" >"$capa/volume-t/dados.env"
roda "$capa" volume-t; confere "$status:$(mensagem 'não define FUNDO')" "1:1" "sem FUNDO falha, mesmo sem a marca no modelo"
cp "$tmp/modelo-original" "$capa/modelo.svg"; cp "$tmp/dados-original" "$capa/volume-t/dados.env"

# Modelo com código continua a exigir o codigo.svg e cada fonte que usa
mv "$capa/volume-t/codigo.svg" "$tmp/codigo.svg"
roda "$capa" volume-t; confere "$status:$(mensagem 'sem volume-t/codigo.svg')" "1:1" "modelo com a marca do código falha sem o codigo.svg"
mv "$tmp/codigo.svg" "$capa/volume-t/codigo.svg"
mv "$capa/fontes/JetBrainsMono.ttf" "$tmp/mono.ttf"
roda "$capa" volume-t; confere "$status:$(mensagem 'sem fontes/JetBrainsMono.ttf')" "1:1" "a fonte do código continua obrigatória no modelo que a usa"
mv "$tmp/mono.ttf" "$capa/fontes/JetBrainsMono.ttf"

# Sem o qlmanage: só vale onde o sistema não tem o de verdade (o Linux do CI); no macOS o caso não afirma nada
rm -f "$tmp/bin/qlmanage"
mkdir -p "$tmp/sem-ql"; cp "$tmp/bin/sips" "$tmp/sem-ql/"
env FALSO_SVG="$tmp/quadrado.svg" PATH="$tmp/sem-ql:/usr/bin:/bin" sh "$script" "$capa" volume-t >"$tmp/saida.txt" 2>&1
status=$?
if ! command -v qlmanage >/dev/null 2>&1 || [ "$(uname)" != Darwin ]; then
  confere "$status:$(mensagem 'qlmanage não encontrado')" "1:1" "sem qlmanage falha e diz que exige macOS"
fi

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
