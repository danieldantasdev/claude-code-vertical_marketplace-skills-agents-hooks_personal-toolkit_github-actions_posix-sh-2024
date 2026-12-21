#!/bin/sh
# Testes do conferir-echo-de-argumentos.sh, com arquivos de teste de mentira.
# Uso: sh testes/unitarios/testar-conferir-echo-de-argumentos.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-echo-de-argumentos.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
avisos() { printf '%s\n' "$1" | grep -c '^aviso:'; }

# Cada linha ruim é um echo que traz um argumento ($*, $@ ou $1 a $9), entre aspas ou não, com ou sem opção
cat >"$tmp/ruim.sh" <<'F'
echo "$*" >>"$LOG"
echo "quarto $*" >>"$LOG"
  echo "argumentos: $@" >"$LOG"
echo "validou: $3" >>"$LOG"
if true; then echo "$1|$2"; fi
echo -n "$*" >>"$LOG"
echo -e "a$1" >>"$LOG"
echo "x" "$*" >>"$LOG"
echo $* >>"$LOG"
echo $1 >>"$LOG"
echo "a\tb $1" >>"$LOG"
F
saida=$(sh "$cmd" "$tmp/ruim.sh" 2>&1)
confere "$?" 1 "sai com 1 quando há echo de argumento"
confere "$(avisos "$saida")" 11 "avisa uma vez por linha ruim: echo no início, no meio, depois de if, com -n e -e, com outro argumento depois, sem aspas, com barra invertida antes do argumento"
confere "$(printf '%s\n' "$saida" | head -1)" "aviso: $tmp/ruim.sh:1: o echo do dash interpreta barra invertida no argumento; grave com printf '%s\\n'" "a mensagem diz o arquivo, a linha e o que fazer"

# O que não é echo de argumento fica de fora
cat >"$tmp/boa.sh" <<'F'
# echo "$*" dentro de comentário
  # echo "$@" também
printf '%s\n' "$*" >>"$LOG"
echo "texto fixo" >>"$LOG"
if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "${1%%|*}"
echo 'aspas simples $*'
echo "\$1 protegido pela barra invertida"
echo "$0 é o nome do script, não um argumento"
echo "$?|$saida"
printf 'ecoar "$*"\n'
eco "$*"
F
saida=$(sh "$cmd" "$tmp/boa.sh" 2>&1)
confere "$?" 0 "sai com 0 sem echo de argumento"
confere "$saida" "" "não imprime nada sem achado (comentário, printf, texto fixo, contador, o parâmetro com chaves, a aspa simples, o cifrão protegido e o $0 ficam de fora)"

# Limites conhecidos (documentados no cabeçalho do script): a heurística não vê estas formas
cat >"$tmp/limite.sh" <<'F'
echo "it's $*" >>"$LOG"
echo "$saida" >>"$LOG"
F
saida=$(sh "$cmd" "$tmp/limite.sh" 2>&1)
confere "$?" 0 "limite conhecido: aspa simples no meio do texto e echo de variável com texto livre não são vistos"

# Vários arquivos: só o ruim é acusado, e o aviso diz qual
saida=$(sh "$cmd" "$tmp/boa.sh" "$tmp/ruim.sh" 2>&1)
confere "$?" 1 "com um arquivo bom e um ruim, sai com 1"
confere "$(printf '%s\n' "$saida" | grep -c "boa.sh")" 0 "com um arquivo bom e um ruim, não cita o bom"
saida=$(sh "$cmd" "$tmp/ruim.sh" "$tmp/boa.sh" 2>&1)
confere "$?" 1 "com o ruim primeiro, também sai com 1"

# Arquivo com nome estranho
mkdir "$tmp/pasta com espaço"
cp "$tmp/ruim.sh" "$tmp/pasta com espaço/testar x.sh"
saida=$(sh "$cmd" "$tmp/pasta com espaço/testar x.sh" 2>&1)
confere "$(avisos "$saida")" 11 "caminho com espaço funciona"

# Erro de uso e falha da ferramenta nunca viram saída 0
sh "$cmd" >/dev/null 2>&1
confere "$?" 2 "sem arquivo, sai com 2"
saida=$(sh "$cmd" "$tmp/nao-existe.sh" 2>&1)
confere "$?" 2 "arquivo que não existe: sai com 2"
confere "$saida" "erro: o arquivo não existe: $tmp/nao-existe.sh" "arquivo que não existe: mensagem em português"
mkdir "$tmp/mktemp-falso"
printf '#!/bin/sh\nexit 1\n' >"$tmp/mktemp-falso/mktemp"
chmod +x "$tmp/mktemp-falso/mktemp"
saida=$(PATH="$tmp/mktemp-falso:$PATH" sh "$cmd" "$tmp/ruim.sh" 2>&1)
confere "$?" 2 "mktemp que falha: sai com 2, e não 0 como se estivesse limpo"
confere "$(printf '%s\n' "$saida" | grep -c '^erro: não consegui criar o arquivo temporário')" 1 "mktemp que falha: diz que não conseguiu criar o arquivo"
mkdir "$tmp/grep-falso"
printf '#!/bin/sh\nexit 3\n' >"$tmp/grep-falso/grep"
chmod +x "$tmp/grep-falso/grep"
saida=$(PATH="$tmp/grep-falso:$PATH" sh "$cmd" "$tmp/ruim.sh" 2>&1)
confere "$?" 2 "grep que falha com 3: sai com 2, e não 0 como se estivesse limpo"
printf '#!/bin/sh\nexit 2\n' >"$tmp/grep-falso/grep"
PATH="$tmp/grep-falso:$PATH" sh "$cmd" "$tmp/ruim.sh" >/dev/null 2>&1
confere "$?" 2 "grep que falha com 2 (erro de leitura): sai com 2"
confere "$(printf '%s\n' "$saida" | grep -c '^erro: não consegui ler')" 1 "grep que falha: diz que não conseguiu ler"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
