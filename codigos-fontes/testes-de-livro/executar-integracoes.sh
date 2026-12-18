#!/bin/sh
# Roda os testes de integração do livro: dotnet test em cada projeto .csproj de
# testes/integracoes/ e todo testar*.sh dessa pasta. Sem nenhum, avisa e passa.
# Uso: sh executar-integracoes.sh <raiz-do-livro>
set -eu
raiz=$(CDPATH='' cd -- "${1:-.}" && pwd)
cd "$raiz"
projetos=$(find testes/integracoes -name '*.csproj' -not -path '*/bin/*' -not -path '*/obj/*' 2>/dev/null | sort || true)
scripts=$(find testes/integracoes -name 'testar*.sh' 2>/dev/null | sort || true)
if [ -z "$projetos" ] && [ -z "$scripts" ]; then
  echo "Sem testes de integração em testes/integracoes/"
  exit 0
fi
reprovados=0
if [ -n "$projetos" ] && ! command -v dotnet >/dev/null 2>&1; then
  echo "O comando dotnet não foi encontrado, e há projetos de teste em testes/integracoes/"
  exit 1
fi
for projeto in $projetos; do
  printf '== dotnet test %s\n' "$projeto"
  dotnet test "$projeto" || reprovados=$((reprovados + 1))
done
for teste in $scripts; do
  printf '== %s\n' "$teste"
  sh "$teste" || reprovados=$((reprovados + 1))
done
if [ "$reprovados" -gt 0 ]; then
  printf 'Integração: %s teste(s) reprovado(s)\n' "$reprovados"
  exit 1
fi
echo "Integração: todos passaram"
