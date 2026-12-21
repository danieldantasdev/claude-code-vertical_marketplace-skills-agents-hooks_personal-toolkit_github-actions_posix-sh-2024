#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-status.sh com README, CHANGELOG e ROADMAP de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-status.sh
# shellcheck disable=SC2015,SC2016 # "A && B || C" do fecho e crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-status.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0

verificar() { # descrição, status esperado, status obtido
  if [ "$2" = "$3" ]; then printf 'ok: %s\n' "$1"; else printf 'FALHOU: %s (esperado %s, obtido %s)\n' "$1" "$2" "$3"; falhas=$((falhas + 1)); fi
}
contem() { # descrição, saída, trecho
  case "$2" in *"$3"*) printf 'ok: %s\n' "$1" ;; *) printf 'FALHOU: %s\n' "$1"; falhas=$((falhas + 1)) ;; esac
}

cria() { # situação da v1.0.0, situação da v1.1.0, situação da v1.2.0
  printf '%s\n' '# Livro' '' '| Parte | Capítulos | Versão | Situação |' '| --- | --- | --- | --- |' '| I. Início | 1 e 2 | v0.2.0 | escrita |' '' \
    '| Versão | Tema | Situação |' '| --- | --- | --- |' "| v1.0.0 | Testes | $1 |" "| v1.1.0 | Diagramas | $2 |" "| v1.2.0 | Links | $3 |" >"$tmp/README.md"
}
printf '%s\n' '# Changelog' '## [Não lançado]' '## [1.0.0] · Testes - 2026-01-01' '## [0.2.0] · Parte I - 2025-12-01' '## [0.1.0] · Estrutura - 2025-11-01' >"$tmp/CHANGELOG.md"
printf '%s\n' '# Roadmap' '## Agora' '' '- v1.1.0 · Diagramas (mar/2027): o plano.' '' '## Próximo' '' '- v1.2.0 · Links.' >"$tmp/ROADMAP.md"
conferir() { sh "$script" "$tmp/README.md" "$tmp/CHANGELOG.md" "$tmp/ROADMAP.md"; }

# Estado coerente passa: lançada com seção, em andamento em Agora, a fazer sem seção, parte escrita e 0.1.0 fora do README.
cria lançada "em andamento" "a fazer"
conferir >/dev/null; verificar "estado coerente passa" 0 $?

# Lançada sem seção no CHANGELOG.
cria lançada lançada "a fazer"
saida=$(conferir); verificar "lançada sem seção falha" 1 $?
contem "aponta a lançada sem seção" "$saida" 'v1.1.0 está lançada, mas o CHANGELOG não tem a seção [1.1.0]'

# Seção no CHANGELOG com a versão ainda em andamento (a versão foi fechada e o README ficou para trás).
cria "em andamento" "em andamento" "a fazer"
saida=$(conferir); verificar "versão fechada ainda em andamento falha" 1 $?
contem "aponta a seção de versão em andamento" "$saida" 'v1.0.0 está em andamento, mas o CHANGELOG já tem a seção [1.0.0]'

# Versão a fazer com seção no CHANGELOG.
cria "a fazer" "em andamento" "a fazer"
saida=$(conferir); verificar "versão a fazer com seção falha" 1 $?
contem "aponta a versão a fazer com seção" "$saida" 'v1.0.0 está a fazer, mas o CHANGELOG já tem a seção [1.0.0]'

# Situação desconhecida.
cria lançada "em andamento" pronta
saida=$(conferir); verificar "situação desconhecida falha" 1 $?
contem "aponta a situação desconhecida" "$saida" 'v1.2.0 tem a situação "pronta"'

# Duas versões em andamento.
cria lançada "em andamento" "em andamento"
saida=$(conferir); verificar "duas em andamento falha" 1 $?
contem "aponta as duas em andamento" "$saida" '2 versões em andamento'

# Em andamento que o ROADMAP não lista em Agora.
cria lançada "a fazer" "em andamento"
saida=$(conferir); verificar "em andamento fora de Agora falha" 1 $?
contem "aponta o em andamento fora de Agora" "$saida" 'v1.2.0 está em andamento, mas o ROADMAP não a lista em Agora'
contem "aponta o Agora sem em andamento" "$saida" 'v1.1.0 está em Agora, mas o README não a dá como em andamento'

# Seção do CHANGELOG sem linha no README (menos a 0.1.0).
cria lançada "em andamento" "a fazer"
printf '%s\n' '## [2.0.0] · Nova - 2027-01-01' >>"$tmp/CHANGELOG.md"
saida=$(conferir); verificar "seção sem linha no README falha" 1 $?
contem "aponta a seção sem linha" "$saida" 'a seção [2.0.0] não tem linha no README'
case "$saida" in *'[0.1.0]'*) echo "FALHOU: a 0.1.0 não devia ser achado"; falhas=$((falhas + 1)) ;; *) echo "ok: a 0.1.0 fica fora" ;; esac
printf '%s\n' '# Changelog' '## [Não lançado]' '## [1.0.0] · Testes - 2026-01-01' '## [0.2.0] · Parte I - 2025-12-01' '## [0.1.0] · Estrutura - 2025-11-01' >"$tmp/CHANGELOG.md"

# README sem nenhuma linha de versão.
printf '%s\n' '# Livro' >"$tmp/README.md"
saida=$(conferir); verificar "README sem versão falha" 1 $?
contem "aponta o README sem versão" "$saida" 'nenhuma linha de tabela com versão'
cria lançada "em andamento" "a fazer"

# Arquivo ausente sai com 2.
sh "$script" "$tmp/README.md" "$tmp/nao-existe.md" "$tmp/ROADMAP.md" >/dev/null 2>&1; verificar "arquivo ausente sai com 2" 2 $?

# Sumário: a tabela da seção Milestones confere com a do README em presença, tema e ordem.
cria lançada "em andamento" "a fazer"
sumario() { # linhas da seção Milestones
  { printf '%s\n' '# Sumário' '' '## Visão geral' '' '| Cap. | Milestone |' '| --- | --- |' '| 1 | v9.9.9 · Fora da seção |' '' '## Milestones' '' '| Milestone | Descrição | Entrega |' '| --- | --- | --- |'
    printf '%s\n' "$@"; printf '%s\n' '' '## Parte I' '' '| v9.9.9 · Fora da seção | Texto. | 01/01/2027 |'; } >"$tmp/sumario.md"
}
conferir_com() { sh "$script" "$tmp/README.md" "$tmp/CHANGELOG.md" "$tmp/ROADMAP.md" "$tmp/sumario.md"; }
sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |'
conferir_com >/dev/null; verificar "sumário coerente passa, e a milestone da Visão geral não conta" 0 $?
conferir >/dev/null; verificar "sem o quarto argumento, o sumário não é lido" 0 $?

sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |' '| v1.3.0 · Outra | Texto. | 30/10/2027 |'
saida=$(conferir_com); verificar "versão do sumário que o README não lista falha" 1 $?
contem "aponta a versão sem linha no README" "$saida" 'SUMÁRIO: v1.3.0 não tem linha no README'

sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |'
saida=$(conferir_com); verificar "versão do README que o sumário não lista falha" 1 $?
contem "aponta a versão fora do sumário" "$saida" 'README: v1.2.0 não está nas milestones do sumário'

sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Gráficos | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |'
saida=$(conferir_com); verificar "tema diferente falha" 1 $?
contem "mostra os dois temas" "$saida" 'v1.1.0 tem o tema "Gráficos", e o README tem "Diagramas"'

sumario '| v0.2.0 · Outro nome | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |'
conferir_com >/dev/null; verificar "a linha da parte, sem tema no README, não confere o tema" 0 $?

sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |'
saida=$(conferir_com); verificar "ordem diferente falha" 1 $?
contem "aponta a ordem" "$saida" 'a ordem ou a repetição das versões difere da ordem do README'

sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |'
saida=$(conferir_com); verificar "versão repetida no sumário falha" 1 $?

sumario '|  v0.2.0 · Parte I  | Texto. | 31/01/2027 |' '|   v1.0.0 · Testes   | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas  | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |'
conferir_com >/dev/null; verificar "espaços em volta da célula do sumário não atrapalham" 0 $?

# Versão sem o separador " · " não é linha de milestone.
sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |' '| v1.5.0 Sem separador | Texto. | 30/11/2027 |'
conferir_com >/dev/null; verificar "linha sem o separador depois da versão é ignorada" 0 $?

# Mesma versão em duas linhas do README, com temas diferentes: vale o tema da primeira; e a repetição no README sem a do sumário falha.
cria lançada "em andamento" "a fazer"
printf '%s\n' '| v1.2.0 | Outro tema | a fazer |' >>"$tmp/README.md"
sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |'
conferir_com >/dev/null; verificar "repetição igual nos dois e tema da primeira ocorrência passam" 0 $?
sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |'
saida=$(conferir_com); verificar "versão repetida só no README falha" 1 $?
contem "aponta a repetição" "$saida" 'a ordem ou a repetição das versões difere da ordem do README'

cria lançada "em andamento" "a fazer"
sed 's/| v1.1.0 | Diagramas |/| v1.1.0 |   Diagramas   |/' "$tmp/README.md" >"$tmp/R2" && mv "$tmp/R2" "$tmp/README.md"
sumario '| v0.2.0 · Parte I | Texto. | 31/01/2027 |' '| v1.0.0 · Testes | Texto. | 15/09/2027 |' '| v1.1.0 · Diagramas | Texto. | 20/09/2027 |' '| v1.2.0 · Links | Texto. | 30/09/2027 |'
conferir_com >/dev/null; verificar "espaços em volta do tema do README não atrapalham" 0 $?
cria lançada "em andamento" "a fazer"

printf '%s\n' '# Sumário' '' '## Milestones' '' '| Milestone | Descrição | Entrega |' '| --- | --- | --- |' >"$tmp/sumario.md"
saida=$(conferir_com); verificar "sumário sem nenhuma linha de versão falha" 1 $?
contem "aponta o sumário vazio" "$saida" 'SUMÁRIO: nenhuma linha'

sh "$script" "$tmp/README.md" "$tmp/CHANGELOG.md" "$tmp/ROADMAP.md" "$tmp/nao-existe.md" >/dev/null 2>&1; verificar "sumário informado e ausente sai com 2" 2 $?
mkdir "$tmp/com espaço"; cp "$tmp/sumario.md" "$tmp/com espaço/sumario.md"
sh "$script" "$tmp/README.md" "$tmp/CHANGELOG.md" "$tmp/ROADMAP.md" "$tmp/com espaço/sumario.md" >/dev/null 2>&1; status=$?
[ "$status" != 2 ] && echo "ok: caminho do sumário com espaço é lido" || { echo "FALHOU: caminho do sumário com espaço não foi lido"; falhas=$((falhas + 1)); }

[ "$falhas" -eq 0 ] && echo "todos os testes passaram" || { echo "$falhas teste(s) falharam"; exit 1; }
