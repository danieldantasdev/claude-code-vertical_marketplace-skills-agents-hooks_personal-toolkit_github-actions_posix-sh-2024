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
cp "$ultimo" "$saida/$(basename "$ultimo").png"
cp "$ultimo" "$FALSO_SVG"
X
# sips falso: grava o arquivo de --out e não faz mais nada.
cat >"$tmp/bin/sips" <<'X'
#!/bin/sh
[ "${FALHAR_SIPS:-0}" = 1 ] && exit 1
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
roda "$capa" Volume-T; confere "$status:$(mensagem 'nome inválido')" "1:1" "maiúscula é nome inválido"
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

# O modelo da capa dos volumes novos: a arte é uma imagem, e só valem os dados, a arte e a fonte que ele usa
novo="$tmp/novo"
mkdir -p "$novo/volume-t" "$novo/fontes"
cp "$raiz/codigos-fontes/testes-de-livro/modelo-da-capa.svg" "$novo/modelo.svg"
cp "$capa/fontes/SourceSerif4.ttf" "$novo/fontes/"
cat >"$novo/volume-t/dados.env" <<'X'
LINHA_TOPO="A ORIGEM"
SAGA="HISTÓRIAS DA COMPUTAÇÃO"
VOLUME=" "
TITULO_1="Título um"
TITULO_2="Título dois"
TAMANHO_TITULO="211"
TAMANHO_SAGA="37"
APOIO="Apoio um"
APOIO_2="Apoio & dois"
AUTOR="Autora"
FUNDO="#17120b"
X
printf 'imagem jpg' >"$novo/volume-t/gravura.jpg"
printf 'O pedido inteiro\n' >"$novo/volume-t/gravura.md"
cp "$novo/volume-t/dados.env" "$tmp/novo.env"
roda "$novo" volume-t; confere "$status:$(grep -c '@@' "$tmp/quadrado.svg")" "0:0" "o modelo da capa gera sem codigo.svg, sem as outras fontes e sem marca sobrando"
confere "$(grep -cF "href=\"data:image/jpeg;base64,$(printf 'imagem jpg' | base64)\"" "$tmp/quadrado.svg")" 1 "a gravura.jpg entra embutida"
confere "$(grep -cxF '<rect width="1600" height="1210" fill="#17120b"/>' "$tmp/quadrado.svg")" 1 "o alto da capa usa a cor da coleção"
for texto in "COLEÇÃO: A ORIGEM" "Apoio um" "Apoio &amp; dois" "SAGA: HISTÓRIAS DA COMPUTAÇÃO" Autora; do
  confere "$(grep -c "^<text x=.*>$texto</text>$" "$tmp/quadrado.svg")" 1 "a capa traz o texto $texto"
done
for linha in "-.35em:um" ".7em:dois"; do
  confere "$(grep -cF "<text x=\"800\" y=\"650\" dy=\"${linha%:*}\" class=\"topo\" style=\"font-size:211px;font-weight:800\">Título ${linha#*:}</text>" "$tmp/quadrado.svg")" 1 "a linha ${linha#*:} do título tem o tamanho do dados.env e posição própria"
done
confere "$(grep -c 'font-size:37px.*>SAGA: HISTÓRIAS DA COMPUTAÇÃO</text>$' "$tmp/quadrado.svg")" 1 "a saga usa o tamanho do dados.env"
confere "$(grep -c '^<text x="1480" y="2500".*> </text>$' "$tmp/quadrado.svg")" 1 "sem a confirmação, o lugar do número fica vazio"

printf 'imagem png' >"$novo/volume-t/gravura.png"
roda "$novo" volume-t; confere "$status:$(mensagem 'deixe só a escolhida')" "1:1" "duas gravuras falham"
rm -f "$novo/volume-t/gravura.jpg"
roda "$novo" volume-t; confere "$status:$(grep -cF "href=\"data:image/png;base64,$(printf 'imagem png' | base64)\"" "$tmp/quadrado.svg")" "0:1" "a gravura.png entra embutida, com o tipo dela"
roda_com FALHAR_BASE64=1 "$novo" volume-t; confere "$status" 1 "base64 que falha reprova também no modelo novo"
mv "$novo/volume-t/gravura.png" "$tmp/gravura.png"
roda "$novo" volume-t; confere "$status:$(mensagem 'sem volume-t/gravura.png nem volume-t/gravura.jpg')" "1:1" "sem a gravura falha"
mv "$tmp/gravura.png" "$novo/volume-t/gravura.png"
cp "$raiz/codigos-fontes/testes-de-livro/modelo-da-gravura.md" "$novo/volume-t/gravura.md"
roda "$novo" volume-t; confere "$status:$(mensagem 'campo por preencher')" "1:1" "gravura.md copiado do modelo e não preenchido falha"
printf '| Gerada em | (preencher a data) |\n' >"$novo/volume-t/gravura.md"
roda "$novo" volume-t; confere "$status:$(mensagem 'campo por preencher')" "1:1" "um campo só por preencher já falha"
rm -f "$novo/volume-t/gravura.md"
roda "$novo" volume-t; confere "$status:$(mensagem 'sem volume-t/gravura.md')" "1:1" "sem o pedido da gravura falha"
: >"$novo/volume-t/gravura.md"
roda "$novo" volume-t; confere "$status:$(mensagem 'sem volume-t/gravura.md')" "1:1" "pedido da gravura vazio falha"
printf 'O pedido inteiro\n' >"$novo/volume-t/gravura.md"
while IFS= read -r linha; do
  confere "$(grep -cxF -- "$linha" "$raiz/codigos-fontes/testes-de-livro/modelo-da-gravura.md")" 1 "o modelo-da-gravura.md traz: $linha"
done <<'X'
| Arquivo | (preencher: `gravura.png` ou `gravura.jpg`) |
| Gerada em | (preencher a data) |
| Ferramenta | (preencher: o notebook e o destino escolhido nele) |
| Gerador de imagens | (preencher: o nome dele e a versão da biblioteca que o roda) |
| Tamanho pedido | (preencher: largura x altura, em pixels) |
| Semente | (preencher: a da imagem escolhida) |
| Outros ajustes | (preencher: os que a ferramenta usa, como o número de passos, ou "nenhum") |
(preencher: o texto inteiro, como foi colado na ferramenta)
X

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
