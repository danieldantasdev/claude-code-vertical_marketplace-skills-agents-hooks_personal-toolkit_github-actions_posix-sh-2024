#!/bin/sh
# Testes do passo "Estrutura do projeto novo" em modelo-estrutura.yml, com o script do central
# simulado (e, no fim, o de verdade) dentro de .central. Roda o passo como o GitHub o roda: sh -e.
# Uso: sh testes/unitarios/testar-estrutura-modelo.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
modelo="$raiz/.github/workflows/modelo-estrutura.yml"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
contem() {
  case $1 in *"$2"*) printf 'ok    %s\n' "$3" ;; *) printf 'FALHA %s (não achei "%s" em "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)) ;; esac
}

# Extrai o script do passo
awk '/- name: Estrutura do projeto novo/ { f = 1 } f && /run: \|/ { r = 1; next } r && /^      - / { exit } r { sub(/^          /, ""); print }' "$modelo" >"$tmp/passo.sh"
[ -s "$tmp/passo.sh" ] || { echo "FALHA não achei o passo da estrutura em $modelo"; exit 1; }

# Um projeto (com espaço no caminho) com o script do central simulado em .central
projeto="$tmp/projeto com espaço"
mkdir -p "$projeto/.central/codigos-fontes/workflows"
cat >"$projeto/.central/codigos-fontes/workflows/conferir-estrutura-do-projeto.sh" <<'F'
#!/bin/sh
printf '%s\n' "$*" >>"${LOG:-/dev/null}"
exit "${SAIDA_SIMULADA:-0}"
F

# roda <obrigatoria> [VAR=valor ...]: devolve "código|saída"
roda() {
  obrigatoria=$1
  shift
  saida=$(cd "$projeto" && env OBRIGATORIA="$obrigatoria" "$@" sh -e "$tmp/passo.sh" 2>&1)
  echo "$?|$saida"
}
codigo() { echo "${1%%|*}"; }

: >"$tmp/log"
r=$(roda false LOG="$tmp/log")
confere "$(codigo "$r")" 0 "sem estrutura-obrigatoria, o script limpo passa"
confere "$(cat "$tmp/log")" "--aviso ." "sem estrutura-obrigatoria, o script recebe --aviso e a raiz"

: >"$tmp/log"
r=$(roda true LOG="$tmp/log")
confere "$(codigo "$r")" 0 "com estrutura-obrigatoria, o script limpo passa"
confere "$(cat "$tmp/log")" "." "com estrutura-obrigatoria, o script recebe só a raiz"

# o código do script vira o código do passo
r=$(roda true SAIDA_SIMULADA=1)
confere "$(codigo "$r")" 1 "achado do script reprova o passo"
r=$(roda false SAIDA_SIMULADA=2)
confere "$(codigo "$r")" 2 "erro do script reprova o passo, mesmo com aviso"

# modo de falha: sem o script do central, o passo falha, e por causa dele
rm "$projeto/.central/codigos-fontes/workflows/conferir-estrutura-do-projeto.sh"
r=$(roda false)
confere "$([ "$(codigo "$r")" -ne 0 ] && echo falha || echo passa)" falha "sem o script do central o passo falha"
contem "$r" "conferir-estrutura-do-projeto.sh" "a mensagem cita o script que falta"

# o script de verdade, no passo: o achado avisa por padrão e reprova com estrutura-obrigatoria
rm -rf "$projeto"
mkdir -p "$projeto/codigos-fontes" "$projeto/documentacoes" "$projeto/testes"
ln -s "$raiz" "$projeto/.central"
printf '# Projeto\n' >"$projeto/CLAUDE.md"
printf '# Padrões\n' >"$projeto/PADROES.md"
printf '# Roteiro\n' >"$projeto/ROADMAP.md"
printf '# Projeto\nCom (preencher) aqui\n' >"$projeto/README.md"
r=$(roda false)
confere "$(codigo "$r")" 0 "com o script de verdade, o achado só avisa por padrão"
contem "$r" "::warning::README.md:2: marcador (preencher esquecido" "o aviso cita o arquivo e a linha"
r=$(roda true)
confere "$(codigo "$r")" 1 "com o script de verdade, o achado reprova com estrutura-obrigatoria"
contem "$r" "::error::README.md:2: marcador (preencher esquecido" "o erro cita o arquivo e a linha"

[ "$falhas" -eq 0 ] && exit 0
printf '%s caso(s) falharam\n' "$falhas"
exit 1
