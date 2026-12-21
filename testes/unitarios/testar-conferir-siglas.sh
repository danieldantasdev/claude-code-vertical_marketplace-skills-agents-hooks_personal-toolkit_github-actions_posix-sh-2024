#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-siglas.sh com capítulos de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-siglas.sh
# shellcheck disable=SC2015,SC2016 # "A && B || C" do fecho e crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-siglas.sh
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

# As formas de expansão aceitas na primeira ocorrência.
printf '%s\n' '# Capítulo' '' \
  'O *LINQ* aparece em itálico.' \
  'O SDK (*software development kit*, kit de desenvolvimento) vem com parênteses.' \
  'O ambiente (*Common Language Runtime*, CLR) vem dentro de parênteses.' \
  'A classe (WFC, classes de fundação) vem com a expansão antes.' \
  'O ambiente *Common Language Runtime* (CLR, ambiente de execução) vem com a expansão antes.' \
  'A visão (*Community Technology Preview*, visão prévia, CTP) fecha o parêntese.' \
  'A ISO/IEC (*International Organization for Standardization*) usa o par com barra.' \
  'O *Async CTP* (*Community Technology Preview*, visão prévia) tem a sigla no nome.' \
  'Os literais UTF-8 (*Unicode Transformation Format*) levam a versão.' \
  'O **GC** (*garbage collector*, coletor de lixo) vem em negrito com parênteses.' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null; status=$?
verificar "as formas de expansão aceitas passam" 0 "$status"

# Parêntese sem expansão, negrito no lugar de itálico e parêntese com maiúscula não valem.
for frase in 'O (XML) solto.' 'O **SDK** em negrito.' 'O SDK (Veja a figura).'; do
  printf '%s\n' '# Capítulo' '' "$frase" >"$tmp/cap/01.qmd"
  sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null; status=$?
  verificar "não vale como expansão: $frase" 1 "$status"
done

# Acento antes da sigla, várias siglas na mesma linha e a legenda de tabela com a marca {#tbl-} ficam certas.
printf '%s\n' '# Capítulo' '' 'Ação com SDK e também LINQ (*Language-Integrated Query*), além do CLR.' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "várias siglas e acento na mesma linha" 1 "$status"
contem "acusa o SDK" "$saida" "primeira ocorrência: SDK"
contem "acusa o CLR" "$saida" "primeira ocorrência: CLR"
case "$saida" in *LINQ*) echo "FALHOU: acusou o LINQ expandido"; falhas=$((falhas + 1)) ;; *) echo "ok: não acusa o LINQ expandido" ;; esac

# Verbete do apêndice C: o título define a sigla e a linha de definição não é conferida; só vale no c-glossario.qmd.
printf '%s\n' '# Glossário' '' '**SDK**' ':   Texto sobre o TAP e o LINQ.' >"$tmp/cap/c-glossario.qmd"
printf '%s\n' '# Capítulo' '' '**SDK**' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "linha só em negrito vale como verbete apenas no c-glossario.qmd" 1 "$status"
contem "acusa o capítulo" "$saida" "01.qmd:3"
case "$saida" in *c-glossario*) echo "FALHOU: acusou o verbete do apêndice C"; falhas=$((falhas + 1)) ;; *) echo "ok: o verbete do apêndice C passa" ;; esac
rm "$tmp/cap/c-glossario.qmd"

# Sigla sem expansão na primeira ocorrência: um achado por sigla, na linha da primeira; a segunda ocorrência não conta.
printf '%s\n' '# Capítulo' '' 'O SDK instalado e o TG2 do grupo.' 'De novo o SDK e o TG2, sem expansão.' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "sigla sem expansão falha" 1 "$status"
contem "aponta o arquivo, a linha e a sigla" "$saida" "01.qmd:3: sigla sem expansão na primeira ocorrência: SDK"
contem "vê a sigla com dígito" "$saida" "primeira ocorrência: TG2"
quantas=$(printf '%s\n' "$saida" | grep -c "SDK")
verificar "acusa a mesma sigla uma vez" 1 "$quantas"

# A expansão depois da primeira ocorrência não salva a primeira.
printf '%s\n' '# Capítulo' '' 'O SDK vem primeiro.' 'O SDK (*software development kit*) vem depois.' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null; status=$?
verificar "expansão só na segunda ocorrência falha" 1 "$status"

# Os Objetivos contam como primeira ocorrência.
printf '%s\n' '# Capítulo' '' '## Objetivos' '' '- Explicar o LINQ' '' '## Conteúdo' '' 'O LINQ (*Language-Integrated Query*) vem depois.' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "sigla sem expansão nos Objetivos falha" 1 "$status"
contem "aponta a linha dos Objetivos" "$saida" "01.qmd:5:"

# Ficam de fora: título, tabela, legenda, código, código em linha, URL, chave de citação, marca de verificação e verbete.
printf '%s\n' '# Capítulo sobre SDK' '' \
  '## Seção sobre LINQ' '' \
  '| SDK | LINQ |' '' \
  ': Legenda com CTP {#tbl-x}' '' \
  '```text' 'SDK LINQ' '```' '' \
  'Código em linha `SDK` e endereço https://exemplo.org/SDK e chave [@SDK-2020] e id {#sec-LINQ}.' \
  'Pendente [a verificar: a data do FAQ].' \
  'A sigla C# e o .NET e NuGet e IntelliSense não são siglas.' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null; status=$?
verificar "título, tabela, legenda, código, URL, chave, marca e verbete ficam de fora" 0 "$status"

# Palavra com letra ou dígito colado não é sigla; sigla cercada por pontuação é.
printf '%s\n' '# Capítulo' '' 'O xSDK e o SDKs e o C#SDK e o v2SDK não contam.' >"$tmp/cap/01.qmd"
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null; status=$?
verificar "letra ou dígito colado não é sigla" 0 "$status"
printf '%s\n' '# Capítulo' '' 'Veja (o SDK) e "o SDK".' '' 'A interface de programação (API) vem escrita antes.' >"$tmp/cap/01.qmd"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "sigla entre pontuação é sigla" 1 "$status"
contem "acusa a sigla entre pontuação" "$saida" "primeira ocorrência: SDK"

# Lista de siglas dispensadas, com comentário e linha em branco.
printf '%s\n' '# Capítulo' '' 'O MIT e o SDK.' >"$tmp/cap/01.qmd"
printf '%s\r\n' '# comentário' '' 'MIT ' >"$tmp/disp.txt"
saida=$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/disp.txt"); status=$?
verificar "sigla dispensada passa e a outra falha" 1 "$status"
contem "acusa a que não foi dispensada" "$saida" "SDK"
case "$saida" in *MIT*) echo "FALHOU: acusou a sigla dispensada"; falhas=$((falhas + 1)) ;; *) echo "ok: não acusa a dispensada" ;; esac
case "$saida" in *comentário*) echo "FALHOU: tratou o comentário como sigla"; falhas=$((falhas + 1)) ;; *) echo "ok: o comentário da lista é ignorado" ;; esac

# Capítulo na lista de aviso só avisa.
printf '%s\n' '01.qmd' >"$tmp/aviso.txt"
saida=$(sh "$script" "$tmp/cap" "$tmp/aviso.txt" "$tmp/vazio.txt"); status=$?
verificar "capítulo na lista de aviso sai com 0" 0 "$status"
contem "marca o achado como aviso" "$saida" "[aviso]"

# Nome que só está contido em outro da lista ("101.qmd" lista, "01.qmd" capítulo) não é capítulo com aviso.
mkdir "$tmp/capx"; cp "$tmp/cap/01.qmd" "$tmp/capx/01.qmd"; echo "101.qmd" >"$tmp/avisos-x.txt"
sh "$script" "$tmp/capx" "$tmp/avisos-x.txt" "$tmp/vazio.txt" >/dev/null; status=$?
verificar "nome contido em outro da lista não é aviso" 1 "$status"

# Sem argumento, lê capítulos, apêndices e prefácio do repositório em que roda.
raiz="$tmp/raiz"; mkdir -p "$raiz/codigos-fontes/capitulos" "$raiz/codigos-fontes/apendices" "$raiz/codigos-fontes/scripts"
: >"$raiz/codigos-fontes/scripts/capitulos-com-aviso.txt"; : >"$raiz/codigos-fontes/scripts/siglas-dispensadas.txt"
printf '%s\n' '# Limpo' >"$raiz/codigos-fontes/capitulos/01.qmd"
printf '%s\n' '# Prefácio' >"$raiz/codigos-fontes/index.qmd"
(cd "$raiz" && sh "$script" >/dev/null 2>&1); status=$?
verificar "sem argumento, texto limpo passa" 0 "$status"
printf '%s\n' '# A' '' 'O SDK sem expansão.' >"$raiz/codigos-fontes/apendices/a.qmd"
saida=$(cd "$raiz" && sh "$script" 2>&1); status=$?
verificar "sem argumento, defeito no apêndice falha" 1 "$status"
contem "aponta o apêndice" "$saida" "a.qmd:3"
rm "$raiz/codigos-fontes/apendices/a.qmd"
printf '%s\n' '# Prefácio' '' 'O SDK sem expansão.' >"$raiz/codigos-fontes/index.qmd"
saida=$(cd "$raiz" && sh "$script" 2>&1); status=$?
verificar "sem argumento, defeito no prefácio falha" 1 "$status"
contem "aponta o prefácio" "$saida" "index.qmd:3"

# Pasta sem arquivo e apêndices ausentes saem com 2.
mkdir "$tmp/vazia"
sh "$script" "$tmp/vazia" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null 2>&1; status=$?
verificar "pasta sem arquivo sai com 2" 2 "$status"
rm -r "$raiz/codigos-fontes/apendices"
(cd "$raiz" && sh "$script" >/dev/null 2>&1); status=$?
verificar "apêndices ausentes sem argumento saem com 2" 2 "$status"

# Entrada vazia: pasta sem nenhum .qmd sai com 2 e um .qmd vazio passa.
mkdir "$tmp/sem-qmd" "$tmp/qmd-vazio"
: >"$tmp/qmd-vazio/a.qmd"
saida=$(sh "$script" "$tmp/sem-qmd" "$tmp/vazio.txt" "$tmp/vazio.txt" 2>&1); status=$?
verificar "pasta sem .qmd sai com 2" 2 "$status"
contem "diz que não achou arquivo" "$saida" "nenhum arquivo .qmd encontrado"
sh "$script" "$tmp/qmd-vazio" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null 2>&1; status=$?
verificar ".qmd vazio passa" 0 "$status"

[ "$falhas" -eq 0 ] && echo "todos os testes passaram" || { echo "$falhas falha(s)"; exit 1; }
