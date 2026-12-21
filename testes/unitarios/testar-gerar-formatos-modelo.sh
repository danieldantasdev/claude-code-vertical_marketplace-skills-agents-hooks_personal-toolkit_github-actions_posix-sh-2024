#!/bin/sh
# Testes do passo "Gerar formatos" em modelo-livro-quarto.yml, com quarto e os dois scripts simulados.
# Uso: sh testes/unitarios/testar-gerar-formatos-modelo.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
modelo="$raiz/.github/workflows/modelo-livro-quarto.yml"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# Extrai o script do passo
awk '/- name: Gerar formatos/ { f = 1 } f && /run: \|/ { r = 1; next } r && /^      - / { exit } r { sub(/^          /, ""); print }' "$modelo" >"$tmp/passo.sh"
[ -s "$tmp/passo.sh" ] || { echo "FALHA não achei o passo em $modelo"; exit 1; }

mkdir -p "$tmp/bin"
# quarto simulado: grava a chamada e cria o arquivo do formato em _book
cat >"$tmp/bin/quarto" <<'F'
#!/bin/sh
printf '%s\n' "quarto $*" >>"$LOG"
formato=$3
[ "${QUARTO_FALHA:-0}" = 1 ] && exit 1
[ "$formato" = "${QUARTO_FALHA_EM:-}" ] && exit 1
case $formato in epub | pdf | html) ;; *) exit 1 ;; esac
mkdir -p _book
: >"_book/livro.$formato"
F
# renderizar-conferindo simulado: grava as opções e, se for o caso, falha
cat >"$tmp/renderizar.sh" <<'F'
#!/bin/sh
printf '%s\n' "renderizar $*" >>"$LOG"
# falha depois de criar o _book, para o cp seguinte não esconder o resultado do passo
[ "${RENDERIZAR_FALHA:-0}" = 1 ] && { mkdir -p _book; : >_book/livro.parcial; exit 1; }
while [ "$1" != quarto ]; do shift; done
exec "$@"
F
cat >"$tmp/capa.sh" <<'F'
#!/bin/sh
printf '%s\n' "capa $*" >>"$LOG"
[ "${CAPA_FALHA:-0}" = 1 ] && exit 1
exit 0
F
chmod +x "$tmp/bin/quarto"

# roda <formatos> <referencia> <citacao> <capa> [VAR=valor ...]: devolve "código"; deixa o registro em $tmp/log
roda() {
  formatos=$1 referencia=$2 citacao=$3 capa=$4
  shift 4
  rm -rf "$tmp/livro" "$tmp/saida"
  mkdir -p "$tmp/livro"
  : >"$tmp/log"
  (cd "$tmp/livro" && env PATH="$tmp/bin:$PATH" LOG="$tmp/log" FORMATOS="$formatos" SAIDA="$tmp/saida" \
    REFERENCIA_REPROVA="$referencia" CITACAO_REPROVA="$citacao" CAPA="$capa" \
    RENDERIZAR="$tmp/renderizar.sh" GERAR_CAPA="$tmp/capa.sh" "$@" sh -e "$tmp/passo.sh" >"$tmp/texto" 2>&1)
  echo $?
}
chamadas() { grep -c "^$1" "$tmp/log"; }

# sem opções de reprovação, o quarto roda direto, um formato por vez
confere "$(roda 'epub pdf' false false '')" 0 "dois formatos sem opções passam"
confere "$(chamadas 'quarto render --to epub')" 1 "renderiza o epub direto no quarto"
confere "$(chamadas 'quarto render --to pdf')" 1 "renderiza o pdf direto no quarto"
confere "$(chamadas renderizar)" 0 "sem opções, não usa o renderizar-conferindo"
confere "$(chamadas capa)" 0 "sem capa, não gera o epub com capa"
confere "$(find "$tmp/saida" -type f | sed 's|.*/||' | sort | tr '\n' ' ')" "livro.epub livro.pdf " "copia os arquivos de cada formato para a saída"

# falhas e formatos
confere "$(roda 'epub' false false '' QUARTO_FALHA=1)" 1 "falha do quarto reprova o passo"
confere "$(find "$tmp/saida" -type f 2>/dev/null | wc -l | tr -d ' ')" 0 "formato que falhou no quarto não é copiado"
confere "$(roda 'epub pdf' false false '' QUARTO_FALHA_EM=pdf)" 1 "falha do segundo formato reprova o passo"
confere "$(roda 'epub desconhecido' false false '')" 1 "formato que o quarto não conhece reprova o passo"
confere "$(roda '' false false '')" 0 "sem formatos o passo passa"
confere "$([ -d "$tmp/saida" ] && echo sim || echo não)" sim "a pasta de saída existe mesmo sem formatos"
confere "$(chamadas quarto)" 0 "sem formatos, não chama o quarto"
confere "$(roda 'epub' talvez talvez '')" 0 "valor que não é true passa"
confere "$(grep -c '^quarto render --to epub$' "$tmp/log")" 1 "valor que não é true não liga as opções de reprovação"
confere "$(chamadas renderizar)" 0 "valor que não é true não usa o renderizar-conferindo"

# opções de reprovação passam pelo renderizar-conferindo
confere "$(roda 'epub' true false '')" 0 "referência que reprova passa"
confere "$(grep -c '^renderizar --referencia-reprova quarto render --to epub$' "$tmp/log")" 1 "passa só --referencia-reprova"
confere "$(roda 'epub' false true '')" 0 "citação que reprova passa"
confere "$(grep -c '^renderizar --citacao-reprova quarto render --to epub$' "$tmp/log")" 1 "passa só --citacao-reprova"
confere "$(roda 'epub' true true '')" 0 "as duas opções passam"
confere "$(grep -c '^renderizar --referencia-reprova --citacao-reprova quarto render --to epub$' "$tmp/log")" 1 "passa as duas opções nesta ordem"
confere "$(roda 'epub' true false '' RENDERIZAR_FALHA=1)" 1 "falha do renderizar-conferindo reprova o passo"
confere "$(find "$tmp/saida" -type f 2>/dev/null | wc -l | tr -d ' ')" 0 "formato que falhou não é copiado para a saída"

# capa do epub
confere "$(roda 'epub pdf' false false capa.png)" 0 "epub com capa passa"
confere "$(grep -c "^capa capa.png $tmp/saida\$" "$tmp/log")" 1 "gera o epub com capa depois de renderizar"
confere "$(roda 'epub' true true capa.png)" 0 "capa com as opções de reprovação passa"
confere "$(grep -c "^capa --referencia-reprova --citacao-reprova capa.png $tmp/saida\$" "$tmp/log")" 1 "repassa as opções ao gerar o epub com capa"
confere "$(roda 'epub' false false capa.png CAPA_FALHA=1)" 1 "falha ao gerar o epub com capa reprova o passo"
confere "$(roda 'pdf' false false capa.png)" 1 "capa sem epub nos formatos reprova"
confere "$(grep -c 'capa-do-epub exige epub em formatos' "$tmp/texto")" 1 "explica que a capa exige o epub"
confere "$(chamadas quarto)" 0 "capa sem epub reprova antes de renderizar"
confere "$(roda 'html epubx' false false capa.png)" 1 "epubx não conta como epub"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
