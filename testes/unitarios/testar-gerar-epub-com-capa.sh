#!/bin/sh
# Testes do gerar-epub-com-capa.sh, com um "quarto" simulado.
# Uso: sh testes/unitarios/testar-gerar-epub-com-capa.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/testes-de-livro/gerar-epub-com-capa.sh"
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# "quarto" simulado: registra os argumentos, cria o EPUB na pasta de --output-dir (a menos que
# SEM_EPUB seja 1), escreve $SAIDA_OUT e sai com $STATUS_QUARTO
cat >"$falso/quarto" <<'FIM'
#!/bin/sh
printf '%s\n' "$*" >>"$FALSO_LOG"
[ -z "${SAIDA_OUT:-}" ] || printf '%s\n' "$SAIDA_OUT"
pasta=
while [ $# -gt 0 ]; do
  [ "$1" = --output-dir ] && pasta=$2
  shift
done
if [ "${SEM_EPUB:-0}" != 1 ] && [ -n "$pasta" ]; then mkdir -p "$pasta"; echo "epub com capa" >"$pasta/livro.epub"; fi
exit "${STATUS_QUARTO:-0}"
FIM
chmod +x "$falso/quarto"
PATH="$falso:$PATH"
export PATH

# cada caso roda numa pasta de livro nova, com a capa e um EPUB normal já copiado para a saída
novo_caso() {
  caso=$(mktemp -d "$falso/caso.XXXXXX")
  mkdir -p "$caso/livro/capa" "$caso/saida"
  echo imagem >"$caso/livro/capa/capa.jpg"
  echo "epub sem capa" >"$caso/saida/livro.epub"
  FALSO_LOG="$caso/quarto.log"
  export FALSO_LOG
}

novo_caso
saida=$(cd "$caso/livro" && sh "$cmd" capa/capa.jpg "$caso/saida" 2>&1); estado=$?
confere "$estado" 0 "com a capa, passa"
confere "$(cat "$caso/saida/livro-com-capa.epub" 2>/dev/null)" "epub com capa" "copia o EPUB com capa para a saída com -com-capa no nome"
confere "$(cat "$caso/saida/livro.epub")" "epub sem capa" "o EPUB sem capa que já estava na saída continua igual"
confere "$(grep -c -- '--to epub' "$caso/quarto.log")" 1 "renderiza o formato epub"
confere "$(grep -c -- '-M epub-cover-image:capa/capa.jpg' "$caso/quarto.log")" 1 "passa a capa por epub-cover-image"
confere "$(grep -c -- '--output-dir _book/com-capa' "$caso/quarto.log")" 1 "renderiza noutra pasta, sem tocar no _book"
confere "$(printf '%s\n' "$saida" | grep -c 'livro-com-capa.epub')" 1 "diz qual arquivo gerou"

novo_caso
saida=$(cd "$caso/livro" && sh "$cmd" capa/nao-existe.jpg "$caso/saida" 2>&1); estado=$?
confere "$estado" 1 "capa que não existe, falha"
confere "$(printf '%s\n' "$saida" | grep -c '^::error::.*capa')" 1 "mensagem de erro em português"
confere "$(test -e "$caso/quarto.log" && echo chamou || echo nao-chamou)" nao-chamou "não chama o quarto sem a capa"

novo_caso
saida=$(cd "$caso/livro" && STATUS_QUARTO=3 sh "$cmd" capa/capa.jpg "$caso/saida" 2>&1); estado=$?
confere "$estado" 3 "o status do render vale"
confere "$(test -e "$caso/saida/livro-com-capa.epub" && echo existe || echo nao-existe)" nao-existe "render que falha não deixa EPUB na saída"

novo_caso
saida=$(cd "$caso/livro" && SEM_EPUB=1 sh "$cmd" capa/capa.jpg "$caso/saida" 2>&1); estado=$?
confere "$estado" 1 "render que não gera EPUB, falha"
confere "$(printf '%s\n' "$saida" | grep -c '^::error::.*EPUB')" 1 "mensagem de erro cita o EPUB"

novo_caso
saida=$(cd "$caso/livro" && SAIDA_OUT='[WARNING] Citeproc: citation chave-que-nao-existe not found' sh "$cmd" --citacao-reprova capa/capa.jpg "$caso/saida" 2>&1); estado=$?
confere "$estado" 1 "com a opção --citacao-reprova e o aviso, falha"
saida=$(cd "$caso/livro" && sh "$cmd" --citacao-reprova --referencia-reprova capa/capa.jpg "$caso/saida" 2>&1); estado=$?
confere "$estado" 0 "com as opções e sem aviso, passa"
confere "$(test -e "$caso/saida/livro-com-capa.epub" && echo existe || echo nao-existe)" existe "com as opções e sem aviso, gera o EPUB com capa"

saida=$(sh "$cmd" 2>&1); estado=$?
confere "$estado" 2 "sem argumentos, sai com 2"
saida=$(sh "$cmd" capa.jpg 2>&1); estado=$?
confere "$estado" 2 "sem a pasta de saída, sai com 2"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
