#!/bin/sh
# Testes do passo "Procurar a solução ou o projeto" em modelo-ci-dotnet.yml, com pastas de verdade.
# Uso: sh testes/unitarios/testar-procurar-projeto-dotnet-modelo.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
modelo="$raiz/.github/workflows/modelo-ci-dotnet.yml"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# Extrai o script do passo
awk '/- name: Procurar a solução ou o projeto/ { f = 1 } f && /run: \|/ { r = 1; next } r && /^      - / { exit } r { sub(/^          /, ""); print }' "$modelo" >"$tmp/passo.sh"
[ -s "$tmp/passo.sh" ] || { echo "FALHA não achei o passo em $modelo"; exit 1; }

# roda <caminho>: devolve "existe=...|aviso" (aviso = sim quando a saída traz ::notice::)
roda() {
  : >"$tmp/saida"
  texto=$(CAMINHO="$1" GITHUB_OUTPUT="$tmp/saida" sh -e "$tmp/passo.sh" 2>&1)
  aviso=não
  case "$texto" in *"::notice::"*) aviso=sim ;; esac
  echo "$(cat "$tmp/saida")|$aviso"
}

mkdir -p "$tmp/Livro com espaço" "$tmp/varios" "$tmp/com-sln" "$tmp/com-slnx" "$tmp/com-csproj" "$tmp/vazia" "$tmp/so-subpasta/src"
: >"$tmp/com-sln/App.sln"
: >"$tmp/com-slnx/App.slnx"
: >"$tmp/com-csproj/App.csproj"
: >"$tmp/vazia/LEIAME.md"
: >"$tmp/so-subpasta/src/App.csproj"
: >"$tmp/arquivo.sln"
: >"$tmp/Livro com espaço/App.csproj"
: >"$tmp/varios/A.csproj"
: >"$tmp/varios/B.csproj"
: >"$tmp/varios/App.sln"

confere "$(roda "$tmp/com-sln")" "existe=sim|não" "pasta com .sln compila"
confere "$(roda "$tmp/com-slnx")" "existe=sim|não" "pasta com .slnx compila"
confere "$(roda "$tmp/com-csproj")" "existe=sim|não" "pasta com .csproj compila"
confere "$(roda "$tmp/arquivo.sln")" "existe=sim|não" "caminho que é um arquivo compila"
confere "$(roda "$tmp/vazia")" "existe=não|sim" "pasta sem solução nem projeto avisa e não compila"
confere "$(roda "$tmp/so-subpasta")" "existe=não|sim" "projeto só numa subpasta não conta"
confere "$(roda "$tmp/nao-existe")" "existe=não|sim" "caminho que não existe avisa e não compila"

confere "$(roda "$tmp/Livro com espaço")" "existe=sim|não" "caminho com espaço compila"
confere "$(roda "$tmp/varios")" "existe=sim|não" "pasta com vários projetos e uma solução compila"
confere "$(roda "")" "existe=não|sim" "caminho vazio avisa e não compila"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
