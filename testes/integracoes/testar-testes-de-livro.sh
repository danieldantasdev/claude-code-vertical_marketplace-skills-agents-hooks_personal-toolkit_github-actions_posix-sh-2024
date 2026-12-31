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

# executar-conferencias.sh: roda todos os conferir-*.sh na raiz do livro, sem argumento, e uma que falha reprova o todo
novo_livro
mkdir -p "$tmp/livro/documentacoes" "$tmp/livro/codigos-fontes/scripts"
printf '| Termo | O que é | Evitar |\n| --- | --- | --- |\n| C# | A linguagem | C Sharp |\n' >"$tmp/livro/documentacoes/glossario.md"
: >"$tmp/livro/codigos-fontes/scripts/capitulos-com-aviso.txt"; : >"$tmp/livro/codigos-fontes/scripts/termos-ignorados.txt"
confere "$(roda executar-conferencias.sh)" 1 "livro sem README, CHANGELOG e apêndices: as conferências que dependem deles reprovam"
confere "$(menciona '^== conferir-termos.sh$')" 1 "mostra cada conferência pelo nome"
confere "$(menciona '^== conferir-versoes.sh$')" 1 "roda as conferências depois de uma que falhou"
confere "$(menciona 'Conferências: [0-9]* reprovada')" 1 "diz quantas reprovaram"
confere "$(sh "$exec/executar-conferencias.sh" "$tmp/nao-existe" >"$tmp/saida" 2>&1; echo $?)" 2 "raiz do livro que não existe: erro 2"
copia="$tmp/central-vazio"; mkdir -p "$copia/codigos-fontes/testes-de-livro/conferir"; cp "$exec/executar-conferencias.sh" "$copia/codigos-fontes/testes-de-livro/"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" >"$tmp/saida" 2>&1; echo $?)" 2 "central sem nenhum conferir-*.sh: erro 2 e não passa em silêncio"
# conferências simuladas: uma que passa, uma que falha e outra que passa depois dela (a última roda mesmo assim)
printf 'echo a\n' >"$copia/codigos-fontes/testes-de-livro/conferir/conferir-a.sh"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" >"$tmp/saida" 2>&1; echo $?)" 0 "todas as conferências passam: status 0"
confere "$(menciona 'todas passaram')" 1 "diz que todas passaram"
printf 'echo b; exit 1\n' >"$copia/codigos-fontes/testes-de-livro/conferir/conferir-b.sh"
printf 'echo c\n' >"$copia/codigos-fontes/testes-de-livro/conferir/conferir-c.sh"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" >"$tmp/saida" 2>&1; echo $?)" 1 "uma conferência que falha reprova o todo"
confere "$(menciona '^c$')" 1 "a conferência depois da que falhou ainda roda"
printf 'pwd\n' >"$copia/codigos-fontes/testes-de-livro/conferir/conferir-d.sh"
sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" >"$tmp/saida" 2>&1 || true
confere "$(menciona '/livro$')" 1 "cada conferência roda na raiz do livro, sem argumento"
confere "$(menciona 'Conferências: 1 reprovada')" 1 "conta uma reprovada"
# só as conferências nomeadas rodam; "todas" roda todas; nome que não existe é erro 2
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" a c >"$tmp/saida" 2>&1; echo $?)" 0 "conferências nomeadas: só a e c, as duas passam"
confere "$(menciona '^== conferir-b.sh$')" 0 "conferência que não foi nomeada não roda"
confere "$(menciona '^== conferir-c.sh$')" 1 "conferência nomeada roda"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" b >"$tmp/saida" 2>&1; echo $?)" 1 "conferência nomeada que falha reprova"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" todas >"$tmp/saida" 2>&1; echo $?)" 1 "todas: roda todas e a b reprova"
confere "$(menciona '^== conferir-a.sh$')" 1 "todas inclui a primeira"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" a nao-existe >"$tmp/saida" 2>&1; echo $?)" 2 "nome que não existe: erro 2, antes de rodar qualquer uma"
confere "$(menciona '^== conferir-a.sh$')" 0 "o erro de nome vem antes de rodar qualquer conferência"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" a a >"$tmp/saida" 2>&1; echo $?)" 0 "nome repetido: roda uma vez só"
confere "$(menciona '^== conferir-a.sh$')" 1 "nome repetido roda a conferência uma vez"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" a todas >"$tmp/saida" 2>&1; echo $?)" 1 "todas depois de um nome: roda todas"
confere "$(menciona '^== conferir-b.sh$')" 1 "todas depois de um nome inclui as outras"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" "" >"$tmp/saida" 2>&1; echo $?)" 2 "nome vazio: erro 2"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" '../x' >"$tmp/saida" 2>&1; echo $?)" 2 "nome com barra: erro 2"
confere "$(menciona 'Nome de conferência inválido')" 1 "o erro do nome diz que o nome é inválido"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" '*' >"$tmp/saida" 2>&1; echo $?)" 2 "asterisco: erro 2, sem expandir"
# No sh do macOS, a faixa a-z de um case aceita maiúscula e letra com acento quando o terminal não está em C
# shellcheck disable=SC2016 # quem expande é a conferência de mentira
printf 'echo "idioma $LC_ALL"\n' >"$copia/codigos-fontes/testes-de-livro/conferir/conferir-e.sh"
for idioma in C pt_BR.UTF-8; do
  for nome in B aB é ""; do
    confere "$(LC_ALL=$idioma sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" "$nome" >"$tmp/saida" 2>&1; echo $?):$(menciona 'Nome de conferência inválido'):$(menciona '')" "2:1:1" "$idioma: \"$nome\" é nome inválido, e só isso sai"
  done
  confere "$(LC_ALL=$idioma sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" e >"$tmp/saida" 2>&1; echo $?):$(menciona "^idioma $idioma\$")" "0:1" "$idioma: a conferência roda no idioma de quem chamou"
done
rm -rf "$copia"
# central num caminho com espaço: o laço não divide o nome (a conferência real, aspas, roda e passa num livro limpo)
copia="$tmp/central com espaço"; mkdir -p "$copia/codigos-fontes/testes-de-livro/conferir"
cp "$exec/executar-conferencias.sh" "$copia/codigos-fontes/testes-de-livro/"; cp "$exec/conferir/conferir-aspas.sh" "$copia/codigos-fontes/testes-de-livro/conferir/"
novo_livro
mkdir -p "$tmp/livro/codigos-fontes/scripts" "$tmp/livro/codigos-fontes/capitulos" "$tmp/livro/codigos-fontes/apendices"; : >"$tmp/livro/codigos-fontes/scripts/capitulos-com-aviso.txt"
printf '# Capítulo\n\nTexto limpo, sem citação literal.\n' >"$tmp/livro/codigos-fontes/capitulos/01-a.qmd"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" >"$tmp/saida" 2>&1; echo $?)" 0 "central em caminho com espaço e livro limpo: a conferência real passa"
confere "$(menciona '^== conferir-aspas.sh$')" 1 "a conferência real rodou pelo nome"
printf '# Capítulo\n\nO autor diz "uma citação literal com muitas palavras" [@a].\nE depois diz "outra citação literal com muitas palavras" [@a].\n' >"$tmp/livro/codigos-fontes/capitulos/01-a.qmd"
confere "$(sh "$copia/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$tmp/livro" >"$tmp/saida" 2>&1; echo $?)" 1 "a conferência real acha o defeito do livro: duas citações literais no capítulo"
confere "$(menciona 'Conferências: 1 reprovada')" 1 "o executor conta a reprovação da conferência real"
rm -rf "$copia"

exit "$falhas"
