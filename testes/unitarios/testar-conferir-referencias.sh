#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-referencias.sh com capítulos de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-referencias.sh
# shellcheck disable=SC2016 # crases do Markdown em aspas simples são de propósito
set -u
central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-referencias.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
roda() { printf '%s\n' "$@" >"$tmp/c.qmd"; sh "$script" "$tmp/c.qmd" >"$tmp/saida" 2>&1; echo $?; }

# o que reprova
confere "$(roda 'Veja o capítulo 3.')" 1 "número de capítulo digitado"
confere "$(grep -c 'c.qmd:1: número digitado' "$tmp/saida")" 1 "a saída diz o arquivo e a linha"
confere "$(roda 'Nos Capítulos 1 e 2 isso aparece.')" 1 "plural e maiúscula"
confere "$(roda 'Ver o cap. 4.')" 1 "abreviado"
confere "$(roda 'A lista está no apêndice B.')" 1 "letra de apêndice digitada"
confere "$(roda 'Os capítulos [-@sec-a] e 9 tratam disso.')" 1 "número depois de uma referência na mesma lista"
confere "$(roda 'Como vimos no capítulo' '3, a regra vale.')" 1 "número na linha de baixo da palavra"
confere "$(roda '## Volta ao [-@sec-a]')" 1 "referência em título"
for tipo in apx tbl fig; do confere "$(roda "## Volta ao [-@$tipo-a]")" 1 "referência $tipo em título"; done
for ligacao in ', ' ' a ' ' ou ' ' até '; do confere "$(roda "Os capítulos [-@sec-a]${ligacao}9 tratam disso.")" 1 "número depois de referência, com '$ligacao'"; done
for coluna in Capítulo Capítulos; do confere "$(roda "| Marco | $coluna |" '| --- | --- |' '| Surge | 3 |')" 1 "número na coluna $coluna"; done
confere "$(roda 'Texto <!-- ver o capítulo 3 --> aqui.')" 0 "comentário HTML fica de fora"
confere "$(roda '| Marco | Cap. |' '| --- | --- |' '| Surge | 3 |')" 1 "número em coluna de capítulo"

# o caso parecido que não pode pegar
confere "$(roda 'Veja o capítulo [-@sec-a].' 'Os capítulos [-@sec-a] e [-@sec-b].')" 0 "referência cruzada passa"
confere "$(roda '| Marco | Cap. |' '| --- | --- |' '| Surge | [-@sec-a] |')" 0 "referência na coluna passa"
confere "$(roda 'O código `capítulo 3` e' '```' 'capítulo 3' '```' '![O capítulo 3 da figura](x.png)')" 0 "código e linha de figura ficam de fora"
confere "$(roda 'É o capítulo 3 da obra citada.' 'É o capítulo 2 de *The C Programming Language*.')" 0 "capítulo de outra obra passa"
confere "$(roda 'São 3 capítulos e 2 apêndices.')" 0 "contagem não é número de capítulo"

# sem argumento, a partir da raiz do livro
livro="$tmp/livro"; mkdir -p "$livro/codigos-fontes/capitulos" "$livro/codigos-fontes/apendices"
printf '# Prefácio\n' >"$livro/codigos-fontes/index.qmd"
confere "$(cd "$livro" && sh "$script" >/dev/null 2>&1; echo $?)" 0 "livro novo, sem capítulo nem apêndice, passa"
printf 'Veja o capítulo 3.\n' >"$livro/codigos-fontes/apendices/a.qmd"
confere "$(cd "$livro" && sh "$script" >/dev/null 2>&1; echo $?)" 1 "sem argumento, lê os apêndices"
rm "$livro/codigos-fontes/apendices/a.qmd"
printf 'Veja o capítulo 3.\n' >>"$livro/codigos-fontes/index.qmd"
confere "$(cd "$livro" && sh "$script" >/dev/null 2>&1; echo $?)" 1 "sem argumento, lê o prefácio"
confere "$(cd "$tmp" && sh "$script" >/dev/null 2>&1; echo $?)" 2 "fora da raiz de um livro é erro"
for falta in capitulos apendices index.qmd; do
  rm -rf "$tmp/incompleto"; cp -R "$livro" "$tmp/incompleto"; rm -rf "$tmp/incompleto/codigos-fontes/$falta"; printf '# P\n' >"$tmp/incompleto/codigos-fontes/outro.qmd"
  confere "$(cd "$tmp/incompleto" && sh "$script" >/dev/null 2>&1; echo $?)" 2 "livro sem $falta é erro de estrutura"
done
confere "$(sh "$script" "$tmp/nao-existe.qmd" >/dev/null 2>&1; echo $?)" 2 "arquivo pedido que não existe é erro"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
