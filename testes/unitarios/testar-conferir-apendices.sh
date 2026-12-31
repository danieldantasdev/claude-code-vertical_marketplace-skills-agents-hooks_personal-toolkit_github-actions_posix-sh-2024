#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-apendices.sh com apêndices, bibliografia e capítulos de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-apendices.sh
# shellcheck disable=SC2015,SC2016 # "A && B || C" do fecho e crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-apendices.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0

verificar() { # descrição, status esperado, status obtido
  if [ "$2" = "$3" ]; then printf 'ok: %s\n' "$1"; else printf 'FALHOU: %s (esperado %s, obtido %s)\n' "$1" "$2" "$3"; falhas=$((falhas + 1)); fi
}
contem() { # descrição, saída, trecho
  case "$2" in *"$3"*) printf 'ok: %s\n' "$1" ;; *) printf 'FALHOU: %s\n' "$1"; falhas=$((falhas + 1)) ;; esac
}

mkdir "$tmp/cap"
cat >"$tmp/ref.bib" <<'BIB'
@online{a, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/1}}
@online{b, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/2}}
@online{c, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/3}}
@article{d, author = {X}, title = {T}}
@inproceedings{e, author = {X}, title = {T}}
@comment{f}
BIB
printf '%s\n' '# Mundo {#sec-mundo}' 'Texto do capítulo 2 [@a] e [@b].' >"$tmp/cap/02-mundo.qmd"
printf '%s\n' '# Projeto {#sec-projeto}' 'Texto do capítulo 3 com @c, e ainda [@d; @e].' >"$tmp/cap/03-projeto.qmd"
cat >"$tmp/a.qmd" <<'QMD'
# Apêndice A

| Data | Marco | Cap. | Fonte |
| --- | --- | --- | --- |
| 1969 | Surge o C | [-@sec-mundo] | [@a] |
| 1978 | Um livro | [-@sec-mundo] e [-@sec-projeto] | [@b; @c] |
| 1990 | Outro marco | [-@sec-projeto] | [@d] |
: Tabela {#tbl-apx-a1}

## Resumo

- A linha do tempo reúne 3 linhas, de 1969 a 1990.
QMD
cat >"$tmp/d.qmd" <<'QMD'
# Apêndice D

1. **Só entra o que foi consultado.** A seção "Referências" tem 5 entradas.

A lista de referências tem 3 páginas da internet, 1 artigo e 1 trabalho de congresso. A tabela reparte as 5 entradas.

| Família | Para que serve | Entradas |
| --- | --- | --- |
| Documentação | Docs | 3 |
| Artigos | Artigos | 2 |

| Capítulo | Entradas citadas | Famílias |
| --- | --- | --- |
| 2 | 9 | Docs |

- Só entram fontes conferidas; são 5 entradas.
QMD
rodar() { sh "$script" "$tmp/ref.bib" "$1" "$2" "$tmp/cap" 2>&1; }

saida=$(rodar "$tmp/a.qmd" "$tmp/d.qmd"); status=$?
verificar "apêndices de acordo com o .bib e os capítulos passam" 0 "$status"

# Prosa de "N entradas" errada, em qualquer lugar fora de tabela.
sed 's/tem 5 entradas/tem 6 entradas/' "$tmp/d.qmd" >"$tmp/d1.qmd"
saida=$(rodar "$tmp/a.qmd" "$tmp/d1.qmd"); status=$?
verificar "N entradas errado falha" 1 "$status"
contem "aponta o número e o total" "$saida" "apêndice D diz 6 entradas, e o referencias.bib tem 5"

# Frase por tipo errada.
sed 's/3 páginas da internet, 1 artigo e 1 trabalho/4 páginas da internet, 1 artigo e 1 trabalho/' "$tmp/d.qmd" >"$tmp/d2.qmd"
saida=$(rodar "$tmp/a.qmd" "$tmp/d2.qmd"); status=$?
verificar "contagem por tipo errada falha" 1 "$status"
contem "aponta a contagem por tipo" "$saida" "o referencias.bib tem 3, 1 e 1"

# Soma da tabela de famílias errada (a outra tabela, de capítulos, não conta).
sed 's/| Artigos | Artigos | 2 |/| Artigos | Artigos | 3 |/' "$tmp/d.qmd" >"$tmp/d3.qmd"
saida=$(rodar "$tmp/a.qmd" "$tmp/d3.qmd"); status=$?
verificar "soma das famílias errada falha" 1 "$status"
contem "aponta a soma" "$saida" "a tabela de famílias do apêndice D soma 6 entradas, e o referencias.bib tem 5"

# Resumo do apêndice A com número de linhas errado.
sed 's/reúne 3 linhas/reúne 4 linhas/' "$tmp/a.qmd" >"$tmp/a1.qmd"
saida=$(rodar "$tmp/a1.qmd" "$tmp/d.qmd"); status=$?
verificar "número de linhas do apêndice A errado falha" 1 "$status"
contem "aponta as linhas" "$saida" "apêndice A diz 4 linhas, e as tabelas têm 3"

# Chave que não aparece no capítulo da linha; com dois capítulos basta um deles.
sed 's/| 1969 | Surge o C | \[-@sec-mundo\] | \[@a\] |/| 1969 | Surge o C | [-@sec-mundo] | [@c] |/' "$tmp/a.qmd" >"$tmp/a2.qmd"
saida=$(rodar "$tmp/a2.qmd" "$tmp/d.qmd"); status=$?
verificar "chave fora do capítulo da linha falha" 1 "$status"
contem "nomeia a chave e o marco" "$saida" "a chave c da linha \"Surge o C\" do apêndice A não aparece no capítulo sec-mundo"
case "$saida" in *"chave b"*|*"chave c da linha \"Um livro\""*) echo "FALHOU: acusou linha com dois capítulos"; falhas=$((falhas + 1)) ;; *) echo "ok: linha com dois capítulos passa se a chave está em um deles" ;; esac

# Linha sem referência de capítulo (número digitado não vale) e referência a capítulo que não existe.
sed 's/| 1990 | Outro marco | \[-@sec-projeto\] | \[@d\] |/| 1990 | Outro marco | 3 | [@d] |/' "$tmp/a.qmd" >"$tmp/a3.qmd"
saida=$(rodar "$tmp/a3.qmd" "$tmp/d.qmd"); status=$?
verificar "linha sem capítulo falha" 1 "$status"
contem "aponta a linha sem capítulo" "$saida" "linha do apêndice A sem referência de capítulo: Outro marco"
sed 's/| 1990 | Outro marco | \[-@sec-projeto\] | \[@d\] |/| 1990 | Outro marco | [-@sec-sumiu] | [@d] |/' "$tmp/a.qmd" >"$tmp/a4.qmd"
saida=$(rodar "$tmp/a4.qmd" "$tmp/d.qmd"); status=$?
verificar "capítulo que não existe falha" 1 "$status"
contem "aponta o capítulo inexistente" "$saida" "cita o capítulo sec-sumiu, que não existe"

# Coluna "Fonte" sem nenhuma chave: vazia, só com texto ou só com referência cruzada.
for caso in '' 'sem chave' '[-@sec-mundo]' '@fig-a' '@tbl-a' '@eq-a' '@lst-a' '@thm-a' '@Sec-a'; do
  sed "s/| 1990 | Outro marco | \[-@sec-projeto\] | \[@d\] |/| 1990 | Outro marco | [-@sec-projeto] | $caso |/" "$tmp/a.qmd" >"$tmp/a11.qmd"
  saida=$(rodar "$tmp/a11.qmd" "$tmp/d.qmd"); status=$?
  verificar "Fonte sem chave ('$caso') falha" 1 "$status"
  contem "aponta o marco da linha sem chave ('$caso')" "$saida" "linha do apêndice A sem chave na coluna \"Fonte\": Outro marco"
done

# Linha sem capítulo e sem chave: os dois achados saem de uma vez.
sed 's/| 1990 | Outro marco | \[-@sec-projeto\] | \[@d\] |/| 1990 | Outro marco | 3 | |/' "$tmp/a.qmd" >"$tmp/a12.qmd"
saida=$(rodar "$tmp/a12.qmd" "$tmp/d.qmd")
contem "linha sem capítulo e sem chave: aponta o capítulo" "$saida" "sem referência de capítulo: Outro marco"
contem "linha sem capítulo e sem chave: aponta a fonte" "$saida" "sem chave na coluna \"Fonte\": Outro marco"

# O achado da linha sem chave não apaga os anteriores.
sed 's/| \[@d\] |/| |/' "$tmp/a1.qmd" >"$tmp/a13.qmd"
saida=$(rodar "$tmp/a13.qmd" "$tmp/d.qmd")
contem "achado anterior continua na saída" "$saida" "apêndice A diz 4 linhas"
contem "achado da linha sem chave sai junto" "$saida" "sem chave na coluna \"Fonte\": Outro marco"

# Com duas chaves, cada uma é conferida.
sed 's/| \[@a\] |/| [@a; @c] |/' "$tmp/a.qmd" >"$tmp/a14.qmd"
saida=$(rodar "$tmp/a14.qmd" "$tmp/d.qmd"); status=$?
verificar "só uma das duas chaves no capítulo falha" 1 "$status"
contem "nomeia a chave que falta" "$saida" "a chave c da linha \"Surge o C\""

# Chave começada por maiúscula ou por algarismo é chave.
for chave in Zed 2020x; do
  sed "s/| \[@a\] |/| [@$chave] |/" "$tmp/a.qmd" >"$tmp/a15.qmd"
  saida=$(rodar "$tmp/a15.qmd" "$tmp/d.qmd")
  contem "chave $chave é conferida" "$saida" "a chave $chave da linha \"Surge o C\""
done

# Chave que só parece referência cruzada é chave.
for chave in livro-fig-1 figueira2020; do
  sed "s/| \\[@a\\] |/| [@$chave] |/" "$tmp/a.qmd" >"$tmp/a16.qmd"
  saida=$(rodar "$tmp/a16.qmd" "$tmp/d.qmd")
  contem "chave $chave é conferida" "$saida" "a chave $chave da linha \"Surge o C\""
done

# Fonte junto de referência cruzada na mesma célula passa.
sed 's/| \[@a\] |/| [@a] e @sec-mundo |/' "$tmp/a.qmd" >"$tmp/a17.qmd"
saida=$(rodar "$tmp/a17.qmd" "$tmp/d.qmd"); status=$?
verificar "fonte junto de referência cruzada passa" 0 "$status"

# Prefixo comum: a chave "a" não vale por estar dentro de "ab"; pontuação depois da chave e ponto dentro da chave contam.
mkdir "$tmp/cap2"
printf '%s\n' '# Mundo {#sec-mundo}' 'Capítulo 2 cita [@ab] e [@c.d].' 'Fim de frase com a chave @x:' 'e outra [@y].' >"$tmp/cap2/02-mundo.qmd"
cat >"$tmp/a5.qmd" <<'QMD'
| Data | Marco | Cap. | Fonte |
| --- | --- | --- | --- |
| 1969 | Prefixo | [-@sec-mundo] | [@a] |
| 1970 | Ponto no meio | [-@sec-mundo] | [@c.d] |
| 1971 | Dois-pontos no fim | [-@sec-mundo] | [@x] |
| 1972 | Ponto no fim | [-@sec-mundo] | [@y] |
: Tabela

- A linha do tempo reúne 4 linhas.
QMD
saida=$(sh "$script" "$tmp/ref.bib" "$tmp/a5.qmd" "$tmp/d.qmd" "$tmp/cap2" 2>&1); status=$?
verificar "só a chave de prefixo comum falha" 1 "$status"
contem "acusa a chave a, que é só prefixo de ab" "$saida" "a chave a da linha \"Prefixo\""
case "$saida" in *"chave c.d"*|*"chave x "*|*"chave y "*) echo "FALHOU: acusou chave com ponto ou pontuação depois"; falhas=$((falhas + 1)) ;; *) echo "ok: ponto no meio e pontuação depois da chave passam" ;; esac

# Três referências na mesma coluna e "N artigos" no plural.
printf '%s\n' '# Pessoas {#sec-pessoas}' 'Capítulo 17 cita [@b].' >"$tmp/cap2/17-pessoas.qmd"
printf '%s\n' '# LINQ {#sec-linq}' >"$tmp/cap2/06-linq.qmd"
printf '%s\n' '# Lições {#sec-licoes}' >"$tmp/cap2/19-licoes.qmd"
cat >"$tmp/a6.qmd" <<'QMD'
| Data | Marco | Cap. | Fonte |
| --- | --- | --- | --- |
| 2005 | Vários capítulos | [-@sec-linq], [-@sec-pessoas] e [-@sec-licoes] | [@b] |
: Tabela

- A linha do tempo reúne 1 linhas.
QMD
sh "$script" "$tmp/ref.bib" "$tmp/a6.qmd" "$tmp/d.qmd" "$tmp/cap2" >/dev/null 2>&1; status=$?
verificar "três capítulos na coluna passam" 0 "$status"

# O capítulo é o arquivo que declara o {#id}, e não o que só o cita; o título pode ter outro atributo e o id, "_".
mkdir "$tmp/cap3"
printf '%s\n' '# Antes {#sec-antes}' 'Ver @sec-mundo_novo.' >"$tmp/cap3/01-antes.qmd"
printf '%s\n' '# Mundo {#sec-mundo_novo .unnumbered}' 'Texto [@a].' >"$tmp/cap3/02-mundo.qmd"
printf '%s\n' '| Data | Marco | Cap. | Fonte |' '| --- | --- | --- | --- |' '| 1969 | Surge o C | [-@sec-mundo_novo] | [@a] |' '' '- A linha do tempo reúne 1 linhas.' >"$tmp/a10.qmd"
saida=$(sh "$script" "$tmp/ref.bib" "$tmp/a10.qmd" "$tmp/d.qmd" "$tmp/cap3" 2>&1); status=$?
verificar "capítulo com atributo no título é achado pelo id declarado" 0 "$status"
sed 's/1 artigo e 1 trabalho/2 artigos e 1 trabalho/; s/3 páginas/2 páginas/' "$tmp/d.qmd" >"$tmp/d4.qmd"
saida=$(rodar "$tmp/a.qmd" "$tmp/d4.qmd"); status=$?
verificar "contagem por tipo com plural errada falha" 1 "$status"
contem "aponta o plural" "$saida" "apêndice D diz 2 páginas da internet, 2 artigos e 1 trabalho(s)"

# Linha de tabela com \| no marco e valor não numérico na tabela de famílias.
sed 's/| 1969 | Surge o C | \[-@sec-mundo\] | \[@a\] |/| 1969 | Surge o C \| ou B | [-@sec-mundo] | [@a] |/' "$tmp/a.qmd" >"$tmp/a7.qmd"
saida=$(rodar "$tmp/a7.qmd" "$tmp/d.qmd"); status=$?
verificar "linha com | dentro do marco falha" 1 "$status"
contem "aponta a linha sem as quatro colunas" "$saida" "linha de tabela do apêndice A sem as quatro colunas"
sed 's/| Artigos | Artigos | 2 |/| Artigos | Artigos | ~2 |/' "$tmp/d.qmd" >"$tmp/d5.qmd"
saida=$(rodar "$tmp/a.qmd" "$tmp/d5.qmd"); status=$?
verificar "valor não numérico na tabela de famílias falha" 1 "$status"
contem "aponta o valor" "$saida" "valor que não é número na tabela de famílias do apêndice D: ~2"

# Normalização do tipo (@Online em maiúscula).
sed 's/^@online{a/@Online{a/' "$tmp/ref.bib" >"$tmp/ref-maiuscula.bib"
sh "$script" "$tmp/ref-maiuscula.bib" "$tmp/a.qmd" "$tmp/d.qmd" "$tmp/cap" >/dev/null 2>&1; status=$?
verificar "tipo da entrada em maiúscula é contado" 0 "$status"
# "N entradas" dentro de tabela não conta, e chave da coluna Fonte com ponto no fim vale sem o ponto.
sed 's/| 2 | 9 | Docs |/| 2 | 99 entradas citadas | Docs |/' "$tmp/d.qmd" >"$tmp/d6.qmd"
sh "$script" "$tmp/ref.bib" "$tmp/a.qmd" "$tmp/d6.qmd" "$tmp/cap" >/dev/null 2>&1; status=$?
verificar "N entradas dentro de tabela não é conferido" 0 "$status"
cat >"$tmp/a9.qmd" <<'QMD'
| Data | Marco | Cap. | Fonte |
| --- | --- | --- | --- |
| 1972 | Ponto no fim da chave da fonte | [-@sec-mundo] | @ab. |
: Tabela

- A linha do tempo reúne 1 linhas.
QMD
sh "$script" "$tmp/ref.bib" "$tmp/a9.qmd" "$tmp/d.qmd" "$tmp/cap2" >/dev/null 2>&1; status=$?
verificar "chave da coluna Fonte com ponto no fim passa" 0 "$status"

# Entrada vazia: apêndices e .bib sem conteúdo passam; pasta sem capítulos acusa as linhas do apêndice A.
: >"$tmp/vazio.qmd"
: >"$tmp/vazio.bib"
sh "$script" "$tmp/vazio.bib" "$tmp/vazio.qmd" "$tmp/vazio.qmd" "$tmp/cap" >/dev/null 2>&1; status=$?
verificar "bib e apêndices vazios passam" 0 "$status"
mkdir "$tmp/sem-cap"
saida=$(sh "$script" "$tmp/ref.bib" "$tmp/a.qmd" "$tmp/d.qmd" "$tmp/sem-cap" 2>&1); status=$?
verificar "pasta sem capítulos falha" 1 "$status"
contem "aponta o capítulo que não existe" "$saida" "que não existe"

sh "$script" "$tmp/nao-existe.bib" >/dev/null 2>&1; status=$?
verificar "bibliografia ausente dá status 2" 2 "$status"
sh "$script" "$tmp/ref.bib" "$tmp/nao-existe.qmd" "$tmp/d.qmd" "$tmp/cap" >/dev/null 2>&1; status=$?
verificar "apêndice A ausente dá status 2" 2 "$status"
sh "$script" "$tmp/ref.bib" "$tmp/a.qmd" "$tmp/nao-existe.qmd" "$tmp/cap" >/dev/null 2>&1; status=$?
verificar "apêndice D ausente dá status 2" 2 "$status"
sh "$script" "$tmp/ref.bib" "$tmp/a.qmd" "$tmp/d.qmd" "$tmp/nao-existe" >/dev/null 2>&1; status=$?
verificar "pasta de capítulos ausente dá status 2" 2 "$status"

# Tabela de famílias sem a coluna "Entradas" (como a do livro do .NET) não é conferida: o texto de uma coluna não vira número.
cat >"$tmp/d-sem-coluna.qmd" <<'QMD'
# Apêndice D

Tem 5 entradas.

| Família | Para que serve | Exemplos de uso |
| --- | --- | --- |
| Documentação | Docs | CLR, BCL |
| Artigos | Artigos | Capítulos 10 e 12 |
QMD
sh "$script" "$tmp/ref.bib" "$tmp/a.qmd" "$tmp/d-sem-coluna.qmd" "$tmp/cap" >/dev/null 2>&1; status=$?
verificar "tabela de famílias sem a coluna Entradas passa" 0 "$status"

# A coluna "Entradas" é achada pelo nome, em qualquer posição: no meio da tabela, com a soma errada, falha.
cat >"$tmp/d-coluna-meio.qmd" <<'QMD'
# Apêndice D

Tem 5 entradas.

| Família | Entradas | Para que serve |
| --- | --- | --- |
| Documentação | 4 | Docs |
| Artigos | 2 | Artigos |
QMD
saida=$(sh "$script" "$tmp/ref.bib" "$tmp/a.qmd" "$tmp/d-coluna-meio.qmd" "$tmp/cap" 2>&1); status=$?
verificar "coluna Entradas no meio com soma errada falha" 1 "$status"
contem "aponta a soma da coluna do meio" "$saida" "a tabela de famílias do apêndice D soma 6 entradas, e o referencias.bib tem 5"


[ "$falhas" -eq 0 ] && echo "todos os testes passaram" || { echo "$falhas falha(s)"; exit 1; }
