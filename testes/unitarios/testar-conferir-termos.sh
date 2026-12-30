#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-termos.sh com um glossário e capítulos de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-termos.sh
# shellcheck disable=SC2015,SC2016 # "A && B || C" do fecho e crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-termos.sh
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
cat >"$tmp/glossario.md" <<'GLO'
| Termo | O que é | Evitar |
| --- | --- | --- |
| expressão lambda | Função anônima | lambdas, extension method |
| restrição | Condição de tipo | limite |
| tupla | Agrupamento | tuple (sozinho) |
GLO
printf '%s\n' '# Capítulo' 'Usamos lambdas aqui.' >"$tmp/cap/01.qmd"
printf '%s\n' '# Capítulo' 'Usamos expressões lambda.' '`lambdas` em código em linha.' '```' 'lambdas em bloco' '```' 'O extension methods não casa.' 'Um tuple sozinho fica de fora.' >"$tmp/cap/02.qmd"
: >"$tmp/vazio.txt"

saida=$(sh "$script" "$tmp/glossario.md" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "termo proibido em capítulo falha" 1 "$status"
contem "aponta o arquivo e a linha" "$saida" '01.qmd:2: termo a evitar "lambdas" [erro]'
case "$saida" in *02.qmd*) echo "FALHOU: ignora código, palavra parcial e termo com condição"; falhas=$((falhas + 1)) ;; *) echo "ok: ignora código, palavra parcial e termo com condição" ;; esac

echo "01.qmd" >"$tmp/avisos.txt"
saida=$(sh "$script" "$tmp/glossario.md" "$tmp/cap" "$tmp/avisos.txt" "$tmp/vazio.txt"); status=$?
verificar "capítulo da lista com aviso não falha" 0 "$status"
contem "marca o achado como aviso" "$saida" "[aviso]"

# Nome que só está contido em outro da lista ("101.qmd" lista, "01.qmd" capítulo) não é capítulo com aviso.
mkdir "$tmp/capx"; cp "$tmp/cap/01.qmd" "$tmp/capx/01.qmd"; echo "101.qmd" >"$tmp/avisos-x.txt"
sh "$script" "$tmp/glossario.md" "$tmp/capx" "$tmp/avisos-x.txt" "$tmp/vazio.txt" >/dev/null; status=$?
verificar "nome contido em outro da lista não é aviso" 1 "$status"

echo "limite" >"$tmp/ignorados.txt"
printf '%s\n' 'O limite aparece.' >"$tmp/cap/03.qmd"; rm "$tmp/cap/01.qmd"
sh "$script" "$tmp/glossario.md" "$tmp/cap" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null; status=$?
verificar "termo comum fora da lista de ignorados falha" 1 "$status"
sh "$script" "$tmp/glossario.md" "$tmp/cap" "$tmp/vazio.txt" "$tmp/ignorados.txt" >/dev/null; status=$?
verificar "termo da lista de ignorados passa" 0 "$status"

sh "$script" "$tmp/nao-existe.md" "$tmp/cap" >/dev/null 2>&1; status=$?
verificar "glossário ausente dá status 2" 2 "$status"

# Termo estrangeiro em itálico é a forma permitida; o mesmo termo solto é achado.
cat >"$tmp/glossario-italico.md" <<'GLO'
| Termo | O que é | Evitar |
| --- | --- | --- |
| união | Tipo de valor de um entre vários tipos | union type, discriminated union |
GLO
mkdir "$tmp/cap-italico"
printf '%s\n' '# Capítulo' 'A união (*union type*) vem em itálico.' 'Aqui o union type aparece solto.' >"$tmp/cap-italico/01.qmd"
saida=$(sh "$script" "$tmp/glossario-italico.md" "$tmp/cap-italico" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "termo solto falha mesmo com o termo em itálico em outra linha" 1 "$status"
contem "aponta só a linha do termo solto" "$saida" '01.qmd:3: termo a evitar "union type" [erro]'
case "$saida" in *01.qmd:2:*) echo "FALHOU: ignora o termo em itálico"; falhas=$((falhas + 1)) ;; *) echo "ok: ignora o termo em itálico" ;; esac

# Negrito não apaga o termo, e asterisco de lista ou de multiplicação não abre itálico.
mkdir "$tmp/cap-negrito"
printf '%s\n' '# Capítulo' '**union type**' '* item union type *x*' '2 * 3 * 4 union type' >"$tmp/cap-negrito/01.qmd"
saida=$(sh "$script" "$tmp/glossario-italico.md" "$tmp/cap-negrito" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "termo em negrito, em item de lista ou perto de multiplicação falha" 1 "$status"
contem "aponta o negrito" "$saida" '01.qmd:2: termo a evitar "union type"'
contem "aponta o item de lista" "$saida" '01.qmd:3: termo a evitar "union type"'
contem "aponta a multiplicação" "$saida" '01.qmd:4: termo a evitar "union type"'

# Sigla curta da coluna Evitar (MSIL, IL): acusada solta, aceita em itálico e não casa dentro de outra palavra.
cat >"$tmp/glossario-cil.md" <<'GLO'
| Termo | O que é | Evitar |
| --- | --- | --- |
| CIL | Linguagem intermediária. MSIL e IL são nomes anteriores. | MSIL, IL |
GLO
mkdir "$tmp/cap-cil"
printf '%s\n' '# Capítulo' 'O programa em IL solto.' 'O nome MSIL solto.' 'O nome *IL* em itálico, o *MSIL* também.' 'A CIL, o IL2CPP e o Ilasm.exe não casam.' 'Um il minúsculo também não.' >"$tmp/cap-cil/01.qmd"
saida=$(sh "$script" "$tmp/glossario-cil.md" "$tmp/cap-cil" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "IL e MSIL soltos falham" 1 "$status"
contem "acusa o IL solto" "$saida" '01.qmd:2: termo a evitar "IL" [erro]'
contem "acusa o MSIL solto" "$saida" '01.qmd:3: termo a evitar "MSIL" [erro]'
case "$saida" in *01.qmd:4*|*01.qmd:5*|*01.qmd:6*) echo "FALHOU: aceita o itálico e não casa dentro de outra palavra"; falhas=$((falhas + 1)) ;; *) echo "ok: aceita o itálico e não casa dentro de outra palavra" ;; esac

# Sem argumento, o script lê os capítulos, os apêndices e o prefácio do repositório em que roda.
raiz="$tmp/raiz"; mkdir -p "$raiz/codigos-fontes/capitulos" "$raiz/codigos-fontes/apendices" "$raiz/documentacoes" "$raiz/codigos-fontes/scripts"
printf '%s\n' '| Termo | O que é | Evitar |' '| --- | --- | --- |' '| C# | A linguagem | C Sharp |' >"$raiz/documentacoes/glossario.md"
: >"$raiz/codigos-fontes/scripts/capitulos-com-aviso.txt"; : >"$raiz/codigos-fontes/scripts/termos-ignorados.txt"
printf '%s\n' '# Limpo' >"$raiz/codigos-fontes/capitulos/01.qmd"
printf '%s\n' '# Prefácio' >"$raiz/codigos-fontes/index.qmd"
raizscript=$script
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "sem argumento, capítulos e apêndices limpos passam" 0 "$status"
printf '%s\n' '# Capítulo' 'Usa C Sharp aqui.' >"$raiz/codigos-fontes/apendices/a.qmd"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "sem argumento, defeito no apêndice falha" 1 "$status"
contem "aponta o apêndice" "$saida" 'a.qmd:2'
rm "$raiz/codigos-fontes/apendices/a.qmd"
printf '%s\n' '# Capítulo' 'Usa C Sharp aqui.' >"$raiz/codigos-fontes/index.qmd"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "sem argumento, defeito no prefácio falha" 1 "$status"
contem "aponta o prefácio" "$saida" 'index.qmd:2'
printf '%s\n' '**C Sharp**' >"$raiz/codigos-fontes/apendices/c-glossario.qmd"
printf '%s\n' '# Prefácio' >"$raiz/codigos-fontes/index.qmd"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "o apêndice C fica de fora" 0 "$status"
mkdir "$tmp/apx"; printf '%s\n' '**C Sharp**' >"$tmp/apx/c-glossario.qmd"
sh "$script" "$raiz/documentacoes/glossario.md" "$tmp/apx" >/dev/null 2>&1; status=$?
verificar "o apêndice C fica de fora também por argumento" 2 "$status"

# Sem argumento, lê também documentacoes/ e codigos-fontes/capa/ (o glossário de trabalho, que lista os termos, fica de fora).
mkdir -p "$raiz/documentacoes/diagramas" "$raiz/codigos-fontes/capa/volume-t" "$raiz/codigos-fontes/capa/alternativas"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "o glossário em documentacoes/ não é lido" 0 "$status"
printf '%s\n' '# Guia' 'Aqui diz C Sharp.' >"$raiz/documentacoes/guia.md"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "termo a evitar em documentacoes/ falha" 1 "$status"
contem "aponta o caminho e a linha em documentacoes/" "$saida" 'documentacoes/guia.md:2: termo a evitar "C Sharp" [erro]'
rm "$raiz/documentacoes/guia.md"
printf '%s\n' 'Diz C Sharp.' >"$raiz/documentacoes/diagramas/d.md"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "termo a evitar em subpasta de documentacoes/ falha" 1 "$status"
contem "aponta o arquivo da subpasta" "$saida" 'documentacoes/diagramas/d.md:1'
rm "$raiz/documentacoes/diagramas/d.md"
printf '%s\n' '# Capa' 'Use C Sharp no exemplo.' >"$raiz/codigos-fontes/capa/README.md"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "termo a evitar no README da capa falha" 1 "$status"
contem "aponta o README da capa" "$saida" 'codigos-fontes/capa/README.md:2'
rm "$raiz/codigos-fontes/capa/README.md"
printf '%s\n' 'APOIO="C Sharp"' >"$raiz/codigos-fontes/capa/volume-t/dados.env"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "termo a evitar no dados.env falha" 1 "$status"
contem "aponta o dados.env" "$saida" 'codigos-fontes/capa/volume-t/dados.env:1'
rm "$raiz/codigos-fontes/capa/volume-t/dados.env"
printf '%s\n' '<svg><text>C Sharp</text></svg>' >"$raiz/codigos-fontes/capa/alternativas/a.svg"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "termo a evitar no SVG da capa falha" 1 "$status"
contem "aponta o SVG" "$saida" 'codigos-fontes/capa/alternativas/a.svg:1'
# Linha de mais de 2000 caracteres em SVG (a gravura em base64) não é lida; a mesma linha em .md é.
longa=$(awk 'BEGIN { printf "x/C Sharp/"; for (i = 0; i < 2100; i++) printf "A"; printf "\n" }')
printf '%s\n' "$longa" >"$raiz/codigos-fontes/capa/alternativas/a.svg"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "linha longa de SVG (base64) fica de fora" 0 "$status"
rm "$raiz/codigos-fontes/capa/alternativas/a.svg"
printf '%s\n' "$longa" >"$raiz/documentacoes/longa.md"; sed -i.bak 's#x/C Sharp/#x C Sharp #' "$raiz/documentacoes/longa.md"; rm -f "$raiz/documentacoes/longa.md.bak"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "linha longa em .md continua sendo lida" 1 "$status"
rm "$raiz/documentacoes/longa.md"
printf '%s\n' 'Texto com `C Sharp` em código em linha.' >"$raiz/documentacoes/codigo.md"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "código em linha em documentacoes/ fica de fora" 0 "$status"
rm "$raiz/documentacoes/codigo.md"
# Com a pasta como argumento, documentacoes/ não é lida.
printf '%s\n' 'Aqui diz C Sharp.' >"$raiz/documentacoes/guia.md"
sh "$script" "$raiz/documentacoes/glossario.md" "$raiz/codigos-fontes/capitulos" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null 2>&1; status=$?
verificar "com a pasta como argumento, documentacoes/ fica de fora" 0 "$status"
rm "$raiz/documentacoes/guia.md"

saida=$(cd "$raiz" && sh "$raizscript" 2>&1)
verificar "fora de um repositório git, o erro do git não aparece" "" "$saida"
# Num repositório git, o que o git ignora não vai para o CI e não é lido; o resto, rastreado ou não, é lido.
git -C "$raiz" init -q
printf '%s\n' 'documentacoes/relatorios/' 'codigos-fontes/capitulos/rascunho.qmd' >"$raiz/.gitignore"
mkdir "$raiz/documentacoes/relatorios"
printf '%s\n' 'Diz C Sharp.' >"$raiz/documentacoes/relatorios/fontes.md"
printf '%s\n' 'Diz C Sharp.' >"$raiz/documentacoes/relatorios/relatório de fontes.md"
printf '%s\n' 'Diz C Sharp.' >"$raiz/codigos-fontes/capitulos/rascunho.qmd"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "o que o git ignora fica de fora, com acento e espaço no nome e também em capítulo" 0 "$status"
verificar "o arquivo ignorado não gera saída" "" "$saida"
printf '%s\n' 'Diz C Sharp.' >"$raiz/documentacoes/novo.md"
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "arquivo novo, ainda não rastreado, é lido" 1 "$status"
contem "aponta o arquivo novo" "$saida" 'documentacoes/novo.md:1'
rm "$raiz/documentacoes/novo.md"
git -C "$raiz" add -f documentacoes/relatorios/fontes.md
saida=$(cd "$raiz" && sh "$raizscript" 2>&1); status=$?
verificar "arquivo rastreado é lido, mesmo casando com o .gitignore" 1 "$status"
contem "aponta o arquivo rastreado" "$saida" 'documentacoes/relatorios/fontes.md:1'
rm -rf "$raiz/.git" "$raiz/.gitignore" "$raiz/documentacoes/relatorios" "$raiz/codigos-fontes/capitulos/rascunho.qmd"

# Pasta sem arquivo .qmd e apêndices ausentes sem argumento saem com 2, e não passam em silêncio.
mkdir "$tmp/vazia"
sh "$script" "$raiz/documentacoes/glossario.md" "$tmp/vazia" >/dev/null 2>&1; status=$?
verificar "pasta sem arquivo sai com 2" 2 "$status"
rm -r "$raiz/codigos-fontes/apendices"
(cd "$raiz" && sh "$raizscript" >/dev/null 2>&1); status=$?
verificar "apêndices ausentes sem argumento saem com 2" 2 "$status"

# Normalização do ignorado (linha inteira, não pedaço) e da chave de citação (não é prosa).
mkdir "$tmp/capn"
printf '%s\n' '| Termo | O que é | Evitar |' '| --- | --- | --- |' '| restrição | Condição de tipo | limite, limites |' '| lambda | Função | lambdas |' >"$tmp/glossario-n.md"
echo "limite" >"$tmp/ignorados-n.txt"
printf '%s\n' '# Capítulo' 'Os limites aparecem aqui.' >"$tmp/capn/01.qmd"
saida=$(sh "$script" "$tmp/glossario-n.md" "$tmp/capn" "$tmp/vazio.txt" "$tmp/ignorados-n.txt"); status=$?
verificar "termo ignorado vale só como linha inteira" 1 "$status"
contem "ainda acusa o termo que só contém o ignorado" "$saida" '01.qmd:2: termo a evitar "limites" [erro]'
printf '%s\n' '# Capítulo' 'A fonte [@msl-lambdas] descreve a função.' >"$tmp/capn/01.qmd"
sh "$script" "$tmp/glossario-n.md" "$tmp/capn" "$tmp/vazio.txt" "$tmp/ignorados-n.txt" >/dev/null; status=$?
verificar "termo dentro da chave de citação não é achado" 0 "$status"

# Itens da coluna Evitar separados por vírgula sem espaço, e item com condição entre parênteses fica de fora.
printf '%s\n' '| Termo | O que é | Evitar |' '| --- | --- | --- |' '| lambda | Função | lambdas,extension method, tuple (sozinho) |' >"$tmp/glossario-v.md"
printf '%s\n' '# Capítulo' 'Usamos lambdas aqui.' 'Veja o extension method.' 'Um tuple (sozinho) aparece.' >"$tmp/capn/01.qmd"
saida=$(sh "$script" "$tmp/glossario-v.md" "$tmp/capn" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "itens separados por vírgula sem espaço são todos conferidos" 1 "$status"
contem "acusa o primeiro item" "$saida" '01.qmd:2: termo a evitar "lambdas"'
contem "acusa o segundo item" "$saida" '01.qmd:3: termo a evitar "extension method"'
case "$saida" in *01.qmd:4*) echo "FALHOU: acusou o termo com condição entre parênteses"; falhas=$((falhas + 1)) ;; *) echo "ok: termo com condição entre parênteses fica de fora" ;; esac

# Entrada vazia: pasta sem nenhum .qmd sai com 2 e um .qmd vazio passa.
mkdir "$tmp/sem-qmd" "$tmp/qmd-vazio"
: >"$tmp/qmd-vazio/a.qmd"
saida=$(sh "$script" "$tmp/glossario.md" "$tmp/sem-qmd" "$tmp/vazio.txt" "$tmp/vazio.txt" 2>&1); status=$?
verificar "pasta sem .qmd sai com 2" 2 "$status"
contem "diz que não achou arquivo" "$saida" "nenhum arquivo .qmd encontrado"
sh "$script" "$tmp/glossario.md" "$tmp/qmd-vazio" "$tmp/vazio.txt" "$tmp/vazio.txt" >/dev/null 2>&1; status=$?
verificar ".qmd vazio passa" 0 "$status"

# Fonte lida e "não leu" são formas a evitar; "consultada em" e a frase de lacuna do volume 2 passam.
cat >"$tmp/glossario-fonte.md" <<'GLO'
| Termo | O que é | Evitar |
| --- | --- | --- |
| fonte consultada | A fonte aberta e conferida antes de citar | fonte lida, fontes lidas, não leu, não lido, não lida, não lidos, não lidas, foi lido em, foi lida em, foram lidos em, foram lidas em |
GLO
mkdir "$tmp/cap-fonte"
printf '%s\n' '# Capítulo' 'O capítulo não leu o artigo.' 'A página foi lida em 2026.' 'Cada fonte lida entra no apêndice.' 'Os textos ditos como não lidos.' >"$tmp/cap-fonte/01.qmd"
printf '%s\n' '# Capítulo' 'O capítulo não consultou o artigo.' 'A página foi consultada em 2026.' 'Nenhuma fonte do capítulo documenta a data.' 'O arquivo pode ser lido em UTF-8.' >"$tmp/cap-fonte/02.qmd"
saida=$(sh "$script" "$tmp/glossario-fonte.md" "$tmp/cap-fonte" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "forma antiga de fonte lida falha" 1 "$status"
contem "acusa \"não leu\"" "$saida" '01.qmd:2: termo a evitar "não leu" [erro]'
contem "acusa \"foi lida em\"" "$saida" '01.qmd:3: termo a evitar "foi lida em" [erro]'
contem "acusa \"não lidos\"" "$saida" '01.qmd:5: termo a evitar "não lidos" [erro]'
contem "acusa \"fonte lida\"" "$saida" '01.qmd:4: termo a evitar "fonte lida" [erro]'
case "$saida" in *02.qmd*) echo "FALHOU: forma nova de consultada passa"; falhas=$((falhas + 1)) ;; *) echo "ok: forma nova de consultada passa" ;; esac

# Item da coluna Evitar escrito entre aspas, retas ou curvas, vale sem elas; a condição entre parênteses continua de fora.
cat >"$tmp/glossario-aspas.md" <<'GLO'
| Termo | O que é | Evitar |
| --- | --- | --- |
| Hot Reload | Troca de código em execução | "recarga a quente", “recarga rápida”, Nuget |
| cor do volume | A cor da capa | "tema" (só para a cor) |
| foo | Item com aspas só numa ponta | a palavra "foo", "bar" sem qualificar |
GLO
mkdir "$tmp/cap-aspas"
printf '%s\n' '# Capítulo' 'A recarga a quente ajuda.' 'Diz "recarga a quente" entre aspas.' 'A recarga rápida também.' 'O Nuget sem aspas.' 'O tema do capítulo.' 'Usa a palavra "foo bar" aqui.' 'O bar" sem qualificar.' >"$tmp/cap-aspas/01.qmd"
saida=$(sh "$script" "$tmp/glossario-aspas.md" "$tmp/cap-aspas" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "termo escrito entre aspas no glossário falha" 1 "$status"
contem "acusa o termo de aspas retas no texto sem aspas" "$saida" '01.qmd:2: termo a evitar "recarga a quente" [erro]'
contem "acusa o termo de aspas retas no texto com aspas" "$saida" '01.qmd:3: termo a evitar "recarga a quente" [erro]'
contem "acusa o termo de aspas curvas" "$saida" '01.qmd:4: termo a evitar "recarga rápida" [erro]'
contem "acusa o termo sem aspas ao lado dos com aspas" "$saida" '01.qmd:5: termo a evitar "Nuget" [erro]'
case "$saida" in *01.qmd:6*) echo "FALHOU: termo entre aspas com condição fica de fora"; falhas=$((falhas + 1)) ;; *) echo "ok: termo entre aspas com condição fica de fora" ;; esac
printf '%s\n' 'recarga a quente' 'recarga rápida' 'Nuget' >"$tmp/ignorados-aspas.txt"
sh "$script" "$tmp/glossario-aspas.md" "$tmp/cap-aspas" "$tmp/vazio.txt" "$tmp/ignorados-aspas.txt" >/dev/null; status=$?
verificar "termo entre aspas no glossário é ignorado pela lista sem aspas" 0 "$status"

case "$saida" in *01.qmd:7*|*01.qmd:8*) echo "FALHOU: aspas em só uma ponta do item ficam nele"; falhas=$((falhas + 1)) ;; *) echo "ok: aspas em só uma ponta do item ficam nele" ;; esac

# O ponto colado antes do termo faz parte da palavra (.NET Standard); o ponto depois dele é fim de frase.
cat >"$tmp/glossario-ponto.md" <<'GLO'
| Termo | O que é | Evitar |
| --- | --- | --- |
| .NET Standard | A especificação comum | "NET Standard" |
GLO
mkdir "$tmp/cap-ponto"
printf '%s\n' '# Capítulo' 'O .NET Standard passa.' 'O NET Standard solto.' 'Fim de frase com NET Standard.' 'Fim. NET Standard começa a frase.' 'O .NET Standard e o NET Standard na mesma linha.' >"$tmp/cap-ponto/01.qmd"
saida=$(sh "$script" "$tmp/glossario-ponto.md" "$tmp/cap-ponto" "$tmp/vazio.txt" "$tmp/vazio.txt"); status=$?
verificar "termo que é pedaço de outro falha só quando está solto" 1 "$status"
for linha in 3 4 5 6; do contem "acusa o termo solto da linha $linha" "$saida" "01.qmd:$linha: termo a evitar \"NET Standard\" [erro]"; done
case "$saida" in *01.qmd:2:*) echo "FALHOU: .NET Standard não casa com NET Standard"; falhas=$((falhas + 1)) ;; *) echo "ok: .NET Standard não casa com NET Standard" ;; esac

[ "$falhas" -eq 0 ] && echo "todos os testes passaram" || { echo "$falhas falha(s)"; exit 1; }
