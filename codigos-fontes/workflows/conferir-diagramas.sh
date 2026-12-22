#!/bin/sh
# Confere que os diagramas Mermaid do projeto renderizam: extrai cada bloco mermaid de cada arquivo
# documentacoes/diagramas/<tipo>/*.md (o README.md do índice fica de fora, e os diagramas dos modelos de
# projeto entram) e roda a CLI do Mermaid (mmdc) sobre ele. A pasta .central, o checkout deste repositório
# dentro de um livro no CI (na raiz), fica de fora. A regra 8 de arquitetura confere o índice e a data; este script
# confere a sintaxe, que só o Mermaid sabe dizer.
# POSIX sh.
#
# Uso: conferir-diagramas.sh [--exigir] [raiz-do-projeto]   (padrão: a pasta atual)
#   --exigir  sem o mmdc o comando termina com 2 (padrão: avisa e termina com 0, como os hooks)
# Sai com 0 sem achado, com 1 com diagrama reprovado e com 2 em erro de uso ou ferramenta que falha.
# Variáveis: MMDC troca o comando (padrão: mmdc); MMDC_PUPPETEER_CONFIG é um arquivo de configuração do
# Puppeteer, passado ao mmdc com -p (no CI do Linux ele traz o --no-sandbox do Chromium).
# Diagrama reprovado e ferramenta que falha se separam por uma sonda: quando o mmdc falha num diagrama, ele
# renderiza um diagrama trivial; se a sonda também falha, o defeito é do mmdc (saída 2), e não do diagrama.

set -u

erro() { printf 'erro: %s\n' "$1" >&2; exit 2; }
exigir=0
if [ "${1-}" = --exigir ]; then exigir=1; shift; fi
[ $# -le 1 ] || erro "uso: conferir-diagramas.sh [--exigir] [raiz-do-projeto]"
raiz=${1-.}
[ -n "$raiz" ] || erro "a raiz do projeto está vazia"
raiz=$(CDPATH='' cd -- "$raiz" 2>/dev/null && pwd) || erro "raiz inválida: $1"

mmdc=${MMDC:-mmdc}
if ! command -v "$mmdc" >/dev/null 2>&1; then
  if [ "$exigir" -eq 1 ]; then erro "o mmdc não está instalado (npm install --global @mermaid-js/mermaid-cli)"; fi
  echo "aviso: o mmdc não está instalado, e os diagramas não foram conferidos"
  exit 0
fi

tmp=$(mktemp -d) || erro "não consegui criar a pasta temporária"
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

# renderiza ENTRADA: o mmdc grava o SVG em $tmp/saida.svg e o erro, em $tmp/erro.txt.
renderiza() {
  rm -f "$tmp/saida.svg"
  if [ -n "${MMDC_PUPPETEER_CONFIG:-}" ]; then
    "$mmdc" -i "$1" -o "$tmp/saida.svg" -q -p "$MMDC_PUPPETEER_CONFIG" >"$tmp/erro.txt" 2>&1
  else
    "$mmdc" -i "$1" -o "$tmp/saida.svg" -q >"$tmp/erro.txt" 2>&1
  fi
}

achou=0
achado() { printf '::error::%s\n' "$1"; achou=1; }

# o find roda dentro da raiz, e os filtros valem para o caminho relativo: um livro guardado numa pasta com
# /.central/ no caminho não some da lista
(cd "$raiz" && find . -path '*/documentacoes/diagramas/*/*.md' ! -path '*/.git/*' ! -path '*/node_modules/*' ! -path './.central/*') \
  | LC_ALL=C sort >"$tmp/lista.txt" || erro "o find falhou"
total=0
while IFS= read -r relativo; do
  nome=${relativo#./}
  arquivo=$raiz/$nome
  rm -f "$tmp"/bloco-*.mmd
  # cada bloco mermaid do arquivo vai para $tmp/bloco-N.mmd, em ordem
  awk -v dir="$tmp" '/^```mermaid[[:space:]]*$/ && !dentro { dentro = 1; n++; arq = dir "/bloco-" n ".mmd"; printf "" > arq; next }
    /^```/ && dentro { dentro = 0; close(arq); next }
    dentro { print > arq }' "$arquivo" || erro "o awk falhou em $nome"
  if [ ! -f "$tmp/bloco-1.mmd" ]; then
    achado "$nome: sem bloco mermaid, ou o bloco está vazio"
    continue
  fi
  n=0
  while [ -f "$tmp/bloco-$((n + 1)).mmd" ]; do n=$((n + 1)); done
  i=1
  while [ "$i" -le "$n" ]; do
    rotulo=$nome
    if [ "$n" -gt 1 ]; then rotulo="$nome (bloco $i)"; fi
    total=$((total + 1))
    entrada=$tmp/bloco-$i.mmd
    i=$((i + 1))
    if ! grep -q '[^[:space:]]' "$entrada"; then
      achado "$rotulo: sem bloco mermaid, ou o bloco está vazio"
      continue
    fi
    if renderiza "$entrada" && [ -s "$tmp/saida.svg" ]; then
      printf 'ok    %s\n' "$rotulo"
      continue
    fi
    motivo=$(head -n 3 "$tmp/erro.txt" | tr '\n' ' ')
    if ! grep -q '[^[:space:]]' "$tmp/erro.txt"; then motivo="o mmdc terminou sem gerar o SVG"; fi
    printf 'flowchart TD\n  A --> B\n' >"$tmp/sonda.mmd"
    if ! renderiza "$tmp/sonda.mmd" || [ ! -s "$tmp/saida.svg" ]; then
      erro "o mmdc falhou até num diagrama trivial (ferramenta com defeito, não o diagrama $rotulo): $motivo"
    fi
    achado "$rotulo: o Mermaid não renderiza: $motivo"
  done
done <"$tmp/lista.txt"

if [ "$total" -eq 0 ]; then echo "nenhum diagrama encontrado em $raiz"; exit 0; fi
if [ "$achou" -ne 0 ]; then exit 1; fi
echo "$total diagrama(s) renderizam"
