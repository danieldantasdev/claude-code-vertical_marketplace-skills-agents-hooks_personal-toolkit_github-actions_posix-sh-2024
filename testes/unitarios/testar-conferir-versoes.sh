#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-versoes.sh com capítulos de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-versoes.sh
# shellcheck disable=SC2015,SC2016 # "A && B || C" do fecho e crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-versoes.sh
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

# Usos permitidos: tempo relativo com ano, "atual" de código, chave com ano, código, "agora" em exercício e
# LangVersion que o exercício manda mudar.
printf '%s\n' '# Capítulo' \
  'Em dezembro de 2026, a página ainda é a versão mais recente.' \
  'O escopo é a compilação atual, em geral o projeto.' \
  'O acordo de 2001 [@ms-2001-acordo] não afeta os produtos então existentes.' \
  'O exemplo compila no modo de linguagem do C# 8.' \
  '```csharp' 'var hoje = DateTime.Today; // atual' '```' \
  'A propriedade `Atual` e o `LangVersion` aparecem em código.' \
  '## Exercícios' \
  '1. Agora mude o exemplo e rode de novo.' \
  '2. Acrescente `<LangVersion>11.0</LangVersion>` ao projeto e rode `dotnet build`. Qual recurso foi rejeitado?' \
  '## Gabarito dos exercícios' \
  '1. O resultado muda.' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt"); status=$?
verificar "os usos permitidos passam" 0 "$status"

# Tempo relativo sem data é achado, em prosa e em título.
printf '%s\n' '# Capítulo' 'Hoje o C# é usado em muitos projetos.' \
  '## O estado atual' 'Até pouco tempo o recurso era prévia, e atualmente é estável.' >"$tmp/cap/02.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt"); status=$?
verificar "tempo relativo sem data falha" 1 "$status"
contem "aponta a palavra em prosa" "$saida" '02.qmd:2: tempo relativo sem data'
contem "aponta a palavra em título" "$saida" '02.qmd:3: tempo relativo sem data'
contem "aponta a frase com duas palavras" "$saida" '02.qmd:4: tempo relativo sem data'
case "$saida" in *01.qmd*) echo "FALHOU: não acusa o capítulo permitido"; falhas=$((falhas + 1)) ;; *) echo "ok: não acusa o capítulo permitido" ;; esac

# "Só usa recursos" e variantes são achado.
printf '%s\n' '# Capítulo' 'O exemplo só usa recursos do C# 2.' 'Ele foi escrito só com a sintaxe do C# 1.' \
  'O programa usa só recursos antigos e só a sintaxe básica.' >"$tmp/cap/03.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt"); status=$?
verificar "só usa recursos falha" 1 "$status"
contem "aponta a primeira variante" "$saida" '03.qmd:2: "só usa recursos"'
contem "aponta a segunda variante" "$saida" '03.qmd:3: "só usa recursos"'
contem "aponta a terceira variante" "$saida" '03.qmd:4: "só usa recursos"'

# Código de erro, "teste automatizado" e LangVersion em exercício e gabarito são achado.
printf '%s\n' '# Capítulo' '## Exercícios' \
  '1. Que erro `CS9058` o compilador dá?' \
  '2. Qual `LangVersion` o livro usa nos testes?' \
  '3. O resultado foi um teste automatizado?' \
  '## Gabarito dos exercícios' \
  '2. O `LangVersion` 11.0, por exemplo, acrescente-o ao projeto.' >"$tmp/cap/04.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt"); status=$?
verificar "código de erro, LangVersion e teste em exercício falham" 1 "$status"
contem "aponta o código de erro" "$saida" '04.qmd:3: código de erro do compilador em exercicios'
contem "aponta o LangVersion sem instrução" "$saida" '04.qmd:4: LangVersion em exercicios sem instrução'
contem "aponta o teste automatizado" "$saida" '04.qmd:5: "teste automatizado" em exercicios'
contem "aponta o LangVersion no gabarito" "$saida" '04.qmd:7: LangVersion em gabarito'

# Tempo relativo em tabela, "testes automatizados" no plural e "usa apenas recursos" também são achado.
rm "$tmp/cap/04.qmd"
printf '%s\n' '# Capítulo' '| Hoje | o recurso |' 'O programa usa apenas recursos antigos.' \
  '## Gabarito dos exercícios' '1. Os testes automatizados mostram o resultado.' >"$tmp/cap/05.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt"); status=$?
verificar "tabela, plural e variante falham" 1 "$status"
contem "aponta o tempo relativo em tabela" "$saida" '05.qmd:2: tempo relativo sem data'
contem "aponta usa apenas recursos" "$saida" '05.qmd:3: "só usa recursos"'
contem "aponta testes automatizados no plural" "$saida" '05.qmd:5: "teste automatizado" em gabarito'
rm "$tmp/cap/05.qmd"
printf '%s\n' '# Capítulo' '## Exercícios' '1. Que erro `CS9058` aparece?' >"$tmp/cap/04.qmd"

# Capítulo da lista com aviso só avisa.
echo "04.qmd" >"$tmp/avisos.txt"
rm "$tmp/cap/02.qmd" "$tmp/cap/03.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/avisos.txt"); status=$?
verificar "capítulo da lista com aviso não falha" 0 "$status"
contem "marca o achado como aviso" "$saida" "[aviso]"

# Nome que só está contido em outro da lista ("104.qmd" lista, "04.qmd" capítulo) não é capítulo com aviso.
mkdir "$tmp/capx"; cp "$tmp/cap/04.qmd" "$tmp/capx/04.qmd"; echo "104.qmd" >"$tmp/avisos-x.txt"
sh "$script" "$tmp/capx" "$tmp/avisos-x.txt" >/dev/null; status=$?
verificar "nome contido em outro da lista não é aviso" 1 "$status"

# Sem argumento, o script lê os capítulos, os apêndices e o prefácio do repositório em que roda.
raiz="$tmp/raiz"; mkdir -p "$raiz/codigos-fontes/capitulos" "$raiz/codigos-fontes/apendices" "$raiz/codigos-fontes/scripts"
: >"$raiz/codigos-fontes/scripts/capitulos-com-aviso.txt"
printf '%s\n' '# Limpo' >"$raiz/codigos-fontes/capitulos/01.qmd"
printf '%s\n' '# Prefácio' >"$raiz/codigos-fontes/index.qmd"
raizscript=$script
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "sem argumento, capítulos e apêndices limpos passam" 0 "$status"
printf '%s\n' '# Capítulo' 'Hoje o C# é usado.' >"$raiz/codigos-fontes/apendices/a.qmd"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "sem argumento, defeito no apêndice falha" 1 "$status"
contem "aponta o apêndice" "$saida" 'a.qmd:2'
rm "$raiz/codigos-fontes/apendices/a.qmd"
printf '%s\n' '# Capítulo' 'Hoje o C# é usado.' >"$raiz/codigos-fontes/index.qmd"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "sem argumento, defeito no prefácio falha" 1 "$status"
contem "aponta o prefácio" "$saida" 'index.qmd:2'

# Sem argumento, também lê os diagramas: "ainda não" sem ano é achado, o bloco Mermaid fica de fora e "ainda não"
# fora de diagrama (num capítulo) não é achado.
mkdir -p "$raiz/documentacoes/diagramas/contexto"
printf '%s\n' '# Capítulo' 'Texto sem problema.' >"$raiz/codigos-fontes/index.qmd"
printf '%s\n' '# Contexto' 'Em dezembro de 2026, o livro ainda não foi enviado.' '```mermaid' 'flowchart TD' '  a["ainda não, hoje"] --> b' '```' >"$raiz/documentacoes/diagramas/contexto/a.md"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "diagrama com ano na frase e Mermaid com a palavra passa" 0 "$status"
printf '%s\n' '# Contexto' 'O livro ainda não foi enviado.' 'A legenda diz hoje o contrário.' >"$raiz/documentacoes/diagramas/contexto/a.md"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "diagrama com ainda não e hoje sem ano falha" 1 "$status"
contem "aponta o ainda não no diagrama" "$saida" 'a.md:2: tempo relativo sem data'
contem "aponta o hoje no diagrama" "$saida" 'a.md:3: tempo relativo sem data'
printf '%s\n' '# Diagramas' 'O índice diz hoje o que vale.' >"$raiz/documentacoes/diagramas/README.md"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "README do índice sem ano falha" 1 "$status"
contem "aponta o README pelo caminho" "$saida" 'README.md:2: tempo relativo sem data'
contem "aponta o diagrama pelo caminho dentro da pasta" "$saida" 'contexto/a.md:2: tempo relativo sem data'
rm "$raiz/documentacoes/diagramas/README.md"
echo "a.md" >"$raiz/codigos-fontes/scripts/capitulos-com-aviso.txt"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "diagrama com o nome na lista com aviso continua erro" 1 "$status"
: >"$raiz/codigos-fontes/scripts/capitulos-com-aviso.txt"
printf '%s\n' '# Contexto' '- **Última conferência:** 2026-12-18' >"$raiz/documentacoes/diagramas/contexto/a.md"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "a linha da última conferência não é achado" 0 "$status"
rm "$raiz/documentacoes/diagramas/contexto/a.md"
printf '%s\n' '# Capítulo' 'O capítulo ainda não leu a fonte.' >"$raiz/codigos-fontes/capitulos/01.qmd"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "ainda não em capítulo não é achado" 0 "$status"
rm -r "$raiz/documentacoes"

# Pasta sem arquivo .qmd e apêndices ausentes sem argumento saem com 2, e não passam em silêncio.
mkdir "$tmp/vazia"
sh "$script" "$tmp/vazia" >/dev/null 2>&1; status=$?
verificar "pasta sem arquivo sai com 2" 2 "$status"
rm -r "$raiz/codigos-fontes/apendices"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "apêndices ausentes sem argumento saem com 2" 2 "$status"

# Normalização da chave de citação: o ano dentro de [@chave-2001-x] não vale como data da frase.
mkdir "$tmp/capv"
printf '%s\n' '# Capítulo' 'Hoje o recurso é comum [@msl-2001-acordo].' >"$tmp/capv/01.qmd"
saida=$(sh "$script" "$tmp/capv" "$tmp/vazio.txt"); status=$?
verificar "ano dentro da chave de citação não salva o tempo relativo" 1 "$status"
contem "aponta a palavra de tempo relativo" "$saida" "01.qmd:2"

# Normalização da caixa e do fim de frase.
printf '%s\n' '# Capítulo' 'O exemplo Só usa recursos do C# 8.' '## Exercícios' '1. Rode o Teste Automatizado do exemplo.' >"$tmp/capv/01.qmd"
saida=$(sh "$script" "$tmp/capv" "$tmp/vazio.txt"); status=$?
verificar "maiúscula em \"Só usa recursos\" e em \"Teste Automatizado\" falha" 1 "$status"
contem "acusa o só usa recursos com maiúscula" "$saida" '01.qmd:2: "só usa recursos"'
contem "acusa o teste automatizado com maiúscula" "$saida" '01.qmd:4: "teste automatizado"'
printf '%s\n' '# Capítulo' 'Hoje isso muda? Em 2026 sim.' >"$tmp/capv/01.qmd"
saida=$(sh "$script" "$tmp/capv" "$tmp/vazio.txt"); status=$?
verificar "a data de outra frase (depois de ?) não vale para a palavra" 1 "$status"
contem "aponta a frase do hoje" "$saida" "01.qmd:2: tempo relativo sem data"

# Entrada vazia: pasta sem nenhum .qmd sai com 2 e um .qmd vazio passa.
mkdir "$tmp/sem-qmd" "$tmp/qmd-vazio"
: >"$tmp/qmd-vazio/a.qmd"
saida=$(sh "$script" "$tmp/sem-qmd" "$tmp/vazio.txt" 2>&1); status=$?
verificar "pasta sem .qmd sai com 2" 2 "$status"
contem "diz que não achou arquivo" "$saida" "nenhum arquivo .qmd encontrado"
sh "$script" "$tmp/qmd-vazio" "$tmp/vazio.txt" >/dev/null 2>&1; status=$?
verificar ".qmd vazio passa" 0 "$status"

[ "$falhas" -eq 0 ] && echo "todos os testes passaram" || { echo "$falhas falha(s)"; exit 1; }
