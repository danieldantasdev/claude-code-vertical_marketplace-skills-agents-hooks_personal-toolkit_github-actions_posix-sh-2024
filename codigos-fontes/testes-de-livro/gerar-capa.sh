#!/bin/sh
# Gera a capa de um volume (JPEG de 1600 x 2560 px, RGB) a partir de modelo.svg e dos dados do volume
# (dados.env e codigo.svg), ou a prévia de uma
# capa alternativa (alternativas/NOME.svg, SVG completo, sem dados.env).
# Uso: sh gerar-capa.sh [pasta-da-capa] volume-2
#      sh gerar-capa.sh [pasta-da-capa] alternativas/b-desenho-tecnico
# A pasta da capa (modelo.svg, fontes/, volume-N/ e alternativas/) é o primeiro argumento; sem ele, é a
# pasta onde está o script (a cópia que cada livro guarda em codigos-fontes/capa/). A fonte única deste
# script é o repositório central (ADR013): o livro guarda uma cópia igual, e a regra 9 de arquitetura
# de livro (regra-09-capa.sh) confere a igualdade.
# Exige macOS (qlmanage e sips); as fontes (e a gravura da alternativa que a usa) são embutidas no
# SVG antes da exportação.
# dados.env não é executado: o script lê uma linha CHAVE="valor" por vez (o valor fica entre aspas
# duplas) e recusa a linha fora desse formato, a chave que não conhece e o valor com aspas duplas,
# barra invertida ou @@ (o awk trata a barra como escape, e @@ é o delimitador das marcas).
# O modelo.svg só pode ter as marcas @@NOME@@ que o script troca; marca nova ou com erro de
# digitação para o script, em vez de sair na capa.
set -eu

[ $# -ge 1 ] && [ $# -le 2 ] || { echo "uso: sh gerar-capa.sh [pasta-da-capa] volume-2 | sh gerar-capa.sh [pasta-da-capa] alternativas/NOME" >&2; exit 1; }
if [ $# -eq 2 ]; then
  [ -n "$1" ] && [ -d "$1" ] || { echo "pasta da capa inexistente: $1" >&2; exit 1; }
  dir=$(CDPATH='' cd -- "$1" && pwd)
  alvo=$2
else
  [ ! -d "$1" ] || { echo "faltou o alvo (volume-N ou alternativas/NOME) depois da pasta da capa: $1" >&2; exit 1; }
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

variaveis="LINHA_TOPO SAGA VOLUME TITULO_1 TITULO_2 APOIO AUTOR FUNDO TINTA DESTAQUE FILETE REALCE COMENTARIO NUMERO"

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

if [ "$modo" = alternativa ]; then
  svg="$dir/alternativas/$nome.svg"
  [ -f "$svg" ] || { echo "sem alternativas/$nome.svg" >&2; exit 1; }
  saida="$dir/alternativas/$nome.jpg"
else
  volume=$nome
  [ -f "$dir/$volume/dados.env" ] || { echo "sem $volume/dados.env" >&2; exit 1; }
  [ -f "$dir/$volume/codigo.svg" ] || { echo "sem $volume/codigo.svg" >&2; exit 1; }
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

  for variavel in $variaveis; do
    eval "valor=\${$variavel:-}"
    [ -n "$valor" ] || { echo "$volume/dados.env não define $variavel" >&2; exit 1; }
  done
fi

linha_raiz='<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1600 2560" width="1600" height="2560">'
[ "$modo" = volume ] && svg="$dir/modelo.svg" || true
[ "$(head -n 1 "$svg")" = "$linha_raiz" ] || { echo "a primeira linha de $(basename "$svg") mudou; ajuste o script" >&2; exit 1; }

if [ "$modo" = volume ]; then
  # shellcheck disable=SC2013 # as marcas são @@NOME@@ sem espaço: separar por palavra é o que se quer
  for marca in $(grep -o '@@[A-Z0-9_]*@@' "$svg" | sort -u); do
    nome_marca=${marca#@@}
    nome_marca=${nome_marca%@@}
    case " CODIGO FONTE_SERIF FONTE_SANS FONTE_MONO $variaveis " in
      *" $nome_marca "*) ;;
      *) echo "$(basename "$svg") tem a marca $marca, que o script não troca" >&2; exit 1 ;;
    esac
  done
fi

# Cada fonte vira uma linha só de base64; sem a fonte ou com o base64 falhando, o script para (um
# pipeline com tr no fim engoliria a falha do base64 e a capa sairia sem a fonte).
embutir() { # embutir <fonte.ttf> <saida.b64>
  [ -f "$1" ] || { echo "sem fontes/$(basename "$1")" >&2; exit 1; }
  base64 < "$1" > "$2.bruto" || { echo "o base64 falhou ao ler fontes/$(basename "$1")" >&2; exit 1; }
  tr -d '\n' < "$2.bruto" > "$2"
}
embutir "$dir/fontes/SourceSerif4.ttf" "$tmp/serif.b64"
embutir "$dir/fontes/Inter.ttf" "$tmp/sans.b64"
embutir "$dir/fontes/JetBrainsMono.ttf" "$tmp/mono.b64"

if [ "$modo" = alternativa ]; then
# A alternativa já é um SVG completo (a gravura vai embutida nele); as fontes ficam por caminho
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
  # Textos, cores, código e fontes entram no modelo; o awk troca as marcas por texto literal (sem os
  # caracteres especiais do sed) e escapa &, < e > para o XML. O código do volume (codigo.svg) entra
  # como está, só com classes de cor do modelo.
  # shellcheck disable=SC2153 # VOLUME, como as outras variáveis do dados.env, nasce no eval da leitura
  awk \
    -v t_linha_topo="$LINHA_TOPO" -v t_saga="$SAGA" -v t_volume="$VOLUME" \
    -v t_titulo_1="$TITULO_1" -v t_titulo_2="$TITULO_2" -v t_apoio="$APOIO" -v t_autor="$AUTOR" \
    -v t_fundo="$FUNDO" -v t_tinta="$TINTA" -v t_destaque="$DESTAQUE" \
    -v t_comentario="$COMENTARIO" -v t_numero="$NUMERO" -v t_filete="$FILETE" -v t_realce="$REALCE" \
    -v serif="$tmp/serif.b64" -v sans="$tmp/sans.b64" -v mono="$tmp/mono.b64" -v codigo="$dir/$volume/codigo.svg" '
  function ler(arquivo,   linha, s) { s = ""; while ((getline linha < arquivo) > 0) s = s linha "\n"; close(arquivo); return s }
  function xml(s) { gsub(/&/, "\\&amp;", s); gsub(/</, "\\&lt;", s); gsub(/>/, "\\&gt;", s); return s }
  function trocar(marca, valor,   r, resto, i) {
    r = ""; resto = $0
    while ((i = index(resto, marca)) > 0) { r = r substr(resto, 1, i - 1) valor; resto = substr(resto, i + length(marca)) }
    $0 = r resto
  }
  BEGIN { c = ler(codigo); a = ler(serif); b = ler(sans); m = ler(mono); gsub(/\n/, "", a); gsub(/\n/, "", b); gsub(/\n/, "", m) }
  $0 == "@@CODIGO@@" { printf "%s", c; next }
  {
    trocar("@@FONTE_SERIF@@", a); trocar("@@FONTE_SANS@@", b); trocar("@@FONTE_MONO@@", m)
    trocar("@@LINHA_TOPO@@", xml(t_linha_topo)); trocar("@@SAGA@@", xml(t_saga)); trocar("@@VOLUME@@", xml(t_volume))
    trocar("@@TITULO_1@@", xml(t_titulo_1)); trocar("@@TITULO_2@@", xml(t_titulo_2)); trocar("@@APOIO@@", xml(t_apoio))
    trocar("@@AUTOR@@", xml(t_autor)); trocar("@@FUNDO@@", t_fundo); trocar("@@TINTA@@", t_tinta)
    trocar("@@DESTAQUE@@", t_destaque); trocar("@@COMENTARIO@@", t_comentario); trocar("@@NUMERO@@", t_numero)
    trocar("@@FILETE@@", t_filete); trocar("@@REALCE@@", t_realce)
    print
  }' "$dir/modelo.svg" > "$tmp/completo.svg"
fi

command -v qlmanage >/dev/null 2>&1 || { echo "qlmanage não encontrado (exige macOS)" >&2; exit 1; }
command -v sips >/dev/null 2>&1 || { echo "sips não encontrado (exige macOS)" >&2; exit 1; }

# O Quick Look escala o SVG pela largura: a capa vai no centro de um quadrado de 2560 px, que depois é cortado
# (as faixas do quadrado não aparecem na capa; ficam na cor do fundo do volume).
{
  printf '%s\n' '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2560 2560" width="2560" height="2560"><rect width="2560" height="2560" fill="'"${FUNDO:-#000000}"'"/>'
  printf '%s\n' '<svg x="480" y="0" width="1600" height="2560" viewBox="0 0 1600 2560">'
  tail -n +2 "$tmp/completo.svg"
  printf '%s\n' '</svg>'
} > "$tmp/quadrado.svg"

qlmanage -t -s 2560 -o "$tmp" "$tmp/quadrado.svg" >/dev/null 2>&1
[ -f "$tmp/quadrado.svg.png" ] || { echo "o Quick Look não gerou a imagem" >&2; exit 1; }
sips -c 2560 1600 "$tmp/quadrado.svg.png" --out "$tmp/cortada.png" >/dev/null
sips -s format jpeg -s formatOptions 95 "$tmp/cortada.png" --out "$saida" >/dev/null

echo "capa gerada em $saida"
