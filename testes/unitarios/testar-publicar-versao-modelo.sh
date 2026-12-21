#!/bin/sh
# Testes do passo "Publicar a versão" em modelo-publicar.yml, com git e versao-publicar simulados.
# Uso: sh testes/unitarios/testar-publicar-versao-modelo.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
modelo="$raiz/.github/workflows/modelo-publicar.yml"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# Extrai o script do passo
awk '/- name: Publicar a versão/ { f = 1 } f && /run: \|/ { r = 1; next } r && /^      - / { exit } r { sub(/^          /, ""); print }' "$modelo" >"$tmp/passo.sh"
[ -s "$tmp/passo.sh" ] || { echo "FALHA não achei o passo em $modelo"; exit 1; }

mkdir -p "$tmp/bin" "$tmp/obra/.repositorio-central/codigos-fontes/plugins/base/bin"
cat >"$tmp/bin/git" <<'F'
#!/bin/sh
printf '%s\n' "git $*" >>"$GIT_LOG"
F
chmod +x "$tmp/bin/git"
cat >"$tmp/obra/.repositorio-central/codigos-fontes/plugins/base/bin/versao-publicar" <<'F'
#!/bin/sh
printf '%s\n' "argumentos: $*" >"$ARGS_LOG"
echo publicar >>"$GIT_LOG"
exit "${PUBLICAR_SAIDA:-0}"
F

# roda <mover> <fechar> [VAR=valor ...]: devolve "código|argumentos recebidos"
roda() {
  mover=$1 fechar=$2
  shift 2
  : >"$tmp/args"
  : >"$tmp/git.log"
  (cd "$tmp/obra" && env PATH="$tmp/bin:$PATH" MOVER="$mover" FECHAR="$fechar" ARGS_LOG="$tmp/args" GIT_LOG="$tmp/git.log" "$@" sh -e "$tmp/passo.sh" >/dev/null 2>&1)
  codigo=$?
  echo "$codigo|$(cat "$tmp/args")"
}

confere "$(roda false false)" "0|argumentos: " "sem opções chama o comando sem argumentos"
confere "$(roda true false)" "0|argumentos: --mover-principal" "mover-tag-principal passa --mover-principal"
confere "$(roda false true)" "0|argumentos: --fechar-milestone" "fechar-milestone passa --fechar-milestone"
confere "$(roda true true)" "0|argumentos: --mover-principal --fechar-milestone" "as duas opções passam juntas e nesta ordem"
confere "$(roda talvez sim)" "0|argumentos: " "valor que não é true não liga nenhuma opção"
confere "$(roda true false PUBLICAR_SAIDA=3 | cut -d'|' -f1)" 3 "falha do versao-publicar reprova o passo"

roda false false >/dev/null
confere "$(tail -1 "$tmp/git.log")" publicar "o versao-publicar roda depois da configuração do git"
confere "$(grep -c 'user.name github-actions\[bot\]' "$tmp/git.log")" 1 "configura o nome do autor antes de publicar"
confere "$(grep -c 'user.email 41898282+github-actions\[bot\]@users.noreply.github.com' "$tmp/git.log")" 1 "configura o e-mail do autor antes de publicar"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
