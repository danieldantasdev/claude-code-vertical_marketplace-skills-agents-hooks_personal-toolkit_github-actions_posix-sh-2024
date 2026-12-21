#!/bin/sh
# Reprova a citação de um passo de skill ou de comando pelo número ("passo 6 da `github-criar-pr`"):
# a renumeração dos passos desatualiza a citação (PADROES.md, seção "Nomes e textos"). O passo vai pelo
# nome ("Testes em dia"). Número só vale dentro do arquivo que numera os passos, e esse caso não tem
# crase nem a palavra skill ou comando depois do "da" ou "do"; com crase, cite pelo nome. Reprova
# "passo 6 da `x`", "passos 1 e 2 do `x`" e "passo 6 da skill x"; não reprova "etapa 3", "passo 6 do
# fluxo" nem número sem o nome da skill ou do comando. Status: 0 sem citação por número, 1 com alguma (cada uma sai como
# "arquivo:linha: texto") e 2 para erro de uso.
# POSIX sh.
#
# Uso: conferir-passo-por-nome.sh ARQUIVO.md...

set -u

if [ $# -eq 0 ]; then
  echo "uso: conferir-passo-por-nome.sh ARQUIVO.md..." >&2
  exit 2
fi

crase=$(printf '\140')
padrao="[Pp]assos? [0-9]+( e [0-9]+)? d[ao]s? (skill |comando |${crase})"
achou=0
for arquivo in "$@"; do
  if [ ! -r "$arquivo" ]; then
    echo "erro: não consegui ler $arquivo" >&2
    exit 2
  fi
  achados=$(grep -nE -- "$padrao" "$arquivo")
  status=$?
  if [ "$status" -gt 1 ]; then
    echo "erro: a leitura de $arquivo falhou" >&2
    exit 2
  fi
  if [ -n "$achados" ]; then
    printf '%s\n' "$achados" | sed "s|^|$arquivo:|"
    achou=1
  fi
done
exit "$achou"
