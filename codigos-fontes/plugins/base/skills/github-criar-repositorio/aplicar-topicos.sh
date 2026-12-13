#!/bin/sh
# Monta e aplica os tópicos (topics) de um repositório: os do conjunto padrão
# (topicos/comum.txt + topicos/<conjunto>.txt) mais os do tema, até o limite do GitHub.
# Regras do GitHub: até 20 tópicos; cada um com até 50 caracteres, só letras minúsculas,
# números e hífen, começando por letra ou número.
# Substitui todos os tópicos do repositório de uma vez.
# POSIX sh. Requer gh e jq (exceto com --listar).
#
# Uso: aplicar-topicos.sh [--listar] DONO/REPO CONJUNTO [TÓPICOS separados por vírgula]
# CONJUNTO vazio (""): só os tópicos de topicos/comum.txt.
# --listar: só valida e mostra a lista final, sem mexer no GitHub.

set -eu

erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }

listar=0
[ "${1-}" = "--listar" ] && { listar=1; shift; }
[ $# -ge 2 ] || erro "uso: aplicar-topicos.sh [--listar] DONO/REPO CONJUNTO [TÓPICOS]"
repo=$1 conjunto=$2 extras=${3-}

dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)/topicos
[ -z "$conjunto" ] || [ -f "$dir/$conjunto.txt" ] || erro "conjunto de tópicos desconhecido: $conjunto (veja $dir)"

lista=$(
  {
    cat "$dir/comum.txt"
    [ -z "$conjunto" ] || cat "$dir/$conjunto.txt"
    printf '%s\n' "$extras" | tr ',' '\n'
  } | tr '[:upper:]' '[:lower:]' | tr ' _' '--' | sed 's/^-*//; s/-*$//' | awk 'NF && !visto[$0]++'
)

invalidos=$(printf '%s\n' "$lista" | grep -Ev '^[a-z0-9][a-z0-9-]{0,49}$' || true)
[ -z "$invalidos" ] || erro "tópicos inválidos (só minúsculas, números e hífen, até 50 caracteres): $(printf '%s' "$invalidos" | tr '\n' ' ')"

qtd=$(printf '%s\n' "$lista" | grep -c . || true)
[ "$qtd" -le 20 ] || erro "são $qtd tópicos; o GitHub aceita até 20"
[ "$qtd" -eq 20 ] || printf 'aviso: %s tópicos; o padrão é usar os 20 que o GitHub permite\n' "$qtd" >&2

printf 'Tópicos (%s): %s\n' "$qtd" "$(printf '%s' "$lista" | tr '\n' ',' | sed 's/,/, /g')"
[ "$listar" -eq 0 ] || exit 0

command -v jq >/dev/null 2>&1 || erro "jq não encontrado"
printf '%s\n' "$lista" | jq -R . | jq -sc '{names: .}' |
  gh api -X PUT "repos/$repo/topics" --input - >/dev/null
