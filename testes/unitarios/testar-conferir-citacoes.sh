#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-citacoes.sh com capítulos e bibliografia de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-citacoes.sh
# shellcheck disable=SC2015,SC2016 # "A && B || C" do fecho e crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-citacoes.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0

verificar() { # descrição, status esperado, status obtido
  if [ "$2" = "$3" ]; then printf 'ok: %s\n' "$1"; else printf 'FALHOU: %s (esperado %s, obtido %s)\n' "$1" "$2" "$3"; falhas=$((falhas + 1)); fi
}
contem() { # descrição, saída, trecho
  case "$2" in *"$3"*) printf 'ok: %s\n' "$1" ;; *) printf 'FALHOU: %s\n' "$1"; falhas=$((falhas + 1)) ;; esac
}

mkdir "$tmp/cap"
: >"$tmp/vazio.txt"
printf '%s\n' '@online{a,' '  title = {A},' '}' '@article{b,' '  title = {B},' '}' '@online {c,' '  title = {C},' '}' '@comment{d}' >"$tmp/ref.bib"

# Até três chaves por parágrafo passam; o parágrafo seguinte começa a contagem de novo.
printf '%s\n' '# Capítulo' '' \
  'Um [@a]. Dois [@b; @c].' '' \
  'Outro parágrafo [@a], com [@b] e [@c].' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "até três chaves por parágrafo passam" 0 "$status"

# Quatro chaves em um parágrafo de várias linhas, contando as de um mesmo colchete.
printf '%s\n' '# Capítulo' '' \
  'Um [@a]. Dois [@b].' \
  'Três [@c; @a].' '' 'Fim.' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib"); status=$?
verificar "quatro chaves em um parágrafo falham" 1 "$status"
contem "aponta o arquivo, a linha e a contagem" "$saida" "01.qmd:3: parágrafo com 4 chaves, máximo 3"

# Chave com texto antes dela no colchete.
printf '%s\n' '# Capítulo' '' 'Veja [ver @a, p. 3; @b].' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "colchete com texto antes da chave passa" 0 "$status"

# Chave com maiúscula, hífen, ponto e dois-pontos; ponto final e dois-pontos depois da chave não fazem parte dela.
printf '%s\n' '@online{Ab-1,' '}' '@online{x.y:z,' '}' >>"$tmp/ref.bib"
printf '%s\n' '# Capítulo' '' 'Texto [@Ab-1] e [@x.y:z].' '' 'Texto [@a.] e [@b:].' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "chave com maiúscula, hífen, ponto e dois-pontos existe" 0 "$status"

# Colchete que atravessa duas linhas, callout, bloco YAML, nota de rodapé, citação em bloco e e-mail.
printf '%s\n' '---' 'title: "T"' '---' '' '::: {.callout-note}' 'Texto [@a;' '@b] e [@c].' ':::' '' \
  '> Citação [@a] em bloco.' '' 'Escreva para fulano@exemplo.com [contato fulano@exemplo.com](x).' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib"); status=$?
verificar "colchete em duas linhas, callout, YAML, bloco e e-mail passam" 0 "$status"
printf '%s\n' 'Texto [@a;' '@b] e [@c] e [@a].' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib"); status=$?
verificar "colchete em duas linhas conta as quatro chaves" 1 "$status"

# Legenda de tabela e nota de rodapé entram na contagem como prosa.
printf '%s\n' ': Legenda [@a] [@b] [@c] [@a]' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "legenda de tabela entra na contagem" 1 "$status"

# Bibliografia sem entrada sai com 2, em vez de não conferir nada.
printf '%s\n' '@comment{x}' >"$tmp/sementrada.bib"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/sementrada.bib" >/dev/null 2>&1; status=$?
verificar "bibliografia sem entrada sai com 2" 2 "$status"

# Chave que não está no .bib, em prosa, tabela e exercício; uma vez só por parágrafo.
printf '%s\n' '# Capítulo' '' 'Texto [@sumiu] e [@sumiu].' '' '| x |' '| [@tabela] |' '' \
  '## Exercícios' '' '1. Item [@exercicio].' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib"); status=$?
verificar "chave fora do .bib falha" 1 "$status"
contem "acusa a chave da prosa" "$saida" "chave fora do referencias.bib: sumiu"
contem "acusa a chave da tabela" "$saida" "chave fora do referencias.bib: tabela"
contem "acusa a chave do exercício" "$saida" "chave fora do referencias.bib: exercicio"
quantas=$(printf '%s\n' "$saida" | grep -c "sumiu")
verificar "acusa a mesma chave uma vez por parágrafo" 1 "$quantas"

# Entrada do .bib com espaço antes da chave existe; @comment não conta como entrada.
printf '%s\n' '# Capítulo' '' 'Texto [@c].' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "entrada com espaço antes da chave existe" 0 "$status"
printf '%s\n' '# Capítulo' '' 'Texto [@d].' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "@comment não é entrada" 1 "$status"

# Tabela, lista, código e as seções de exemplos e exercícios não entram na contagem por parágrafo.
printf '%s\n' '# Capítulo' '' \
  '| [@a] [@b] [@c] [@a] |' '' \
  '- Item [@a] [@b] [@c] [@a]' '' \
  '```text' '[@a] [@b] [@c] [@a]' '```' '' \
  'Código em linha `[@x] [@x] [@x] [@x]` não conta.' '' \
  '## Exercícios' '' \
  'Texto [@a] [@b] [@c] [@a].' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "tabela, lista, código e exercícios ficam fora da contagem" 0 "$status"

# Legenda de figura lista as chaves de cada item e não entra na contagem; o parágrafo de prosa ao lado continua contando.
printf '%s\n' '# Capítulo' '' \
  '![Marcos. Fonte: [@a] (1), [@b] (2), [@c] (3) e [@a] (4).](figuras/x.png){#fig-x fig-alt="Texto."}' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "legenda de figura com mais de três chaves fica fora da contagem" 0 "$status"
printf '%s\n' '# Capítulo' '' 'Texto [@a] [@b] [@c] [@a].' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "o mesmo texto fora da legenda continua falhando" 1 "$status"

# Capítulo na lista de aviso só avisa.
printf '%s\n' '# Capítulo' '' 'Um [@a] [@b] [@c] [@a].' >"$tmp/cap/01.qmd"
printf '%s\n' '01.qmd' >"$tmp/aviso.txt"
saida=$(sh "$script" "$tmp/cap" "$tmp/aviso.txt" "$tmp/ref.bib"); status=$?
verificar "capítulo na lista de aviso sai com 0" 0 "$status"
contem "marca o achado como aviso" "$saida" "[aviso]"

# Nome que só está contido em outro da lista ("101.qmd" lista, "01.qmd" capítulo) não é capítulo com aviso.
mkdir "$tmp/capx"; cp "$tmp/cap/01.qmd" "$tmp/capx/01.qmd"; echo "101.qmd" >"$tmp/avisos-x.txt"
sh "$script" "$tmp/capx" "$tmp/avisos-x.txt" "$tmp/ref.bib" >/dev/null; status=$?
verificar "nome contido em outro da lista não é aviso" 1 "$status"

# Máximo dado como argumento.
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ref.bib" 5); status=$?
verificar "máximo maior passa" 0 "$status"

# Sem argumento, lê capítulos, apêndices e prefácio do repositório em que roda.
raiz="$tmp/raiz"; mkdir -p "$raiz/codigos-fontes/capitulos" "$raiz/codigos-fontes/apendices" "$raiz/codigos-fontes/scripts"
: >"$raiz/codigos-fontes/scripts/capitulos-com-aviso.txt"
cp "$tmp/ref.bib" "$raiz/codigos-fontes/referencias.bib"
printf '%s\n' '# Limpo' >"$raiz/codigos-fontes/capitulos/01.qmd"
printf '%s\n' '# Prefácio' >"$raiz/codigos-fontes/index.qmd"
(cd "$raiz" && sh "$script" >/dev/null 2>&1); status=$?
verificar "sem argumento, texto limpo passa" 0 "$status"
printf '%s\n' '# A' '' 'Texto [@sumiu].' >"$raiz/codigos-fontes/apendices/a.qmd"
saida=$(cd "$raiz" && sh "$script" 2>&1); status=$?
verificar "sem argumento, defeito no apêndice falha" 1 "$status"
contem "aponta o apêndice" "$saida" "a.qmd:3"
rm "$raiz/codigos-fontes/apendices/a.qmd"
printf '%s\n' '# Prefácio' '' 'Texto [@sumiu].' >"$raiz/codigos-fontes/index.qmd"
saida=$(cd "$raiz" && sh "$script" 2>&1); status=$?
verificar "sem argumento, defeito no prefácio falha" 1 "$status"
contem "aponta o prefácio" "$saida" "index.qmd:3"

# Pasta sem arquivo, apêndices ausentes e bibliografia ausente saem com 2.
mkdir "$tmp/vazia"
sh "$script" "$tmp/vazia" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null 2>&1; status=$?
verificar "pasta sem arquivo sai com 2" 2 "$status"
rm -r "$raiz/codigos-fontes/apendices"
(cd "$raiz" && sh "$script" >/dev/null 2>&1); status=$?
verificar "apêndices ausentes sem argumento saem com 2" 2 "$status"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/nao-existe.bib" >/dev/null 2>&1; status=$?
verificar "bibliografia ausente sai com 2" 2 "$status"

# Normalização do tipo: @Comment e @STRING em maiúsculas não são entradas, e a chave deles não vale como citação.
printf '%s\n' '@online{a,' '  title = {A},' '}' '@Comment{zz}' '@STRING{ss}' >"$tmp/ref-maiuscula.bib"
mkdir "$tmp/capm"
printf '%s\n' '# Capítulo' '' 'Cita [@zz] e [@ss].' >"$tmp/capm/01.qmd"
saida=$(sh "$script" "$tmp/capm" "$tmp/vazio.txt" "$tmp/ref-maiuscula.bib"); status=$?
verificar "chave de @Comment e @STRING em maiúscula falha" 1 "$status"
contem "acusa a chave do @Comment" "$saida" "chave fora do referencias.bib: zz"

# Chave com espaço depois da chave de abertura: "@online{ e," é a entrada e.
printf '%s\n' '@online{ e,' '  title = {E},' '}' >"$tmp/ref-espaco.bib"
printf '%s\n' '# Capítulo' '' 'Cita [@e].' >"$tmp/capm/01.qmd"
sh "$script" "$tmp/capm" "$tmp/vazio.txt" "$tmp/ref-espaco.bib" >/dev/null; status=$?
verificar "entrada com espaço depois da chave de abertura vale como entrada" 0 "$status"

# Entrada vazia: .bib sem entradas e pasta sem .qmd saem com 2; .qmd vazio com .bib de verdade passa.
mkdir "$tmp/sem-qmd" "$tmp/qmd-vazio"
: >"$tmp/qmd-vazio/a.qmd"
: >"$tmp/bib-vazio.bib"
saida=$(sh "$script" "$tmp/qmd-vazio" "$tmp/vazio.txt" "$tmp/bib-vazio.bib" 2>&1); status=$?
verificar ".bib sem entradas sai com 2" 2 "$status"
contem "diz que o .bib não tem entrada" "$saida" "nenhuma entrada em"
saida=$(sh "$script" "$tmp/sem-qmd" "$tmp/vazio.txt" "$tmp/ref.bib" 2>&1); status=$?
verificar "pasta sem .qmd sai com 2" 2 "$status"
contem "diz que não achou arquivo" "$saida" "nenhum arquivo .qmd encontrado"
sh "$script" "$tmp/qmd-vazio" "$tmp/vazio.txt" "$tmp/ref.bib" >/dev/null 2>&1; status=$?
verificar ".qmd vazio com .bib de verdade passa" 0 "$status"

[ "$falhas" -eq 0 ] && echo "todos os testes passaram" || { echo "$falhas falha(s)"; exit 1; }
