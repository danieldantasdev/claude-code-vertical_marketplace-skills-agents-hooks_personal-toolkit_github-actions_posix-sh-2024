#!/bin/sh
# Procura nos capítulos, nos apêndices, no prefácio, em documentacoes/ e em codigos-fontes/capa/ os termos que a coluna "Evitar" do glossário manda não usar.
# Uso: conferir-termos.sh [glossário] [pasta] [capítulos-com-aviso] [termos-ignorados]
# Achado em capítulo falha (status 1), salvo capítulo da lista "com aviso", que só avisa.
# As aspas em volta do item inteiro, no glossário, não fazem parte do termo.
# Termo de "Evitar" com condição entre parênteses, sem vírgula dentro deles, fica de fora, e o revisor confere. A condição sem
# parênteses ("NET" sem o ponto) não é reconhecida: o item inteiro vira o termo, que não aparece em texto nenhum, e nada avisa.
# O ponto colado antes do termo faz parte da palavra (.NET Standard não é NET Standard). Por isso não vê o termo logo depois de um ponto sem espaço, nem de reticências.
# Também não vê o termo que o texto traz entre aspas curvas.
# O termo estrangeiro em itálico (*termo*) é a forma permitida na primeira ocorrência, e por isso o texto entre asteriscos não é conferido.
# Sem a pasta como argumento, lê os capítulos, os apêndices (menos o C, que cita de propósito os termos a evitar), o
# prefácio (index.qmd) e os arquivos .md, .env e .svg de documentacoes/ (menos o glossário, que lista os termos) e de
# codigos-fontes/capa/ (no .svg, a linha de mais de 2000 bytes, como uma imagem embutida em base64, não é lida).
# Arquivo que o git ignora não é lido. Com a pasta como argumento, lê só os .qmd dela. Não vê a forma errada que o glossário não lista.
# Termo a evitar que também é palavra comum do português: se só um dos sentidos se evita, a condição vai entre parênteses
# no glossário ("tema" (só para a cor)); se o termo não deve ser conferido, vai na lista de ignorados, um por linha e sem aspas.

glossario=${1:-documentacoes/glossario.md}
pasta=$2
avisos=${3:-codigos-fontes/scripts/capitulos-com-aviso.txt}

[ -f "$glossario" ] || { echo "glossário não encontrado: $glossario" >&2; exit 2; }

ignorados=${4:-codigos-fontes/scripts/termos-ignorados.txt}
termos=$(mktemp)
trap 'rm -f "$termos"' EXIT

# Coluna 4 da tabela (Evitar), separada por vírgula; descarta item com parênteses ou vazio.
awk -F'|' '
  /^\| *Termo *\|/ { dentro = 1; next }
  dentro && /^\| *---/ { next }
  dentro && /^\|/ {
    n = split($4, itens, ",")
    for (i = 1; i <= n; i++) {
      t = itens[i]; gsub(/^ +| +$/, "", t)
      if (t ~ /^("|“).*("|”)$/) { sub(/^("|“)/, "", t); sub(/("|”)$/, "", t) }
      if (t != "" && t !~ /[()]/) print t
    }
  }
  dentro && !/^\|/ { dentro = 0 }
' "$glossario" >"$termos"

if [ -f "$ignorados" ]; then
  restantes=$(mktemp)
  grep -vxFf "$ignorados" "$termos" >"$restantes"
  mv "$restantes" "$termos"
fi

status=0
# Sem a pasta como argumento, lê os capítulos, os apêndices, o prefácio (index.qmd), documentacoes/ e codigos-fontes/capa/.
# O apêndice C (c-glossario.qmd) e o glossário de trabalho ficam de fora, porque citam de propósito os termos a evitar.
if [ -n "$pasta" ]; then
  set -- "$pasta"/*.qmd
else
  [ -d codigos-fontes/apendices ] && [ -f codigos-fontes/index.qmd ] || { echo "apêndices ou prefácio não encontrados em codigos-fontes/" >&2; exit 2; }
  extras=$(find documentacoes codigos-fontes/capa -type f \( -name '*.md' -o -name '*.env' -o -name '*.svg' \) 2>/dev/null | sort)
  # shellcheck disable=SC2086 # extras é uma lista de caminhos sem espaço, separados por espaço
  set -- codigos-fontes/capitulos/*.qmd codigos-fontes/apendices/*.qmd codigos-fontes/index.qmd $extras
fi
lidos=0
for arquivo in "$@"; do
  [ -f "$arquivo" ] || continue
  case "$arquivo" in */c-glossario.qmd | documentacoes/glossario.md) continue ;; esac
  # O que o git ignora não vai para o CI. Fora de um repositório, ou com erro do git, o arquivo é lido.
  git check-ignore -q -- "$arquivo" 2>/dev/null && continue
  lidos=$((lidos + 1))
  # O achado em .qmd leva só o nome do arquivo; nos demais (README.md, por exemplo, há vários), o caminho inteiro.
  case "$arquivo" in *.qmd) nome=$(basename "$arquivo"); longa=0 ;; *.svg) nome=$arquivo; longa=2000 ;; *) nome=$arquivo; longa=0 ;; esac
  nivel=erro
  if [ -f "$avisos" ] && grep -qxF "$nome" "$avisos"; then nivel=aviso; fi
  # Texto corrido: sem blocos de código, sem código em linha, sem chaves de citação e sem itálico (o negrito fica, só sem os asteriscos; o `*` de abertura do itálico não pode ser seguido de espaço, para não apagar item de lista nem multiplicação).
  achados=$(LC_ALL=C awk -v nome="$nome" -v nivel="$nivel" -v longa="$longa" '
    function letra(c) { return c ~ /[A-Za-z0-9_\200-\377]/ }
    function achou(texto, termo,   resto, pos, antes, depois, deslocamento) {
      deslocamento = 0; resto = texto
      while ((pos = index(resto, termo)) > 0) {
        antes = (pos + deslocamento > 1) ? substr(texto, pos + deslocamento - 1, 1) : ""
        depois = substr(texto, pos + deslocamento + length(termo), 1)
        if (antes != "." && !letra(antes) && !letra(depois)) return 1
        deslocamento += pos; resto = substr(resto, pos + 1)
      }
      return 0
    }
    NR == FNR { termos[++n] = $0; next }
    /^```/ { bloco = !bloco; next }
    bloco { next }
    longa > 0 && length($0) > longa { next }
    {
      l = $0; gsub(/`[^`]*`/, "", l); gsub(/\[@[^]]*\]/, "", l); gsub(/\*\*/, "", l); gsub(/\*[^* ]([^*]*[^* ])?\*/, "", l)
      for (i = 1; i <= n; i++)
        if (achou(l, termos[i]))
          print nome ":" FNR ": termo a evitar \"" termos[i] "\" [" nivel "]"
    }
  ' "$termos" "$arquivo")
  if [ -n "$achados" ]; then
    echo "$achados"
    [ "$nivel" = erro ] && status=1
  fi
done
[ "$lidos" -gt 0 ] || { echo "nenhum arquivo .qmd encontrado" >&2; exit 2; }
exit $status
