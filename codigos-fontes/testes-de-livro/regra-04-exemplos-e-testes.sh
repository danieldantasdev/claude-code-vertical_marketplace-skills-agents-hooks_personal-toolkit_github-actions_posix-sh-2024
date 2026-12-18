#!/bin/sh
# Regra 4: todo exemplo de <pasta>/codigo/ aparece em algum teste de testes/, e todo exemplo
# que um teste copia (CopiarExemplo("nome")) existe. Exemplo que não dá para testar (rede,
# ferramenta que o CI não tem) fica em testes/exemplos-sem-teste.txt, uma linha por exemplo:
# "nome-da-pasta: motivo".
# Uso: sh regra-04-exemplos-e-testes.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
iniciar "${1:-.}" "${2:-}"

if [ ! -d "$pasta/codigo" ]; then
  ok "livro sem exemplos de código"
  terminar
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
if [ -d testes ]; then
  find testes -type f \( -name '*.cs' -o -name '*.sh' \) -not -path '*/bin/*' -not -path '*/obj/*' >"$tmp/testes"
else
  : >"$tmp/testes"
fi

sem_teste=""
for exemplo in "$pasta"/codigo/*/; do
  [ -d "$exemplo" ] || continue
  nome=$(basename "$exemplo")
  if [ -f testes/exemplos-sem-teste.txt ] && grep -qE "^$nome:[[:space:]]*[^[:space:]]" testes/exemplos-sem-teste.txt; then continue; fi
  achou=nao
  while IFS= read -r arquivo; do
    if grep -qF -- "\"$nome\"" "$arquivo"; then achou=sim; break; fi
  done <"$tmp/testes"
  [ "$achou" = sim ] || sem_teste="$sem_teste $nome"
done
if [ -z "$sem_teste" ]; then ok "todo exemplo tem teste"; else falha "exemplos sem teste:$sem_teste"; fi

sem_exemplo=""
while IFS= read -r arquivo; do
  grep -oE 'CopiarExemplo\("[^"]+"' "$arquivo" | sed -E 's/CopiarExemplo\("//; s/"$//' >"$tmp/nomes" || true
  while IFS= read -r nome; do
    [ -d "$pasta/codigo/$nome" ] || sem_exemplo="$sem_exemplo $nome"
  done <"$tmp/nomes"
done <"$tmp/testes"
if [ -z "$sem_exemplo" ]; then ok "todo teste aponta para um exemplo que existe"; else falha "testes que apontam para exemplo inexistente:$sem_exemplo"; fi
terminar
