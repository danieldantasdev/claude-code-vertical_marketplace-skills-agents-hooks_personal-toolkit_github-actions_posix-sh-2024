#!/bin/sh
# Testes do gerar-figura.sh (codigos-fontes/testes-de-livro/) sem o Quick Look: um qlmanage e um sips falsos entram no PATH
# e guardam o SVG que o script montou. Roda em Linux e no macOS.
# Uso: sh testes/unitarios/testar-gerar-figura.sh
set -u
raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script="$raiz/codigos-fontes/testes-de-livro/gerar-figura.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

mkdir -p "$tmp/bin"
cat >"$tmp/bin/qlmanage" <<'X'
#!/bin/sh
for ultimo in "$@"; do :; done
saida=
while [ $# -gt 0 ]; do case $1 in -o) saida=$2; shift ;; esac; shift; done
[ "${SEM_IMAGEM:-0}" = 1 ] && exit 0
cp "$ultimo" "$saida/$(basename "$ultimo").png"
cp "$ultimo" "$FALSO_SVG"
X
cat >"$tmp/bin/sips" <<'X'
#!/bin/sh
printf '%s %s\n' "$2" "$3" >"$FALSO_CORTE"
while [ $# -gt 0 ]; do case $1 in --out) cp "$entrada" "$2"; shift ;; -c) shift 2 ;; *) entrada=$1 ;; esac; shift; done
X
chmod +x "$tmp/bin/qlmanage" "$tmp/bin/sips"
PATH="$tmp/bin:$PATH"; FALSO_SVG="$tmp/visto.svg"; FALSO_CORTE="$tmp/corte"; export PATH FALSO_SVG FALSO_CORTE

livro="$tmp/codigos-fontes"; mkdir -p "$livro/figuras" "$livro/capa/fontes"
figura() { # figura <nome> <largura> <altura> [texto]
  printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 %s %s" width="%s" height="%s">\n<style>src:url(data:font/ttf;base64,%s)</style>\n</svg>\n' \
    "$2" "$3" "$2" "$3" "${4:-@@FONTE_SANS@@}" >"$livro/figuras/$1.svg"
}
roda() { sh "$script" "$@" >"$tmp/saida" 2>&1; echo $?; }
figura fluxo 1000 700
cp "$livro/figuras/fluxo.svg" "$tmp/original.svg"

confere "$(roda "$livro/figuras" fluxo)" 1 "sem a fonte Inter o script para"
confere "$(grep -c 'rsms.me/inter' "$tmp/saida")" 1 "a mensagem diz onde baixar a fonte"
printf 'fonte de mentira' >"$livro/capa/fontes/Inter.ttf"
confere "$(roda "$livro/figuras" fluxo)" 0 "gera a figura com a fonte do livro e a pasta como argumento"
confere "$([ -f "$livro/figuras/fluxo.png" ] && echo sim || echo nao)" sim "o PNG sai na pasta das figuras"
confere "$(grep -c "$(printf 'fonte de mentira' | base64)" "$FALSO_SVG")" 1 "a fonte entra no SVG exportado"
confere "$(grep -c 'viewBox="0 0 1000 1000"' "$FALSO_SVG")" 1 "a figura vai num quadrado do maior lado"
confere "$(cat "$tmp/corte")" "700 1000" "o corte volta ao tamanho da figura"
confere "$(grep -c '<svg x="0" y="150" width="1000" height="700"' "$FALSO_SVG")" 1 "a figura fica no centro do quadrado"
confere "$(grep -c 'fill="#FFFFFF"/>' "$FALSO_SVG")" 1 "o fundo é branco"
confere "$(cmp -s "$livro/figuras/fluxo.svg" "$tmp/original.svg" && echo igual || echo diferente)" igual "o SVG da pasta não muda"

mv "$livro/capa/fontes/Inter.ttf" "$tmp/outra.ttf"
confere "$(FONTE_SANS="$tmp/outra.ttf" roda "$livro/figuras" fluxo)" 0 "a variável FONTE_SANS aponta outra fonte"
mv "$tmp/outra.ttf" "$livro/capa/fontes/Inter.ttf"

cp "$script" "$livro/figuras/gerar-figura.sh"; rm -f "$livro/figuras/fluxo.png"
confere "$(sh "$livro/figuras/gerar-figura.sh" fluxo >/dev/null 2>&1; echo $?)" 0 "com um argumento só, vale a pasta do script (cópia no livro)"

confere "$(roda "$livro/figuras" sumiu)" 1 "figura que não existe"
confere "$(roda "$tmp/sem-pasta" fluxo)" 1 "pasta que não existe"
confere "$(roda "$livro/figuras" 'Fluxo_1')" 1 "nome fora do padrão"
# No sh do macOS, a faixa a-z de um case aceita maiúscula e letra com acento quando o terminal não está em C
for idioma in C pt_BR.UTF-8; do
  for nome in Fluxo fluXo flúxo; do
    confere "$(LC_ALL=$idioma roda "$livro/figuras" "$nome"):$(grep -c 'nome inválido' "$tmp/saida")" "1:1" "$idioma: $nome é nome inválido"
  done
  confere "$(LC_ALL=$idioma roda "$livro/figuras" fluxo)" 0 "$idioma: fluxo gera a figura"
done
figura em-pe 700 1000
confere "$(roda "$livro/figuras" em-pe)" 0 "figura mais alta que larga"
confere "$(grep -c '<svg x="150" y="0" width="700" height="1000"' "$FALSO_SVG")" 1 "a figura em pé fica no centro do quadrado"
figura impar 1001 700
confere "$(roda "$livro/figuras" impar)" 1 "largura ímpar"
figura sem-marca 1000 700 abc
confere "$(roda "$livro/figuras" sem-marca)" 1 "sem a marca da fonte"
printf '<svg>\n@@FONTE_SANS@@\n</svg>\n' >"$livro/figuras/sem-tamanho.svg"
confere "$(roda "$livro/figuras" sem-tamanho)" 1 "primeira linha sem tamanho"
printf '<svg width="1000" height="700">\n@@FONTE_SANS@@\n</svg>\n' >"$livro/figuras/sem-viewbox.svg"
confere "$(roda "$livro/figuras" sem-viewbox)" 1 "primeira linha fora do formato"
confere "$(SEM_IMAGEM=1 roda "$livro/figuras" fluxo)" 1 "sem a imagem do Quick Look o script falha"
confere "$(roda)" 1 "sem argumento mostra o uso"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
