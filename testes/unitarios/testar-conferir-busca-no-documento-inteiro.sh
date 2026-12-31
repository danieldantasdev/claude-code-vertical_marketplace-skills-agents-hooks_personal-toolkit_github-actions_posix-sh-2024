#!/bin/sh
# Testes do conferir-busca-no-documento-inteiro.sh, com testes e listas de mentira.
# Uso: sh testes/unitarios/testar-conferir-busca-no-documento-inteiro.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-busca-no-documento-inteiro.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
# linhas acusadas (erro) ou avisadas (aviso) no arquivo de teste, como "1 2 5"
linhas() { LC_ALL=C sed -n "s/^$1: [^:]*teste\.sh:\([0-9]*\): .*/\1/p" "$tmp/saida" | paste -sd ' ' -; }
rodar() { sh "$cmd" "$tmp/lista.txt" "$tmp/teste.sh" >"$tmp/saida" 2>&1; }
: >"$tmp/lista.txt"

# Uma busca no documento inteiro por linha, salvo nas que dão valor a uma variável
cat >"$tmp/teste.sh" <<'F'
grep -q 'frase' README.md || falha "sem a frase"
doc=documentacoes/x.md
grep -qF -- "$frase" "$doc" || faltou="$faltou (x)"
if grep -q 'frase' "$doc"; then ok "tem"; else falha "não tem"; fi
if ! grep -q 'frase' "$doc"; then falha "não tem"; fi
if grep -q a "$doc" && grep -q b README.md; then ok "tem"; else falha "não"; fi
! grep -q 'frase' README.md && falha "não tem"
[ "$(grep -c 'frase' README.md)" -eq 1 ] || falha "uma vez só"
linha=$(grep -F 'frase' README.md || true)
grep -F 'frase' README.md | grep -q outra || falha "x"
{ [ -f README.md ] && grep -q 'frase' README.md; } || falha "x"
grep -A2 '^## Testes' PADROES.md | grep -q x || falha "x"
grep -A 2 x PADROES.md | grep -q x || falha "x"
grep -e 'a' -e 'b' README.md || falha "x"
grep --regexp=a README.md || falha "x"
grep -q 'frase' <README.md || falha "x"
grep -q 'frase' "$1" || falha "parâmetro"
base=codigos-fontes/plugins/base
grep -q 'frase' "$base/skills/$nome/SKILL.md" || falha "x"
grep -q 'a|b; c) "d" & e' README.md 2>/dev/null || falha "x"
LC_ALL=C grep -q 'frase' README.md || falha "x"
for a in x.sh README.md; do grep -q 'frase' "$a" || falha "x"; done
for par in 'a.md|Testes' 'b.md|Regras'; do
  arq=${par%%|*}
  grep -q 'frase' "$arq" || falha "x"
done
while IFS='|' read -r arquivo frase; do
  grep -qF -- "$frase" "$base/$arquivo" || falha "x"
done <<'X'
grep -q 'texto' README.md || falha "dentro do texto"
X
	grep -q 'ção' README.md || falha "com acento, depois do texto"
grep -q \
  'frase' README.md || falha "x"
grep -q 'frase' README.md &&
  ok "tem"
if [ -f x ]; then grep -q 'frase' README.md || falha "x"; fi
grep -q 'frase' README.md && ok "tem" || falha "não"
if [ -f x ]; then :; elif grep -q 'frase' README.md; then ok "tem"; else falha "não"; fi
grep "a\" b" README.md || falha "x"
grep -q "$(printf 'a b')" README.md || falha "x"
grep -q 'a\' README.md || falha "x"
grep	-q	'frase'	README.md || falha "x"
grep -q 'frase' 2>&1 README.md || falha "x"
! grep -q 'frase' README.md || ok "tem"
true | grep -q 'frase' README.md || falha "x"
x=1;grep -q 'frase' README.md || falha "x"
{ grep -q 'frase' README.md || falha "x"; }
if [ -f x ]; then :; else grep -q 'frase' README.md || falha "x"; fi
while grep -q 'frase' README.md; do :; done
until grep -q 'frase' README.md; do :; done
grep -qF -- '-x' README.md || falha "x"
grep --file=a.txt README.md || falha "x"
grep -f a.txt README.md || falha "x"
grep -qe 'a' README.md || falha "x"
arquivo=x.sh
while IFS= read -r arquivo; do grep -q 'frase' "$arquivo" || falha "x"; done <y
F
rodar
confere "$?" 1 "sai com 1 quando há busca no documento inteiro"
confere "$(linhas erro)" "1 3 4 5 6 6 7 8 9 10 11 12 13 14 15 16 17 19 20 21 22 25 28 32 33 35 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 57" "acusa cada busca, com o arquivo escrito, em variável, no for, no read e num parâmetro"
confere "$(sed -n 1p "$tmp/saida")" "erro: $tmp/teste.sh:1: a busca olha o documento inteiro; recorte a seção antes do grep ou ponha a busca em $tmp/lista.txt, com o motivo (se ela prova ausência, use uma das formas do cabeçalho do script): grep -q 'frase' README.md" "a mensagem diz o lugar, o que fazer e a busca"

# Presença com a forma parecida com a da prova de ausência, e o arquivo escondido na variável
cat >"$tmp/teste.sh" <<'F'
if [ "$(grep -c x README.md)" -eq 0 ]; then falha "sem"; fi
if [ "$(grep -c x README.md)" -ne 1 ]; then falha "sem"; fi
if [ -z "$(grep x README.md)" ]; then falha "sem"; fi
if ! { [ -f README.md ] && grep -q x README.md; }; then falha "sem"; fi
! { [ -f README.md ] && grep -q x README.md; } && falha "sem"
[ -n "$(grep x README.md)" ] || falha "sem"
[ -z "$(grep x README.md)" ] && falha "sem"
[ "$(grep -c x README.md)" -eq 0 ] && falha "sem"
[ "$(grep -c x README.md)" -gt 0 ] || falha "sem"
[ "$(grep x README.md)" = "x" ] || falha "sem"
[ -z "$(grep x README.md | wc -l)" ] || falha "x"
if ! [ -n "$(grep x README.md)" ]; then falha "sem"; fi
if grep x README.md | grep -qv y; then falha "x"; fi
if ! grep -q x README.md; then falha "sem"; else ok "tem"; fi
if ! grep -q x README.md; then ok "x"; elif true; then falha "x"; else falha "x"; fi
if ! grep -q x README.md; then if true; then ok "x"; else falha "x"; fi; fi
if ! grep -q x README.md; then ok "x"; fi
grep -L x README.md && falha "sem"
grep --files-without-match x README.md && falha "sem"
sem=$(grep -L x README.md); [ -z "$sem" ] || falha "sem"
case "$n" in a) grep -q x README.md || falha "sem" ;; esac
doc=README.md
for a in "$doc" x.sh; do grep -q x "$a" || falha "sem"; done
um=x/SKILL.md
dois=bin/y.sh
for a in "$um" "$dois"; do grep -q x "$a" || falha "sem"; done
for a in "$1" 'x.sh'; do grep -q x "$a" || falha "sem"; done
arq=x.sh
[ -f y ] && arq=README.md
grep -q x "$arq" || falha "sem"
f() { outro=README.md; grep -q x "$outro" || falha "sem"; }
if ! grep -q x README.md
then falha "sem"; fi
volta="$volta/x"
grep -q x "$volta" || falha "sem"
grep -qL x README.md && falha "sem"
ainda=README.md
[ -f y ] && ainda=x.sh
grep -q x "$ainda" || falha "sem"
while read -r lido; do :; done
[ -f y ] && lido=x.sh
grep -q x "$lido" || falha "sem"
if grep -q \
  x README.md; then ok "tem"; else falha "sem"; fi
F
rodar
confere "$(linhas erro)" "1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 23 26 27 30 31 32 35 36 39 42 43" "acusa a presença escrita como a prova de ausência e o .md que é um dos valores da variável"

# Só passa por prova de ausência o que é uma das formas aceitas
cat >"$tmp/teste.sh" <<'F'
if [ $(grep -c x README.md) -eq 0 ]; then falha "sem"; fi
if [ $(grep -c x README.md) -ne 1 ]; then falha "sem"; fi
if ! LC_ALL=C grep -q x README.md; then falha "sem"; fi
! LC_ALL=C grep -q x README.md && falha "sem"
if [ "$(LC_ALL=C grep -c x README.md)" -eq 0 ]; then falha "sem"; fi
if ! x=$(grep a README.md); then falha "sem"; fi
if test -z "$(grep x README.md)"; then falha "sem"; fi
if [ ! "$(grep x README.md)" ]; then falha "sem"; fi
if [ 0 -eq "$(grep -c x README.md)" ]; then falha "sem"; fi
if [ "x$(grep a README.md)" = x ]; then falha "sem"; fi
if [ "$(cat y; grep x README.md)" = "" ]; then falha "sem"; fi
if [ "$(ls "$(pwd)"; grep x README.md)" = "" ]; then falha "sem"; fi
! cat y | grep -q x README.md && falha "sem"
x=$(grep a README.md)
! [ -n "$x" ] && falha "sem"
y=$(grep a README.md)
! [ -z "$y" ] || falha "sem"
z=$(grep a README.md)
if ! [ -z "$z" ]; then ok "tem"; fi
if ! LC_ALL=C LANG=C grep -q x README.md; then falha "sem"; fi
! LC_ALL=C LANG=C grep -q x README.md && falha "sem"
if ! LC_ALL=$loc grep -q x README.md; then falha "sem"; fi
if ! LC_ALL="$loc" grep -q x README.md; then falha "sem"; fi
[ -f x ] && ! LC_ALL=$loc grep -q x README.md && falha "sem"
F
rodar
confere "$(linhas erro)" "1 2 3 4 5 6 7 8 9 10 11 12 13 14 16 18 20 21 22 23 24" "acusa a busca que não está em nenhuma das formas aceitas de prova de ausência"

# A linha que começa com if e não tem then, como a de um programa awk, não esconde o que vem depois
cat >"$tmp/teste.sh" <<'F'
awk '
  if (a) b
' x
grep -q 'frase' README.md || falha "sem"
awk '
  if (a) b' x
grep -q 'frase' README.md || falha "sem"
if [ -f x ]; then falha "y"; fi
if grep -q 'frase' README.md
# comentário
then
  falha "tem"
fi
if ! grep -q 'frase' README.md
then
  falha "sem"
fi
F
rodar
confere "$(linhas erro)" "4 7 14" "acusa a busca depois de um if sem then, e junta o then da linha de baixo"
printf '%s\n' 'grep -q x README.md ||' >"$tmp/um-teste.sh"
printf '%s\n' "awk '" '  if grep -q x README.md' >"$tmp/teste.sh"
printf '%s\n' 'then falha "x"' 'if grep -q x README.md' >"$tmp/outro-teste.sh"
sh "$cmd" "$tmp/lista.txt" "$tmp/um-teste.sh" "$tmp/teste.sh" "$tmp/outro-teste.sh" >"$tmp/saida" 2>&1
confere "$(grep -o '[a-z-]*teste\.sh:[0-9]*' "$tmp/saida" | paste -sd ' ' -)" "um-teste.sh:1 teste.sh:2 outro-teste.sh:2" "confere o comando que ficou sem fim no arquivo, com o nome dele"

# O que a regra permite: o trecho recortado, a prova de ausência e o arquivo que não é .md
cat >"$tmp/teste.sh" <<'F'
sed -n '/^## Testes/,/^## Termos/p' PADROES.md | grep -q 'frase' || falha "x"
trecho=$(sed -n '/^## Testes/,/^## Termos/p' PADROES.md)
printf '%s\n' "$trecho" | grep -qF -- 'frase' || falha "x"
corpo_de README.md Desenvolver | grep -e 'a' -e 'b' >/dev/null || falha "x"
corpo_de README.md Desenvolver | grep -q -m 1 'x.md' || falha "x"
if grep -q 'frase' README.md; then falha "ainda tem"; else ok "não tem"; fi
if grep -q 'frase' README.md; then
  falha "ainda tem"
fi
grep -q 'frase' README.md && falha "ainda tem"
grep -q 'frase' README.md && faltou="$faltou (x)"
grep -q 'frase' README.md && { falha "ainda tem"; }
! grep -q 'frase' README.md || falha "ainda tem"
! grep -q 'frase' README.md || faltou="$faltou (x)"
antigas=$(grep -n 'frase' README.md || true)
[ -z "$antigas" ] || faltou="$faltou ($antigas)"
antigas=$(grep -n 'outra' README.md || true)
[ -n "$antigas" ] && falha "$antigas"
antigas="$(grep -n 'mais uma' README.md)"
if [ -z "$antigas" ]; then ok "nenhuma"; else falha "$antigas"; fi
if [ -f x ] || grep -q 'frase' README.md; then falha "x"; fi
antigas=$(grep -n 'esta' README.md)
if [ -n "$antigas" ]; then falha "$antigas"; fi
[ "$(grep -c 'frase' README.md)" -eq 0 ] || falha "ainda tem"
[ "$(grep -c 'frase' README.md)" -ne 0 ] && falha "ainda tem"
[ "$(grep -c 'frase' README.md)" -gt 0 ] && falha "ainda tem"
[ -z "$(grep 'frase' README.md)" ] || falha "ainda tem"
[ -n "$(grep 'frase' README.md)" ] && falha "ainda tem"
! [ -n "$(grep 'frase' README.md)" ] || falha "ainda tem"
if [ "$(grep -c 'frase' README.md)" -ne 0 ]; then falha "ainda tem"; fi
if [ -n "$(grep 'frase' README.md)" ]; then falha "ainda tem"; fi
if [ "$(grep -c 'frase' README.md)" -eq 0 ]; then ok "não tem"; else falha "ainda tem"; fi
if ! grep -q 'frase' README.md; then ok "não tem"; else falha "ainda tem"; fi
if grep -q 'frase' README.md
then falha "ainda tem"; fi
if [ -f x ]; then
  ok "x"
elif grep -q 'frase' README.md
then falha "ainda tem"; fi
LC_ALL=C grep -q 'frase' README.md && falha "ainda tem"
! LC_ALL=C grep -q 'frase' README.md || falha "ainda tem"
[ "$(ls "$(pwd)")" = y ] && grep -q 'frase' README.md && falha "ainda tem"
[ -f x ] || grep -q 'frase' README.md && falha "ainda tem"
LC_ALL=C LANG=$loc grep -q 'frase' README.md && falha "ainda tem"
[ ! -f x ] && grep -q 'frase' README.md && falha "ainda tem"
[ ! -f x ] || grep -q 'frase' README.md && falha "ainda tem"
! [ -f x ]; grep -q 'frase' README.md && falha "ainda tem"
troca=README.md
  troca=x.sh
grep -q 'a' "$troca" || falha "x"
[ -f x ] && so=x.sh
grep -q 'a' "$so" || falha "x"
wf=.github/workflows/ci.yml
grep -q 'frase' "$wf" || falha "x"
for a in x.sh "y.yml"; do grep -q 'frase' "$a" || falha "x"; done
grep -q 'frase' codigos-fontes/x.sh || falha "x"
grep -rq 'frase' documentacoes || falha "x"
antigas=$(git grep -n 'frase' -- '*.md') || falha "x"
# antes; grep -q 'frase' README.md || falha "x"
if [ -f x ]; then ok "x"; elif grep -q 'frase' README.md; then falha "ainda tem"; fi
if [ -f x ]; then ! grep -q 'frase' README.md || falha "ainda tem"; fi
grep -q 'frase' README.md &&
  falha "ainda tem"
! grep -q 'frase' README.md ||
  falha "ainda tem"
grep -q "a\" b.md" x.sh || falha "x"
grep -q "$(printf "a b.md c")" x.sh || falha "x"
grep -q "a b.md" x.sh || falha "x"
grep -q  'a.md' x.sh || falha "x"
[ "$(grep -c 'a' x.sh)" = "$(cat README.md)" ] || falha "x"
grep -q 'a' "$1/x.sh" || falha "x"
grep -q 'a' "${wf}" || falha "x"
for a in "$1/x.sh"; do grep -q 'a' "$a" || falha "x"; done
for a in 'x.sh' y.yml; do grep -q 'a' "$a" || falha "x"; done
for a in "$1/x.sh"
do grep -q 'a' "$a" || falha "x"; done
  fluxo=x.yml
grep -q 'a' "$fluxo" || falha "x"
grep -e 'a.md' x.sh || falha "x"
grep -f a.md x.sh || falha "x"
grep -m 1 'a.md' x.sh || falha "x"
grep -A 1 'a.md' x.sh || falha "x"
grep -B 1 'a.md' x.sh || falha "x"
grep -C 1 'a.md' x.sh || falha "x"
grep -qe 'a.md' x.sh || falha "x"
grep 'a' x.sh 2>README.md || falha "x"
grep 'a' x.sh >README.md || falha "x"
echo "rode grep x README.md"
cat <<X
grep -q 'frase' README.md || falha "x"
X
cat << "X"
grep -q 'frase' README.md || falha "x"
X
cat <<-'FIM_1'
	grep -q 'frase' README.md || falha "x"
	FIM_1
F
rodar
confere "$?" 0 "sai com 0 quando só há o que a regra permite"
confere "$(cat "$tmp/saida")" "" "não acusa o trecho recortado, a prova de ausência nem o arquivo que não é .md"

# A variável com a busca que não prova ausência, ou trocada antes da prova
cat >"$tmp/teste.sh" <<'F'
linha=$(grep 'frase' README.md)
[ -n "$linha" ] || falha "não tem"
linha=$(grep 'frase' README.md)
linha=outra
[ -z "$linha" ] || falha "x"
linha=$(grep 'frase' README.md)
[ -z "$linha" ] || ok "tem"
linha=$(grep 'frase' README.md)
[ -n "$linha" ] && ok "tem"
linha=$(grep 'frase' README.md)
[ -z "$outra" ] || falha "x"
linha=$(grep 'frase' README.md)
if [ -n "$linha" ]; then ok "tem"; fi
F
rodar
confere "$(linhas erro)" "1 3 6 8 10 12" "a busca guardada numa variável só passa quando achar a frase reprova"

# A lista de exceções
cat >"$tmp/teste.sh" <<'F'
grep '^## ' "$doc" | tr '\n' ';'
grep -q 'outra' README.md || falha "x"
F
cat >"$tmp/lista.txt" <<'F'
# comentário

busca: grep '^## ' "$doc"
motivo: compara todos os títulos
F
rodar
confere "$?" 1 "a exceção não vale para outra busca"
confere "$(linhas aviso)/$(linhas erro)" "1/2" "avisa sobre a que está na lista e reprova a que não está"
confere "$(sed -n 1p "$tmp/saida")" "aviso: $tmp/teste.sh:1: busca no documento inteiro, na lista de exceções: compara todos os títulos" "o aviso traz o motivo"
sed -i.bak 2d "$tmp/teste.sh"
rodar
confere "$?/$(linhas aviso)" "0/1" "sai com 0 quando todas estão na lista"
printf '%s\n' "grep '^## ' \"\$doc\" | wc -l" >>"$tmp/teste.sh"
rodar
confere "$?/$(linhas aviso)/$(linhas erro)" "1/1/2" "cada entrada vale para uma busca só"
printf 'x=1\n' >"$tmp/teste.sh"
rodar
confere "$?/$(cat "$tmp/saida")" "1/erro: $tmp/lista.txt: exceção sem busca igual no teste; tire-a da lista: grep '^## ' \"\$doc\"" "reprova a exceção que sobrou"

# Lista com defeito: a busca do teste está nela, e só a forma está errada
printf '%s\n' "grep -q 'a' README.md || falha x" >"$tmp/teste.sh"
printf '%s\n' "busca: grep -q 'a' README.md" >"$tmp/lista.txt"
rodar
confere "$?/$(grep -c 'busca sem motivo' "$tmp/saida")" "1/1" "reprova a exceção sem motivo, no fim da lista"
printf '%s\n' "busca: grep -q 'a' README.md" 'motivo: ' >"$tmp/lista.txt"
rodar
confere "$?/$(grep -c 'busca sem motivo' "$tmp/saida")" "1/1" "reprova o motivo vazio"
printf '%s\n' "busca: grep -q 'a' README.md" "busca: grep -q 'b' README.md" 'motivo: x' >"$tmp/lista.txt"
printf '%s\n' "grep -q 'b' README.md || falha x" >>"$tmp/teste.sh"
rodar
confere "$?/$(grep -c "busca sem motivo: grep -q 'a'" "$tmp/saida")" "1/1" "reprova a exceção sem motivo, no meio da lista"
printf '%s\n' "busca: grep -q 'a' README.md" 'motivo: x' "busca: grep -q 'b' README.md" 'motivo: y' 'motivo: z' >"$tmp/lista.txt"
rodar
confere "$?/$(grep -c 'txt:5: linha que não é' "$tmp/saida")" "1/1" "reprova o motivo sem busca"

# A exceção é achada pela busca, e não pela ordem
printf '%s\n' "grep -q 'a' README.md || falha x" "grep -q 'b' README.md || falha x" >"$tmp/teste.sh"
printf '%s\n' "busca: grep -q 'b' README.md" 'motivo: segundo' "busca: grep -q 'a' README.md" 'motivo: primeiro' >"$tmp/lista.txt"
rodar
confere "$?/$(sed 's/.*: //' "$tmp/saida" | paste -sd ' ' -)" "0/primeiro segundo" "acha a exceção pelo texto da busca, em qualquer ordem"

# Vários arquivos: a variável, a busca guardada e o comando por terminar de um não valem no outro
: >"$tmp/lista.txt"
# shellcheck disable=SC2016,SC1003 # variáveis e barra do teste de mentira
printf '%s\n' 'x=a.sh' 'grep -q a "$x" || falha x' 'l=$(grep a README.md)' 'ls \' >"$tmp/um.sh"
# shellcheck disable=SC2016 # variáveis do teste de mentira
printf '%s\n' 'grep -q a "$x" || falha x' '[ -z "$l" ] || falha x' >"$tmp/teste.sh"
sh "$cmd" "$tmp/lista.txt" "$tmp/um.sh" "$tmp/teste.sh" >"$tmp/saida" 2>&1
confere "$?/$(grep -c '^erro' "$tmp/saida")/$(linhas erro)" "1/2/1" "lê todos os arquivos, cada um com as suas variáveis"

# O que não dá para ler termina com 2
printf '%s\n' "cat <<'X'" 'grep -q a README.md || falha x' >"$tmp/teste.sh"
rodar
confere "$?/$(cat "$tmp/saida")" "2/erro: $tmp/teste.sh: não achei o fim do texto <<X; nada depois dele foi conferido" "texto <<X sem fim termina com 2"
sh "$cmd" "$tmp/lista.txt" "$tmp/teste.sh" "$tmp/um.sh" >"$tmp/saida" 2>&1
confere "$?/$(grep -c 'teste.sh: não achei o fim' "$tmp/saida")" "2/1" "texto <<X sem fim termina com 2 também antes de outro arquivo"
sh "$cmd" "$tmp/lista.txt" >"$tmp/saida" 2>&1
confere "$?/$(cat "$tmp/saida")" "2/uso: conferir-busca-no-documento-inteiro.sh LISTA ARQUIVO..." "sem arquivo de teste, diz o uso"
sh "$cmd" "$tmp/nada.txt" "$tmp/um.sh" >"$tmp/saida" 2>&1
confere "$?/$(cat "$tmp/saida")" "2/erro: não consegui ler $tmp/nada.txt" "lista que não existe termina com 2"
sh "$cmd" "$tmp/lista.txt" "$tmp" >"$tmp/saida" 2>&1
confere "$?/$(cat "$tmp/saida")" "2/erro: não consegui ler $tmp" "pasta no lugar do arquivo termina com 2"

# Com o terminal em UTF-8, o byte que não é UTF-8 não para o awk do macOS
printf "grep -q '\347\343o' README.md || falha x\n" >"$tmp/teste.sh"
LC_ALL=pt_BR.UTF-8 sh "$cmd" "$tmp/lista.txt" "$tmp/teste.sh" >"$tmp/saida" 2>&1
confere "$?/$(linhas erro)" "1/1" "lê o byte que não é UTF-8 com o terminal em UTF-8"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
