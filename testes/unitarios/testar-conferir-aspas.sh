#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-aspas.sh com capítulos de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-aspas.sh
# shellcheck disable=SC2015,SC2016 # "A && B || C" do fecho e crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-aspas.sh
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

# Uma citação literal com chave é permitida; título, termo mencionado, tabela, código e exercício também.
printf '%s\n' '# Capítulo' \
  'O autor diz "the notes are not minutes at all" [@chave].' \
  'A página "What is new in C#" [@outra] descreve o recurso.' \
  'O menu "ir para a definição" aparece.' \
  '| coluna |' '| "uma frase com muitas palavras" [@x] |' \
  '`"código com muitas palavras" [@x]`' \
  '## Exercícios' \
  '1. Explique "uma frase discutida com muitas palavras" [@y].' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" >/dev/null; status=$?
verificar "uma citação literal e os usos permitidos passam" 0 "$status"

# Aspas curvas, título longo e trecho curto.
printf '%s\n' '# Capítulo' \
  'Dizem “the notes are not minutes at all” [@chave].' \
  'A série "The Design and Evolution of the C# Language Today" [@outra] existe.' \
  'A frase "muito curta aqui" [@x] não conta.' >"$tmp/cap/04.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt"); status=$?
verificar "uma citação curva, um título longo e um trecho curto passam" 0 "$status"
printf '%s\n' '# Capítulo' \
  'Dizem “the notes are not minutes at all” [@chave].' \
  'E também “another quote with enough words” [@chave2].' >"$tmp/cap/04.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt"); status=$?
verificar "segunda citação com aspas curvas falha" 1 "$status"
contem "aponta a citação curva" "$saida" '04.qmd:3: segunda citação literal'
rm "$tmp/cap/04.qmd"

# A segunda citação literal é achado.
printf '%s\n' '# Capítulo' \
  'O autor diz "the notes are not minutes at all" [@chave].' \
  'E também "another quote with enough words" [@chave2].' >"$tmp/cap/02.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt"); status=$?
verificar "segunda citação literal falha" 1 "$status"
contem "aponta o arquivo e a linha da segunda citação" "$saida" '02.qmd:3: segunda citação literal'
case "$saida" in *01.qmd*) echo "FALHOU: não acusa o capítulo com uma citação"; falhas=$((falhas + 1)) ;; *) echo "ok: não acusa o capítulo com uma citação" ;; esac

# Tradução entre aspas, logo depois do termo em itálico, é achado.
rm "$tmp/cap/02.qmd"
printf '%s\n' '# Capítulo' 'O termo *collection expression* ("expressão de coleção") fica errado.' >"$tmp/cap/03.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt"); status=$?
verificar "tradução entre aspas falha" 1 "$status"
contem "aponta a tradução entre aspas" "$saida" '03.qmd:2: tradução entre aspas'

# Capítulo da lista com aviso só avisa.
echo "03.qmd" >"$tmp/avisos.txt"
saida=$(sh "$script" "$tmp/cap" "$tmp/avisos.txt"); status=$?
verificar "capítulo da lista com aviso não falha" 0 "$status"
contem "marca o achado como aviso" "$saida" "[aviso]"

# Nome que só está contido em outro da lista ("103.qmd" lista, "03.qmd" capítulo) não é capítulo com aviso.
mkdir "$tmp/capx"; cp "$tmp/cap/03.qmd" "$tmp/capx/03.qmd"; echo "103.qmd" >"$tmp/avisos-x.txt"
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
printf '%s\n' '# Capítulo' 'Dizem "the notes are not minutes at all" [@a] e "another quote with enough words" [@b].' >"$raiz/codigos-fontes/apendices/a.qmd"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "sem argumento, defeito no apêndice falha" 1 "$status"
contem "aponta o apêndice" "$saida" 'a.qmd:2'
rm "$raiz/codigos-fontes/apendices/a.qmd"
printf '%s\n' '# Capítulo' 'Dizem "the notes are not minutes at all" [@a] e "another quote with enough words" [@b].' >"$raiz/codigos-fontes/index.qmd"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "sem argumento, defeito no prefácio falha" 1 "$status"
contem "aponta o prefácio" "$saida" 'index.qmd:2'

# Pasta sem arquivo .qmd e apêndices ausentes sem argumento saem com 2, e não passam em silêncio.
mkdir "$tmp/vazia"
sh "$script" "$tmp/vazia" >/dev/null 2>&1; status=$?
verificar "pasta sem arquivo sai com 2" 2 "$status"
rm -r "$raiz/codigos-fontes/apendices"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "apêndices ausentes sem argumento saem com 2" 2 "$status"

# Contagem de palavras com espaço duplo: três palavras separadas por dois espaços continuam sendo três.
mkdir "$tmp/capw"
printf '%s\n' '# Capítulo' 'Disse “um  dois  tres” [@a] e depois “um  dois  tres” [@b].' >"$tmp/capw/01.qmd"
sh "$script" "$tmp/capw" "$tmp/vazio.txt" >/dev/null; status=$?
verificar "aspas com três palavras separadas por espaço duplo não são citação literal" 0 "$status"

# Entrada vazia: pasta sem nenhum .qmd sai com 2 e um .qmd vazio passa.
mkdir "$tmp/sem-qmd" "$tmp/qmd-vazio"
: >"$tmp/qmd-vazio/a.qmd"
saida=$(sh "$script" "$tmp/sem-qmd" "$tmp/vazio.txt" 2>&1); status=$?
verificar "pasta sem .qmd sai com 2" 2 "$status"
contem "diz que não achou arquivo" "$saida" "nenhum arquivo .qmd encontrado"
sh "$script" "$tmp/qmd-vazio" "$tmp/vazio.txt" >/dev/null 2>&1; status=$?
verificar ".qmd vazio passa" 0 "$status"

[ "$falhas" -eq 0 ] && echo "todos os testes passaram" || { echo "$falhas falha(s)"; exit 1; }
