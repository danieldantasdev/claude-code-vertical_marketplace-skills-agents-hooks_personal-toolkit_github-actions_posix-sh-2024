#!/bin/sh
# Roda o comando de render de um livro (quarto render --to FORMATO), mostra a saída e falha se ela
# acusar, conforme a opção ligada: --referencia-reprova, referência cruzada não resolvida
# ("Unable to resolve crossref"); --citacao-reprova, citação não resolvida
# ("[WARNING] Citeproc: citation CHAVE not found"). O status do render nunca se perde: a saída vai para um
# arquivo, o status é guardado e só depois o arquivo é conferido (sem pipe, que esconderia o status).
# Usado pelo modelo-livro-quarto.yml quando referencia-nao-resolvida-reprova ou
# citacao-nao-resolvida-reprova é true.
# POSIX sh.
#
# Uso: renderizar-conferindo.sh [--referencia-reprova] [--citacao-reprova] COMANDO [ARGUMENTOS...]
# Sai com o status do render se ele falhar; senão, com 1 se achou um aviso de uma opção ligada, ou 0.

set -u

referencia=0
citacao=0
while [ $# -gt 0 ]; do
  case "$1" in
    --referencia-reprova) referencia=1; shift ;;
    --citacao-reprova) citacao=1; shift ;;
    *) break ;;
  esac
done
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
[ "$referencia" -eq 1 ] || [ "$citacao" -eq 1 ] || exit 0

achou=0
if [ "$referencia" -eq 1 ]; then
  linhas=$(grep 'Unable to resolve crossref' "$registro" | sort -u)
  if [ -n "$linhas" ]; then
    printf '::error::O render acusou referência cruzada não resolvida (%s ocorrência(s)):\n' "$(printf '%s\n' "$linhas" | grep -c .)"
    printf '%s\n' "$linhas"
    achou=1
  fi
fi
if [ "$citacao" -eq 1 ]; then
  linhas=$(grep '^\[WARNING\] Citeproc: citation .* not found' "$registro" | sort -u)
  if [ -n "$linhas" ]; then
    printf '::error::O render acusou citação não resolvida (%s ocorrência(s)):\n' "$(printf '%s\n' "$linhas" | grep -c .)"
    printf '%s\n' "$linhas"
    achou=1
  fi
fi
exit "$achou"
