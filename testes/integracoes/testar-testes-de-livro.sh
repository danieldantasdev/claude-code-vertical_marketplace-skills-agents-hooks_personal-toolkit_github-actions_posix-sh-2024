#!/bin/sh
# Testes dos executores de teste de livro (codigos-fontes/testes-de-livro/executar-*.sh) com um
# livro de mentira: os três tipos passam juntos, e um teste reprovado de qualquer tipo reprova o todo.
# Uso: sh testes/integracoes/testar-testes-de-livro.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
exec="$raiz/codigos-fontes/testes-de-livro"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

novo_livro() {
  rm -rf "$tmp/livro"
  mkdir -p "$tmp/livro/codigos-fontes/capitulos" "$tmp/livro/testes/unitarios" "$tmp/livro/testes/integracoes"
  : >"$tmp/livro/LICENSE"
  printf 'project:\n  type: book\nbook:\n  chapters:\n    - index.qmd\nbibliography: referencias.bib\n' >"$tmp/livro/codigos-fontes/_quarto.yml"
  printf '# Prefácio\n' >"$tmp/livro/codigos-fontes/index.qmd"
  printf '@book{a,\n  title={A}\n}\n' >"$tmp/livro/codigos-fontes/referencias.bib"
  printf 'Fato [@a].\n' >>"$tmp/livro/codigos-fontes/index.qmd"
  (cd "$tmp/livro" && git init -q && git add -A)
}
roda() { sh "$exec/$1" "$tmp/livro" >"$tmp/saida" 2>&1; echo $?; }
menciona() { grep -c -- "$1" "$tmp/saida" || true; }

novo_livro
confere "$(roda executar-todos.sh)" 0 "livro sem testes próprios: só a arquitetura roda e passa"
confere "$(menciona 'Sem testes unitários')" 1 "livro sem testes unitários avisa"
confere "$(menciona 'Sem testes de integração')" 1 "livro sem testes de integração avisa"

novo_livro
printf '#!/bin/sh\nexit 0\n' >"$tmp/livro/testes/unitarios/testar-um.sh"
printf '#!/bin/sh\nexit 0\n' >"$tmp/livro/testes/integracoes/testar-dois.sh"
confere "$(roda executar-todos.sh)" 0 "os três tipos passam juntos"
confere "$(menciona 'os três tipos passaram')" 1 "o resumo diz que os três tipos passaram"

novo_livro
printf '#!/bin/sh\nexit 1\n' >"$tmp/livro/testes/unitarios/testar-um.sh"
confere "$(roda executar-unitarios.sh)" 1 "teste unitário reprovado reprova os unitários"
confere "$(roda executar-todos.sh)" 1 "teste unitário reprovado reprova o todo"

novo_livro
printf '#!/bin/sh\nexit 1\n' >"$tmp/livro/testes/integracoes/testar-dois.sh"
confere "$(roda executar-integracoes.sh)" 1 "teste de integração reprovado reprova a integração"
confere "$(roda executar-todos.sh)" 1 "teste de integração reprovado reprova o todo"

novo_livro
printf '\nVeja [@inexistente].\n' >>"$tmp/livro/codigos-fontes/index.qmd"
(cd "$tmp/livro" && git add -A)
confere "$(roda executar-arquitetura.sh)" 1 "regra de arquitetura reprovada reprova a arquitetura"
confere "$(roda executar-todos.sh)" 1 "regra de arquitetura reprovada reprova o todo"

novo_livro
mkdir -p "$tmp/livro/testes/integracoes/Projeto"
printf '<Project Sdk="Microsoft.NET.Sdk"/>\n' >"$tmp/livro/testes/integracoes/Projeto/Projeto.csproj"
semdotnet=$(mktemp -d)
for cmd in sh find sort cd dirname basename; do
  caminho=$(command -v "$cmd" 2>/dev/null || true)
  case "$caminho" in /*) ln -sf "$caminho" "$semdotnet/$cmd" ;; esac
done
confere "$(PATH="$semdotnet" /bin/sh "$exec/executar-integracoes.sh" "$tmp/livro" >"$tmp/saida" 2>&1; echo $?)" 1 "projeto de teste sem dotnet instalado reprova"
confere "$(menciona 'dotnet não foi encontrado')" 1 "a mensagem diz que falta o dotnet"
rm -rf "$semdotnet"

exit "$falhas"
