#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-glossario.sh com glossários e apêndices de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-glossario.sh
# shellcheck disable=SC2015,SC2016 # "A && B || C" do fecho e crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-glossario.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0

verificar() { # descrição, status esperado, status obtido
  if [ "$2" = "$3" ]; then printf 'ok: %s\n' "$1"; else printf 'FALHOU: %s (esperado %s, obtido %s)\n' "$1" "$2" "$3"; falhas=$((falhas + 1)); fi
}
contem() { # descrição, saída, trecho
  case "$2" in *"$3"*) printf 'ok: %s\n' "$1" ;; *) printf 'FALHOU: %s\n' "$1"; falhas=$((falhas + 1)) ;; esac
}

printf '%s\n' '# Glossário' '' '| Termo | O que é | Evitar |' '| --- | --- | --- |' \
  '| C# | A linguagem. Grafia sempre `C#` | C Sharp |' \
  '| *COOL* (linguagem orientada a objetos tipo C) | Nome de projeto. Grafia `COOL` na primeira ocorrência | Cool |' \
  '| expressão `switch` | Expressão com braços | switch expression |' >"$tmp/glossario.md"

# Mesmos termos, com negrito, itálico e crase diferentes, e a contagem certa, passam.
printf '%s\n' '# Apêndice C' '## Conteúdo' '' '**C#**' ':   A linguagem do livro' '' \
  '**_COOL_ (linguagem orientada a objetos tipo C)**' ':   Nome do projeto' '' \
  '**expressão `switch`**' ':   Expressão que devolve um valor' '' '## Resumo' '' '- São 3 termos, na grafia que o livro adotou.' >"$tmp/ok.qmd"
sh "$script" "$tmp/glossario.md" "$tmp/ok.qmd" >/dev/null; status=$?
verificar "os mesmos termos e a contagem certa passam" 0 "$status"

# Termo que falta no apêndice é achado.
printf '%s\n' '# Apêndice C' '**C#**' ':   A linguagem' '' '**_COOL_ (linguagem orientada a objetos tipo C)**' ':   Nome' '' '- São 2 termos.' >"$tmp/falta.qmd"
saida=$(sh "$script" "$tmp/glossario.md" "$tmp/falta.qmd"); status=$?
verificar "termo que falta no apêndice falha" 1 "$status"
contem "aponta o termo que falta" "$saida" 'falta no apêndice C: expressão switch'

# Termo a mais no apêndice é achado.
printf '%s\n' '# Apêndice C' '**C#**' ':   A' '' '**_COOL_ (linguagem orientada a objetos tipo C)**' ':   N' '' '**expressão `switch`**' ':   E' '' '**novo termo**' ':   X' '' '- São 4 termos.' >"$tmp/sobra.qmd"
saida=$(sh "$script" "$tmp/glossario.md" "$tmp/sobra.qmd"); status=$?
verificar "termo a mais no apêndice falha" 1 "$status"
contem "aponta o termo a mais" "$saida" 'não está no glossário: novo termo'

# Contagem errada no resumo é achado.
sed 's/São 3 termos/São 5 termos/' "$tmp/ok.qmd" >"$tmp/conta.qmd"
saida=$(sh "$script" "$tmp/glossario.md" "$tmp/conta.qmd"); status=$?
verificar "contagem errada no resumo falha" 1 "$status"
contem "aponta a contagem" "$saida" 'diz 5 termos, e há 3 verbetes'

# Resumo sem a linha "São N termos" é achado.
grep -v "São 3 termos" "$tmp/ok.qmd" >"$tmp/semlinha.qmd"
saida=$(sh "$script" "$tmp/glossario.md" "$tmp/semlinha.qmd"); status=$?
verificar "resumo sem a linha de contagem falha" 1 "$status"
contem "aponta o resumo sem contagem" "$saida" 'não traz a linha'

# Arquivo ausente sai com 2.
sh "$script" "$tmp/glossario.md" "$tmp/nao-existe.qmd" >/dev/null 2>&1; status=$?
verificar "apêndice ausente sai com 2" 2 "$status"

# Termo que começa por "Termo" não é tomado por cabeçalho.
printf '%s\n' '| Termo | O que é | Evitar |' '| --- | --- | --- |' '| Termo técnico | X | Y |' >"$tmp/g2.md"
printf '%s\n' '**Termo técnico**' ':   X' '' '- São 1 termos.' >"$tmp/a2.qmd"
sh "$script" "$tmp/g2.md" "$tmp/a2.qmd" >/dev/null; status=$?
verificar "termo que começa por Termo passa" 0 "$status"

# Normalização do espaço: verbete com espaços dentro do negrito vale como o mesmo termo.
sed 's/^\*\*C#\*\*$/** C# **/' "$tmp/ok.qmd" >"$tmp/espaco.qmd"
sh "$script" "$tmp/glossario.md" "$tmp/espaco.qmd" >/dev/null; status=$?
verificar "espaço dentro do negrito do verbete passa" 0 "$status"

# Ordem dos termos: o glossário em outra ordem que a do apêndice dá o mesmo resultado.
printf '%s\n' '# Glossário' '' '| Termo | O que é | Evitar |' '| --- | --- | --- |' \
  '| expressão `switch` | Expressão com braços | switch expression |' \
  '| *COOL* (linguagem orientada a objetos tipo C) | Nome de projeto | Cool |' \
  '| C# | A linguagem | C Sharp |' >"$tmp/glossario-ordem.md"
sh "$script" "$tmp/glossario-ordem.md" "$tmp/ok.qmd" >/dev/null; status=$?
verificar "glossário em ordem diferente da do apêndice passa" 0 "$status"

# Entrada vazia: apêndice sem verbetes acusa os termos do glossário; glossário e apêndice vazios acusam o resumo sem contagem.
printf '%s\n' '| Termo | O que é | Evitar |' '| --- | --- | --- |' '| X | y | z |' >"$tmp/g-um.md"
printf '%s\n' '| Termo | O que é | Evitar |' '| --- | --- | --- |' >"$tmp/g-vazio.md"
: >"$tmp/ap-vazio.qmd"
saida=$(sh "$script" "$tmp/g-um.md" "$tmp/ap-vazio.qmd"); status=$?
verificar "apêndice vazio falha" 1 "$status"
contem "aponta o termo que falta" "$saida" "termo do glossário que falta no apêndice C: x"
saida=$(sh "$script" "$tmp/g-vazio.md" "$tmp/ap-vazio.qmd"); status=$?
verificar "glossário e apêndice vazios falham pelo resumo sem contagem" 1 "$status"
contem "aponta o resumo sem contagem" "$saida" "não traz a linha"

# Termo só do projeto (lista de exceção) não precisa estar no apêndice; sem a lista, o mesmo termo falta.
printf '%s\n' '| Termo | O que é | Evitar |' '| --- | --- | --- |' '| C# | A linguagem | C Sharp |' '| Cor do volume | Do processo | tema |' >"$tmp/g-proj.md"
printf '%s\n' '**C#**' ':   A linguagem' '' '- São 1 termos.' >"$tmp/a-proj.qmd"
printf '%s\n' '# comentário' 'Cor do volume' >"$tmp/so-projeto.txt"
sh "$script" "$tmp/g-proj.md" "$tmp/a-proj.qmd" "$tmp/so-projeto.txt" >/dev/null; status=$?
verificar "termo da lista de só do projeto fora do apêndice passa" 0 "$status"
saida=$(sh "$script" "$tmp/g-proj.md" "$tmp/a-proj.qmd" "$tmp/nao-existe.txt"); status=$?
verificar "o mesmo termo sem a lista falha" 1 "$status"
contem "aponta o termo que falta" "$saida" "falta no apêndice C: cor do volume"
# A lista não esconde termo a mais no apêndice.
printf '%s\n' '**C#**' ':   A' '' '**Cor do volume**' ':   X' '' '**outro**' ':   Y' '' '- São 3 termos.' >"$tmp/a-proj2.qmd"
saida=$(sh "$script" "$tmp/g-proj.md" "$tmp/a-proj2.qmd" "$tmp/so-projeto.txt"); status=$?
verificar "a lista não esconde termo a mais no apêndice" 1 "$status"
contem "aponta o termo a mais" "$saida" "não está no glossário: outro"

[ "$falhas" -eq 0 ] && echo "todos os testes passaram" || { echo "$falhas falha(s)"; exit 1; }
