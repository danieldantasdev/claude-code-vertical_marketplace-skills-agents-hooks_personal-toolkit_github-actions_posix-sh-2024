#!/bin/sh
# Gera as peças da capa de um volume a partir dos modelos da pasta da capa, dos dados do volume (dados.env)
# e do desenho dele, ou a prévia de uma capa alternativa (alternativas/NOME.svg, SVG completo, sem dados.env):
#   modelo.svg                    capa.jpg, a capa digital (1600 x 2560 px)
#   modelo-da-contracapa.svg      contracapa.jpg, a contracapa digital (1920 x 2560 px: a proporção da tela do
#                                 Kindle E-reader, com 160 px de fundo de cada lado do modelo)
#   modelo-da-capa-aberta.svg     impressa-aberta.pdf, a capa do livro impresso, que vai para a gráfica;
#                                 impressa-aberta-linhas.jpg, a mesma, com as linhas de dobra e de corte, só
#                                 para conferir; e impressa-frente.jpg, impressa-lombada.jpg e
#                                 impressa-contracapa.jpg, já cortadas
# O modelo.svg é obrigatório; sem um dos outros dois, as peças dele não saem. As impressas são em A5, em papel
# creme, a 300 pontos por polegada, e esperam o número de páginas (PAGINAS) no dados.env.
# O desenho é o que o modelo pede: com a marca @@DESENHO@@, desenho.svg da pasta do volume, com os elementos
# de uma área de 1000 x 800, que o modelo põe no lugar; com a marca @@CODIGO@@, codigo.svg, já na posição.
# Uso: sh gerar-capa.sh [pasta-da-capa] volume-2
#      sh gerar-capa.sh [pasta-da-capa] alternativas/b-desenho-tecnico
# A pasta da capa (os modelos, fontes/, volume-N/ e alternativas/) é o primeiro argumento; sem ele, é a
# pasta onde está o script (a cópia que cada livro guarda em codigos-fontes/capa/); com um argumento só,
# ele é sempre o alvo, mesmo que exista um diretório com esse nome. A fonte única deste
# script é o repositório central (ADR013): o livro guarda uma cópia igual, e a regra 9 de arquitetura
# de livro (regra-09-capa.sh) confere a igualdade.
# Exige macOS (qlmanage e sips); as fontes que o modelo usa são embutidas no SVG antes da exportação.
# A capa alternativa pede sempre as três: Source Serif 4, Inter e JetBrains Mono.
# dados.env não é executado: o script lê uma linha CHAVE="valor" por vez (o valor fica entre aspas
# duplas) e recusa a linha fora desse formato, a chave que não conhece e o valor com aspas duplas,
# barra invertida ou @@ (o awk trata a barra como escape, e @@ é o delimitador das marcas). Só são
# exigidos a cor FUNDO, o título e as variáveis que têm marca nos modelos.
# Os modelos só podem ter as marcas @@NOME@@ que o script troca; marca nova ou com erro de
# digitação para o script, em vez de sair na capa.
set -eu
export LC_ALL=C # em UTF-8, a faixa a-z de um case do sh do macOS aceita maiúscula e letra com acento

[ $# -ge 1 ] && [ $# -le 2 ] || { echo "uso: sh gerar-capa.sh [pasta-da-capa] volume-2 | sh gerar-capa.sh [pasta-da-capa] alternativas/NOME" >&2; exit 1; }
if [ $# -eq 2 ]; then
  [ -n "$1" ] && [ -d "$1" ] || { echo "pasta da capa inexistente: $1" >&2; exit 1; }
  dir=$(CDPATH='' cd -- "$1" && pwd)
  alvo=$2
else
  dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
  alvo=$1
fi
case $alvo in
  alternativas/*) modo=alternativa; nome=${alvo#alternativas/} ;;
  *) modo=volume; nome=$alvo ;;
esac
case $nome in
  ''|*[!a-z0-9-]*) echo "nome inválido: use letras minúsculas, números e hífen" >&2; exit 1 ;;
esac

variaveis="LINHA_TOPO SAGA VOLUME TITULO_1 TITULO_2 TAMANHO_TITULO TAMANHO_SAGA APOIO APOIO_2 AUTOR FUNDO TINTA DESTAQUE FILETE REALCE COMENTARIO NUMERO COLECAO_NUMERO SAGA_NUMERO PAGINAS CONTRA_TITULO_1 CONTRA_TITULO_2 CONTRA_TEXTO_1 CONTRA_TEXTO_2"
# As marcas que o script calcula a partir dos dados
calculadas="COLECAO CONTRA_TEXTO VER_SELO VER_SELO_LOMBADA VER_LOMBADA VER_LINHAS X_LOMBADA X_FRENTE Y_LOMBADA LARGURA_CORTADA TAMANHO_LOMBADA TAMANHO_AUTOR ESCALA_SELO"
marcas=""
usa() { case " $marcas " in *" $1 "*) return 0 ;; esac; return 1; } # usa <marca>: algum modelo a tem?

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

if [ "$modo" = alternativa ]; then
  svg="$dir/alternativas/$nome.svg"
  [ -f "$svg" ] || { echo "sem alternativas/$nome.svg" >&2; exit 1; }
  saida="$dir/alternativas/$nome.jpg"
else
  volume=$nome
  [ -f "$dir/$volume/dados.env" ] || { echo "sem $volume/dados.env" >&2; exit 1; }
  saida="$dir/$volume/capa.jpg"

  for variavel in $variaveis; do eval "$variavel="; done
  while IFS= read -r linha || [ -n "$linha" ]; do
    case $linha in
      ''|'#'*) continue ;;
      [A-Z]*=\"*\") ;;
      *) echo "$volume/dados.env: linha fora do formato CHAVE=\"valor\": $linha" >&2; exit 1 ;;
    esac
    chave=${linha%%=*}
    case $chave in
      *[!A-Z0-9_]*) echo "$volume/dados.env: variável desconhecida: $chave" >&2; exit 1 ;;
    esac
    case " $variaveis " in
      *" $chave "*) ;;
      *) echo "$volume/dados.env: variável desconhecida: $chave" >&2; exit 1 ;;
    esac
    valor=${linha#*=\"}
    valor=${valor%\"}
    case $valor in
      *\"*) echo "$volume/dados.env: $chave tem aspas duplas dentro do valor" >&2; exit 1 ;;
      *\\*) echo "$volume/dados.env: $chave tem barra invertida (o awk a trataria como escape)" >&2; exit 1 ;;
      *@@*) echo "$volume/dados.env: $chave tem @@, que é o delimitador das marcas do modelo" >&2; exit 1 ;;
    esac
    eval "$chave=\$valor"
  done < "$dir/$volume/dados.env"
fi

linha_raiz='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 2560" width="1600" height="2560">'
linha_aberta='<svg xmlns="http://www.w3.org/2000/svg" viewBox="-35 -35 3407 2340" width="3407" height="2340">'
conferir_raiz() { # conferir_raiz <arquivo> <primeira linha esperada>
  [ "$(head -n 1 "$1")" = "$2" ] || { echo "a primeira linha de $(basename "$1") mudou; ajuste o script" >&2; exit 1; }
}
contracapa=""
aberta=""
x_lombada=""; x_frente=""; y_lombada=""; largura_cortada=""; largura_lombada=""; largura_aberta=""
px_lombada=""; px_aberta=""; tamanho_lombada=""; tamanho_autor=""; ver_lombada=""; ver_selo_lombada=""; escala_selo=""
if [ "$modo" = volume ]; then
  svg="$dir/modelo.svg"
  if [ -f "$dir/modelo-da-contracapa.svg" ]; then contracapa="$dir/modelo-da-contracapa.svg"; conferir_raiz "$contracapa" "$linha_raiz"; fi
  if [ -f "$dir/modelo-da-capa-aberta.svg" ]; then aberta="$dir/modelo-da-capa-aberta.svg"; conferir_raiz "$aberta" "$linha_aberta"; fi
fi
conferir_raiz "$svg" "$linha_raiz"

if [ "$modo" = volume ]; then
  for modelo in "$svg" "$contracapa" "$aberta"; do
    [ -n "$modelo" ] || continue
    # shellcheck disable=SC2013 # as marcas são @@NOME@@ sem espaço: separar por palavra é o que se quer
    for marca in $(grep -o '@@[A-Z0-9_]*@@' "$modelo" | sort -u); do
      nome_marca=${marca#@@}
      nome_marca=${nome_marca%@@}
      case " CODIGO DESENHO FONTE_SERIF FONTE_SANS FONTE_MONO $calculadas $variaveis " in
        *" $nome_marca "*) ;;
        *) echo "$(basename "$modelo") tem a marca $marca, que o script não troca" >&2; exit 1 ;;
      esac
      marcas="$marcas $nome_marca"
    done
  done
  # A marca calculada pede os dados de que ela sai
  if usa COLECAO; then marcas="$marcas COLECAO_NUMERO LINHA_TOPO"; fi
  if usa CONTRA_TEXTO; then marcas="$marcas CONTRA_TEXTO_1 CONTRA_TEXTO_2"; fi
  if [ -n "$aberta" ]; then marcas="$marcas PAGINAS"; fi

  em_branco() { case $1 in *[!\ ]*) return 1 ;; esac; return 0; }
  for variavel in $variaveis; do
    [ "$variavel" = FUNDO ] || usa "$variavel" || continue
    eval "valor=\${$variavel:-}"
    [ -n "$valor" ] || { echo "$volume/dados.env não define $variavel" >&2; exit 1; }
    case $variavel in
      TAMANHO_*) case $valor in *[!0-9]*) echo "$volume/dados.env: $variavel é um número inteiro, em pixels" >&2; exit 1 ;; esac ;;
      COLECAO_NUMERO|SAGA_NUMERO) case $valor in *[!0-9]*) echo "$volume/dados.env: $variavel é um número inteiro" >&2; exit 1 ;; esac ;;
    esac
  done
  # shellcheck disable=SC2153 # VOLUME, como as outras variáveis do dados.env, nasce no eval da leitura
  if usa VER_SELO && ! em_branco "$VOLUME"; then
    case $VOLUME in *[!0-9]*) echo "$volume/dados.env: VOLUME é só o número, que o selo mostra, ou um espaço até ele ser confirmado" >&2; exit 1 ;; esac
  fi

  if em_branco "$TITULO_1$TITULO_2"; then echo "$volume/dados.env: o título está em branco" >&2; exit 1; fi
  if usa APOIO && em_branco "$APOIO"; then echo "$volume/dados.env: o subtítulo (APOIO) está em branco, e todo livro tem um" >&2; exit 1; fi
  if usa CONTRA_TEXTO && em_branco "$CONTRA_TEXTO_1"; then echo "$volume/dados.env: o texto da contracapa (CONTRA_TEXTO_1) está em branco" >&2; exit 1; fi

  if usa CODIGO; then
    [ -f "$dir/$volume/codigo.svg" ] || { echo "sem $volume/codigo.svg" >&2; exit 1; }
  fi
  if usa DESENHO; then
    [ -s "$dir/$volume/desenho.svg" ] || { echo "sem $volume/desenho.svg, ou ele está vazio" >&2; exit 1; }
    ! grep -q '<svg' "$dir/$volume/desenho.svg" || { echo "$volume/desenho.svg traz só os elementos do desenho, sem a marca <svg>" >&2; exit 1; }
  fi

  # Medidas da KDP para o A5 (5,83 x 8,27 polegadas): folha creme de 0,0025 polegada, sangria de 0,125 e
  # texto da lombada a 0,0625 da dobra, com letra de 7 pontos ou mais. O modelo tem 1600 unidades na largura
  # da página. O texto entra na lombada quando cabe com essas folgas, o que já passa das 79 páginas que a
  # KDP pede; o selo, quando o número dentro dele chega aos 7 pontos. Os endereços das páginas da KDP estão na
  # seção "Capa" da lista das sagas (documentacoes/livros/README.md do repositório central).
  if [ -n "$aberta" ] && em_branco "$PAGINAS"; then
    aberta=""
    echo "$volume/dados.env está sem PAGINAS: as peças do livro impresso ficam para quando ele for definido"
  fi
  if [ -n "$aberta" ]; then
    case $PAGINAS in *[!0-9]*) echo "$volume/dados.env: PAGINAS é um número inteiro" >&2; exit 1 ;; esac
    if [ "$PAGINAS" -lt 24 ] || [ "$PAGINAS" -gt 776 ]; then
      echo "$volume/dados.env: PAGINAS vai de 24 a 776, o que a KDP imprime em papel creme" >&2; exit 1
    fi
    medidas=$(LC_ALL=C awk -v paginas="$PAGINAS" -v titulo="$TITULO_1 $TITULO_2" -v autor="$AUTOR" -v volume="$VOLUME" '
      function letras(s) { gsub(/[\200-\277]/, "", s); return length(s) }
      function menor(a, b) { return a < b ? a : b }
      function maior(a, b) { return a > b ? a : b }
      function par(x) { return 2 * int(x / 2 + .5) }
      BEGIN {
        gsub(/^ +| +$/, "", titulo)
        polegada = 1600 / 5.83; lombada = paginas * .0025 * polegada; letra = 7 / 72 * polegada
        cabe = int((lombada - 2 * .0625 * polegada) / 1.1)
        escala = menor(.7, maior(.35, cabe * .0036)); selo = volume ~ /[0-9]/ && lombada - 2 * .0625 * polegada >= 96
        comeco = selo ? 290 : 120
        do_titulo = menor(cabe, menor(110, maior(56, cabe * .6)))
        do_autor = int(menor(cabe, maior(27, do_titulo * .65)))
        do_titulo = int(menor(do_titulo, (2150 - comeco - 80 - letras(autor) * (do_autor * .72 + 5)) / (letras(titulo) * .55)))
        do_autor = int(menor(do_autor, maior(27, do_titulo * .8)))
        texto = do_titulo >= letra
        printf "x_lombada=%.2f x_frente=%.2f largura_cortada=%.2f largura_lombada=%.2f largura_aberta=%.2f\n", 1600 + lombada / 2, 1600 + lombada, 3200 + lombada, lombada, 3200 + lombada + .25 * polegada
        printf "px_lombada=%d px_aberta=%d\n", par(paginas * .75), par((11.91 + paginas * .0025) * 300)
        printf "y_lombada=%d tamanho_lombada=%d tamanho_autor=%d ver_lombada=%s ver_selo_lombada=%s escala_selo=%.3f\n", comeco, do_titulo, do_autor, texto ? "inline" : "none", selo ? "inline" : "none", escala
      }') || { echo "o cálculo da lombada falhou" >&2; exit 1; }
    eval "$medidas"
  fi
  if em_branco "$VOLUME"; then ver_selo=none; else ver_selo=inline; fi
fi

# Cada fonte vira uma linha só de base64; sem o arquivo ou com o base64 falhando, o script
# para (um pipeline com tr no fim engoliria a falha do base64 e a capa sairia sem a fonte).
embutir() { # embutir <arquivo, a partir da pasta da capa> <saida.b64>
  [ -f "$dir/$1" ] || { echo "sem $1" >&2; exit 1; }
  base64 < "$dir/$1" > "$2.bruto" || { echo "o base64 falhou ao ler $1" >&2; exit 1; }
  tr -d '\n' < "$2.bruto" > "$2"
}
if [ "$modo" = alternativa ] || usa FONTE_SERIF; then embutir fontes/SourceSerif4.ttf "$tmp/serif.b64"; fi
if [ "$modo" = alternativa ] || usa FONTE_SANS; then embutir fontes/Inter.ttf "$tmp/sans.b64"; fi
if [ "$modo" = alternativa ] || usa FONTE_MONO; then embutir fontes/JetBrainsMono.ttf "$tmp/mono.b64"; fi

if [ "$modo" = alternativa ]; then
# A alternativa já é um SVG completo (a imagem que houver vai embutida nele); as fontes ficam por caminho
# relativo no SVG e, como o Quick Look não carrega arquivo externo, viram dados embutidos aqui.
awk -v serif="$tmp/serif.b64" -v sans="$tmp/sans.b64" -v mono="$tmp/mono.b64" '
function ler(arquivo,   linha, s) { s = ""; while ((getline linha < arquivo) > 0) s = s linha; close(arquivo); return s }
function trocar(marca, valor,   r, resto, i) {
  r = ""; resto = $0
  while ((i = index(resto, marca)) > 0) { r = r substr(resto, 1, i - 1) valor; resto = substr(resto, i + length(marca)) }
  $0 = r resto
}
BEGIN { a = ler(serif); b = ler(sans); m = ler(mono) }
{
  trocar("url(../fontes/SourceSerif4.ttf)", "url(data:font/ttf;base64," a ")")
  trocar("url(../fontes/Inter.ttf)", "url(data:font/ttf;base64," b ")")
  trocar("url(../fontes/JetBrainsMono.ttf)", "url(data:font/ttf;base64," m ")")
  print
}
' "$svg" > "$tmp/completo.svg"
else
  # Textos, cores, desenho e fontes entram no modelo; o awk troca as marcas por texto literal (sem os
  # caracteres especiais do sed) e escapa &, < e > para o XML. O desenho do volume entra como está. As letras
  # são contadas em bytes, sem os de continuação do UTF-8, para a conta ser a mesma em qualquer awk.
  montar() { # montar <modelo> <saida.svg> <linhas: inline ou none>
    # shellcheck disable=SC2153 # VOLUME, como as outras variáveis do dados.env, nasce no eval da leitura
    LC_ALL=C awk \
      -v t_linha_topo="$LINHA_TOPO" -v t_saga="$SAGA" -v t_volume="$VOLUME" \
      -v t_colecao_numero="$COLECAO_NUMERO" -v t_saga_numero="$SAGA_NUMERO" \
      -v t_titulo_1="$TITULO_1" -v t_titulo_2="$TITULO_2" -v t_apoio="$APOIO" -v t_apoio_2="$APOIO_2" -v t_autor="$AUTOR" \
      -v t_contra_titulo_1="$CONTRA_TITULO_1" -v t_contra_titulo_2="$CONTRA_TITULO_2" \
      -v t_contra_texto_1="$CONTRA_TEXTO_1" -v t_contra_texto_2="$CONTRA_TEXTO_2" \
      -v t_tamanho_titulo="$TAMANHO_TITULO" -v t_tamanho_saga="$TAMANHO_SAGA" \
      -v t_fundo="$FUNDO" -v t_tinta="$TINTA" -v t_destaque="$DESTAQUE" \
      -v t_comentario="$COMENTARIO" -v t_numero="$NUMERO" -v t_filete="$FILETE" -v t_realce="$REALCE" \
      -v ver_selo="$ver_selo" -v ver_linhas="$3" -v ver_lombada="$ver_lombada" -v ver_selo_lombada="$ver_selo_lombada" \
      -v x_lombada="$x_lombada" -v x_frente="$x_frente" -v y_lombada="$y_lombada" -v largura_cortada="$largura_cortada" \
      -v tamanho_lombada="$tamanho_lombada" -v tamanho_autor="$tamanho_autor" -v escala_selo="$escala_selo" \
      -v serif="$tmp/serif.b64" -v sans="$tmp/sans.b64" -v mono="$tmp/mono.b64" \
      -v codigo="$dir/$volume/codigo.svg" -v desenho="$dir/$volume/desenho.svg" '
    function ler(arquivo,   linha, s) { s = ""; while ((getline linha < arquivo) > 0) s = s linha "\n"; close(arquivo); return s }
    function xml(s) { gsub(/&/, "\\&amp;", s); gsub(/</, "\\&lt;", s); gsub(/>/, "\\&gt;", s); return s }
    function letras(s) { gsub(/[\200-\277]/, "", s); return length(s) }
    function trocar(marca, valor,   r, resto, i) {
      r = ""; resto = $0
      while ((i = index(resto, marca)) > 0) { r = r substr(resto, 1, i - 1) valor; resto = substr(resto, i + length(marca)) }
      $0 = r resto
    }
    # O nome da coleção com mais de 26 letras vai em duas linhas, divididas no espaço mais perto do meio
    function colecao(   rotulo, i, corte, longe) {
      rotulo = "COLEÇÃO " t_colecao_numero ": "
      if (letras(t_linha_topo) <= 26) return xml(rotulo t_linha_topo)
      longe = length(t_linha_topo)
      for (i = 1; i <= length(t_linha_topo); i++)
        if (substr(t_linha_topo, i, 1) == " " && (i - length(t_linha_topo) / 2) ^ 2 < longe ^ 2) { corte = i; longe = i - length(t_linha_topo) / 2 }
      return "<tspan x=\"800\" dy=\"-32\">" xml(rotulo substr(t_linha_topo, 1, corte - 1)) "</tspan><tspan x=\"800\" dy=\"62\">" xml(substr(t_linha_topo, corte + 1)) "</tspan>"
    }
    # Quebra um parágrafo em linhas de até 40 letras, e estreita as linhas enquanto a quantidade não muda, para
    # a última não ficar com uma palavra só
    function paragrafo(texto, salto,   largura, n, i, r) {
      n = quebrar(texto, 40)
      for (largura = 39; largura > 9 && quebrar(texto, largura) == n; largura--) { }
      n = quebrar(texto, largura + 1); linhas += n; r = ""
      for (i = 1; i <= n; i++) { r = r "<tspan x=\"800\" dy=\"" salto "\">" xml(parte[i]) "</tspan>"; salto = "1.48em" }
      return r
    }
    function quebrar(texto, largura,   total, palavra, i, n) {
      total = split(texto, palavra, / +/); n = 0; parte[1] = ""
      for (i = 1; i <= total; i++) {
        if (palavra[i] == "") continue
        if (n && letras(parte[n] " " palavra[i]) <= largura) parte[n] = parte[n] " " palavra[i]
        else parte[++n] = palavra[i]
      }
      return n
    }
    BEGIN {
      c = ler(codigo); d = ler(desenho); a = ler(serif); b = ler(sans); m = ler(mono); gsub(/\n/, "", a); gsub(/\n/, "", b); gsub(/\n/, "", m)
      contra = paragrafo(t_contra_texto_1, "0"); contra = contra paragrafo(t_contra_texto_2, "2.4em")
    }
    $0 == "@@CODIGO@@" { printf "%s", c; next }
    $0 == "@@DESENHO@@" { printf "%s", d; next }
    /@@CONTRA_TEXTO@@/ && linhas > 10 { print "o texto da contracapa dá " linhas " linhas de até 40 letras, e cabem 10" > "/dev/stderr"; exit 1 }
    {
      trocar("@@FONTE_SERIF@@", a); trocar("@@FONTE_SANS@@", b); trocar("@@FONTE_MONO@@", m)
      trocar("@@TAMANHO_TITULO@@", t_tamanho_titulo); trocar("@@TAMANHO_SAGA@@", t_tamanho_saga)
      trocar("@@TAMANHO_LOMBADA@@", tamanho_lombada); trocar("@@TAMANHO_AUTOR@@", tamanho_autor); trocar("@@ESCALA_SELO@@", escala_selo)
      trocar("@@X_LOMBADA@@", x_lombada); trocar("@@X_FRENTE@@", x_frente); trocar("@@Y_LOMBADA@@", y_lombada); trocar("@@LARGURA_CORTADA@@", largura_cortada)
      trocar("@@VER_SELO@@", ver_selo); trocar("@@VER_SELO_LOMBADA@@", ver_selo_lombada); trocar("@@VER_LOMBADA@@", ver_lombada); trocar("@@VER_LINHAS@@", ver_linhas)
      trocar("@@COLECAO@@", colecao()); trocar("@@CONTRA_TEXTO@@", contra)
      trocar("@@COLECAO_NUMERO@@", t_colecao_numero); trocar("@@SAGA_NUMERO@@", t_saga_numero)
      trocar("@@CONTRA_TITULO_1@@", xml(t_contra_titulo_1)); trocar("@@CONTRA_TITULO_2@@", xml(t_contra_titulo_2))
      trocar("@@LINHA_TOPO@@", xml(t_linha_topo)); trocar("@@SAGA@@", xml(t_saga)); trocar("@@VOLUME@@", xml(t_volume))
      trocar("@@TITULO_1@@", xml(t_titulo_1)); trocar("@@TITULO_2@@", xml(t_titulo_2)); trocar("@@APOIO@@", xml(t_apoio)); trocar("@@APOIO_2@@", xml(t_apoio_2))
      trocar("@@AUTOR@@", xml(t_autor)); trocar("@@FUNDO@@", t_fundo); trocar("@@TINTA@@", t_tinta)
      trocar("@@DESTAQUE@@", t_destaque); trocar("@@COMENTARIO@@", t_comentario); trocar("@@NUMERO@@", t_numero)
      trocar("@@FILETE@@", t_filete); trocar("@@REALCE@@", t_realce)
      print
    }' "$1" > "$2"
  }
  montar "$svg" "$tmp/completo.svg" none
  if [ -n "$contracapa" ]; then montar "$contracapa" "$tmp/contracapa.svg" none; fi
  if [ -n "$aberta" ]; then
    montar "$aberta" "$tmp/aberta.svg" none
    montar "$aberta" "$tmp/linhas.svg" inline
  fi
fi

command -v qlmanage >/dev/null 2>&1 || { echo "qlmanage não encontrado (exige macOS)" >&2; exit 1; }
command -v sips >/dev/null 2>&1 || { echo "sips não encontrado (exige macOS)" >&2; exit 1; }

# O Quick Look escala o SVG pela largura: a peça vai no centro de um quadrado, que depois é cortado (as faixas
# do quadrado são da cor do fundo do volume e só entram na peça quando a janela passa do SVG, como na
# contracapa digital). A janela diz que parte do SVG aparece.
exportar() { # exportar <svg> <largura px> <altura px> <janela: x y largura altura> <saida, .jpg ou .pdf>
  lado=$2
  [ "$3" -le "$lado" ] || lado=$3
  {
    printf '%s\n' '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 '"$lado $lado"'" width="'"$lado"'" height="'"$lado"'"><rect width="'"$lado"'" height="'"$lado"'" fill="'"${FUNDO:-#000000}"'"/>'
    printf '%s\n' '<svg x="'"$(((lado - $2) / 2))"'" y="'"$(((lado - $3) / 2))"'" width="'"$2"'" height="'"$3"'" viewBox="'"$4"'">'
    tail -n +2 "$1"
    printf '%s\n' '</svg>'
  } > "$tmp/quadrado.svg"
  rm -f "$tmp/quadrado.svg.png"
  qlmanage -t -s "$lado" -o "$tmp" "$tmp/quadrado.svg" >/dev/null 2>&1
  [ -f "$tmp/quadrado.svg.png" ] || { echo "o Quick Look não gerou a imagem" >&2; exit 1; }
  sips -c "$3" "$2" "$tmp/quadrado.svg.png" --out "$tmp/cortada.png" >/dev/null
  case $5 in
    *.pdf) sips -s dpiWidth 300 -s dpiHeight 300 -s format pdf "$tmp/cortada.png" --out "$5" >/dev/null ;;
    *) sips -s format jpeg -s formatOptions 95 "$tmp/cortada.png" --out "$5" >/dev/null ;;
  esac
  echo "gerado: $5"
}

exportar "$tmp/completo.svg" 1600 2560 "0 0 1600 2560" "$saida"
if [ -n "$contracapa" ]; then exportar "$tmp/contracapa.svg" 1920 2560 "-160 0 1920 2560" "$dir/$volume/contracapa.jpg"; fi
if [ -n "$aberta" ]; then
  exportar "$tmp/aberta.svg" "$px_aberta" 2556 "-34.31 -34.31 $largura_aberta 2338.25" "$dir/$volume/impressa-aberta.pdf"
  exportar "$tmp/linhas.svg" "$px_aberta" 2556 "-34.31 -34.31 $largura_aberta 2338.25" "$dir/$volume/impressa-aberta-linhas.jpg"
  exportar "$tmp/aberta.svg" 1750 2482 "$x_frente 0 1600 2269.64" "$dir/$volume/impressa-frente.jpg"
  exportar "$tmp/aberta.svg" "$px_lombada" 2482 "1600 0 $largura_lombada 2269.64" "$dir/$volume/impressa-lombada.jpg"
  exportar "$tmp/aberta.svg" 1750 2482 "0 0 1600 2269.64" "$dir/$volume/impressa-contracapa.jpg"
fi
