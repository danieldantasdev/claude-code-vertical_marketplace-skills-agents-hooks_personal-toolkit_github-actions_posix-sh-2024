#!/bin/sh
# Reprova os passos de workflow (um "run:" no YAML) que têm mais de uma condição e que nenhum teste
# de modelo exercita. Conta cada if, elif, while, until, case, && e || do script do passo (linhas
# de comentário ficam de fora); mais de uma delas faz o passo precisar de teste de comportamento
# (PADROES.md, seção "Testes"). Um passo está coberto quando o nome dele aparece num arquivo
# testar-*-modelo.sh da pasta de testes. A contagem é uma heurística: palavra dentro de texto de
# mensagem também conta. Status: 0 com todos os passos cobertos, 1 com algum passo sem teste e 2 para
# erro de uso.
# POSIX sh.
#
# Uso: conferir-passos-de-workflow.sh [--testes PASTA] WORKFLOW.yml...
#   --testes PASTA  pasta dos testes de modelo (padrão: testes/unitarios)

set -u

testes=testes/unitarios
if [ "${1:-}" = --testes ]; then
  [ $# -ge 2 ] || { echo "erro: --testes pede uma pasta" >&2; exit 2; }
  testes=$2
  shift 2
fi
if [ $# -eq 0 ]; then
  echo "uso: conferir-passos-de-workflow.sh [--testes PASTA] WORKFLOW.yml..." >&2
  exit 2
fi
[ -d "$testes" ] || { echo "erro: a pasta de testes não existe: $testes" >&2; exit 2; }
for arquivo in "$@"; do
  [ -f "$arquivo" ] || { echo "erro: o arquivo não existe: $arquivo" >&2; exit 2; }
done

lista=$(mktemp) || exit 2
passos=$(mktemp) || exit 2
trap 'rm -f "$lista" "$passos"' EXIT

for arquivo in "$@"; do
  awk '
    function indentacao(linha) { match(linha, /^ */); return RLENGTH }
    function fecha() {
      if (nome != "" && condicoes > 1) printf "%s\t%d\n", nome, condicoes
      nome = ""; condicoes = 0; emrun = 0; bloco = 0
    }
    function conta(linha,    n, t) {
      if (linha ~ /^[[:space:]]*#/) return 0
      n = 0
      t = linha
      n += gsub(/&&/, "", t)
      n += gsub(/\|\|/, "", t)
      n += gsub(/(^|[^[:alnum:]_.$-])(if|elif|while|until|case)[[:space:]]/, "", t)
      return n
    }
    # um passo novo começa numa linha "- chave:" (o nome pode vir depois do id ou do uses)
    /^[[:space:]]*- [a-z-]+:/ { fecha(); passo = indentacao($0) }
    {
      linha = $0
      if (bloco) {
        if (linha ~ /^[[:space:]]*$/ || indentacao(linha) > chave) { condicoes += conta(linha); next }
        bloco = 0
      }
      if (linha ~ /^[[:space:]]*- /) sub(/- /, "  ", linha)
      if (linha ~ /^[[:space:]]*name:/ && indentacao(linha) == passo + 2) {
        v = linha; sub(/^[[:space:]]*name:[[:space:]]*/, "", v)
        gsub(/^["\047]|["\047][[:space:]]*$/, "", v)
        nome = v
      } else if (linha ~ /^[[:space:]]*run:/ && indentacao(linha) == passo + 2) {
        v = linha; sub(/^[[:space:]]*run:[[:space:]]*/, "", v)
        if (v ~ /^[|>][-+]?[[:space:]]*$/) { bloco = 1; chave = indentacao(linha) }
        else condicoes += conta(v)
      }
    }
    END { fecha() }
  ' "$arquivo" >"$passos" || { echo "erro: não consegui ler os passos de $arquivo" >&2; exit 2; }
  while IFS="$(printf '\t')" read -r passo condicoes; do
    if ! grep -qF -- "$passo" "$testes"/testar-*-modelo.sh 2>/dev/null; then
      printf '%s\t%s\t%s\n' "$arquivo" "$passo" "$condicoes" >>"$lista"
    fi
  done <"$passos"
done

while IFS="$(printf '\t')" read -r arquivo passo condicoes; do
  printf 'erro: %s: o passo "%s" tem %s condições e nenhum teste de modelo o exercita\n' "$(basename "$arquivo")" "$passo" "$condicoes"
done <"$lista"
[ ! -s "$lista" ]
