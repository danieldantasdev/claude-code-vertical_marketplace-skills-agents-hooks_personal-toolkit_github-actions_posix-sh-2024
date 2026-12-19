#!/bin/sh
# Roda o comando de render de um livro (quarto render --to FORMATO), mostra a saída e, com
# --referencia-reprova, falha se a saída acusar referência cruzada não resolvida
# ("Unable to resolve crossref"). O status do render nunca se perde: a saída vai para um
# arquivo, o status é guardado e só depois o arquivo é conferido (sem pipe, que esconderia o status).
# Usado pelo modelo-livro-quarto.yml quando referencia-nao-resolvida-reprova é true.
# POSIX sh.
#
# Uso: renderizar-conferindo.sh [--referencia-reprova] COMANDO [ARGUMENTOS...]
# Sai com o status do render se ele falhar; senão, com 1 se achou o aviso e a opção está ligada, ou 0.

set -u

reprova=0
if [ "${1-}" = --referencia-reprova ]; then
  reprova=1
  shift
fi
if [ $# -eq 0 ]; then
  echo "erro: informe o comando do render (por exemplo: quarto render --to epub)" >&2
  exit 2
fi

registro=$(mktemp) || exit 2
trap 'rm -f "$registro"' EXIT

"$@" >"$registro" 2>&1
status=$?
cat "$registro"

[ "$status" -eq 0 ] || exit "$status"
[ "$reprova" -eq 1 ] || exit 0

linhas=$(grep 'Unable to resolve crossref' "$registro" | sort -u)
if [ -n "$linhas" ]; then
  printf '::error::O render acusou referência cruzada não resolvida (%s ocorrência(s)):\n' "$(printf '%s\n' "$linhas" | grep -c .)"
  printf '%s\n' "$linhas"
  exit 1
fi
exit 0
