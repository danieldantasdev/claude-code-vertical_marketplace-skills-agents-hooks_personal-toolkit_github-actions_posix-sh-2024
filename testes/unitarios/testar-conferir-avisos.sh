#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-avisos.sh com capítulos e bibliografia de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-avisos.sh
# shellcheck disable=SC2016 # crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-avisos.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
unset GITHUB_STEP_SUMMARY

verificar() { # descrição, esperado, obtido
  if [ "$2" = "$3" ]; then printf 'ok: %s\n' "$1"; else printf 'FALHOU: %s (esperado %s, obtido %s)\n' "$1" "$2" "$3"; falhas=$((falhas + 1)); fi
}
mkdir "$tmp/cap"
: >"$tmp/vazio.txt"
cat >"$tmp/refs.bib" <<'BIB'
% author = {Linha, Bia},
@comment{nada, author = {Comentada, Ana}}
@string{cadeia, author = {Cadeia, Ana}}
@preamble{pre, author = {Preambular, Bia}}
@misc{norte, organization = {Editora Norte.}, year = {2000}}
@book{smith-karpinski,
  author = {Smith, David Eugene and Karpinski, Louis Charles},
  year   = {1911}
}
@online{mankani,
  title        = {Plates},
  organization = {The Indian Analyst},
  urldate      = {2026-12-31}
}
@online{com-date,
  editor = {Silva, João},
%  author = {Linha, Bia},
  date   = {2020-01-02}
}
@online{raji-bases,
  author = {Raji, Wissam},
  year   = {},
  urldate = {2026-12-31}
}
@book{cerca,
  author = {Lam, Carlos},
  year   = {c. 1650}
}
BIB
capitulo() { printf '%s\n' "$@" >"$tmp/cap/01.qmd"; }
rodar() { saida=$(sh "$script" "$tmp/cap" "${1:-$tmp/vazio.txt}" "$tmp/refs.bib" 2>&1); status=$?; }
aponta() { # descrição, trecho: a saída tem só este achado, e o status é 0
  rodar
  verificar "$1: não reprova" 0 "$status"
  verificar "$1: um achado só" 1 "$(printf '%s\n' "$saida" | grep -c .)"
  case "$saida" in *"$2"*) verificar "$1" sim sim ;; *) verificar "$1" "$2" "$saida" ;; esac
}
cala() { rodar; verificar "$1" "0:" "$status:$saida"; } # descrição: nenhum achado

# Lugar do aviso
capitulo 'Datta a defende contra Kaye [@smith-karpinski]. Para eles, as formas bastam. Este livro não consultou Kaye.'
aponta "aviso uma frase depois do lugar" "01.qmd:1: aviso sem chave na frase anterior: livro não consultou Kaye"
capitulo 'Datta a defende contra Kaye [@smith-karpinski]. Este livro não consultou Kaye.'
cala "aviso logo depois da chave"
capitulo '' 'Datta a defende contra Kaye.' 'Este livro consultou só o resumo de Kaye.'
aponta "consultou só, com a frase em outra linha do parágrafo" "01.qmd:2: aviso sem chave na frase anterior: consultou só o resumo de Kaye"
capitulo 'Datta a defende [@smith-karpinski].' 'Este livro consultou só o resumo de Kaye.'
cala "parágrafo de duas linhas, com a chave na primeira"
capitulo 'Há texto [@smith-karpinski].' '' 'Este livro não consultou Kaye.'
aponta "chave só no parágrafo de antes não vale" "01.qmd:3: aviso sem chave"
capitulo 'Há texto [@smith-karpinski]. Este livro não consultou Kaye. Este livro não consultou Lam.'
cala "aviso logo depois de outro vale pela frase de antes dos dois"
capitulo 'Há texto. Este livro não consultou Kaye. Este livro não consultou Lam.'
rodar; verificar "dois avisos seguidos sem chave: os dois saem" 2 "$(printf '%s\n' "$saida" | grep -c 'aviso sem chave')"
capitulo 'Há texto [@smith-karpinski]. Este livro não consultou Kaye e consultou só o resumo de Lam.'
cala "os dois avisos na mesma frase"
capitulo 'É a de G. F. Karpinski, de 50 a.C. ou depois [@smith-karpinski]. Este livro não consultou Kaye.'
cala "inicial e a.C. não partem a frase"
capitulo 'Ele escreveu a Karpinski (ver @smith-karpinski). Este livro não consultou Kaye.'
aponta "referência sem colchete não é a chave do fato" "aviso sem chave"
capitulo 'Este livro consultou a edição inteira.'
cala "consultou por inteiro não é aviso"

capitulo 'Há dúvida [@smith-karpinski], diz G. F. Karpinski. Este livro não consultou Kaye.'
cala "sobrenome depois das iniciais não começa outra frase"
capitulo 'Há texto [@smith-karpinski]. Este livro não consultou Kaye.' '' 'Há mais texto. Este livro não consultou Lam. Este livro não consultou Chen.'
rodar; verificar "o aviso certo de um parágrafo não vale para o seguinte" 2 "$(printf '%s\n' "$saida" | grep -c '01.qmd:3: aviso sem chave')"
capitulo 'Há texto. Este livro não consultou Kaye. Ele é de 1907.'
rodar; verificar "a mensagem para no fim da frase do aviso" '01.qmd:1: aviso sem chave na frase anterior: livro não consultou Kaye [aviso]' "$saida"
for pronome in o a os as; do
  capitulo "Há texto. Este livro não $pronome consultou."
  aponta "não $pronome consultou também é aviso" "livro não $pronome consultou"
done
for fim in '!' '?' '.)' '."' '.*'; do
  capitulo "Há texto [@smith-karpinski]. É isso$fim Este livro não consultou Kaye."
  aponta "frase que termina em $fim" "aviso sem chave"
done
for comeco in '"Este' '“Este' '(Este' '*Este' '[Este' 'É que este'; do
  capitulo "Há texto [@smith-karpinski]. É isso. $comeco livro não consultou Kaye."
  aponta "frase que começa em $comeco" "aviso sem chave"
done
capitulo 'Segundo as placas [@smith-karpinski], é de 50 a.C. Este livro não consultou Kaye.'
cala "a.C. fecha a frase quando vem maiúscula"
capitulo 'As placas [@smith-karpinski] são do séc. XII. Este livro não consultou Kaye.'
cala "séc. não fecha a frase"
capitulo 'Há texto [@smith-karpinski]. O maior era 5. Este livro não consultou Kaye.'
aponta "número de um algarismo fecha a frase" "aviso sem chave"
capitulo 'Há texto. Este livro só consultou o resumo.'
aponta "só consultou também é aviso" "livro só consultou o resumo"

# Data da consulta
capitulo 'As placas trazem o ano [@mankani].'
aponta "fonte sem ano, sem a data da consulta" "01.qmd:1: fonte sem ano, citada sem a data da consulta: mankani"
capitulo 'As placas trazem o ano [@mankani]. A cópia foi consultada em dezembro de 2026.'
cala "data da consulta na frase seguinte do parágrafo"
capitulo 'As placas trazem o ano [@mankani]. A cópia foi consultada.'
aponta "consultada sem dizer quando" "fonte sem ano"
capitulo 'As placas trazem o ano, diz a página de março de 2026 [@mankani].'
aponta "mês e ano sem dizer que é da consulta" "fonte sem ano"
meses='janeiro fevereiro março abril maio junho julho agosto setembro outubro novembro dezembro'
: >"$tmp/cap/01.qmd"
n=0
for mes in $meses; do # um parágrafo e uma fonte sem ano para cada mês
  n=$((n + 1))
  printf '@online{mes%s, author = {Raji, Wissam}}\n' "$n" >>"$tmp/refs.bib"
  printf 'Há o ano [@mes%s]. A cópia foi consultada em %s de 2026.\n\n' "$n" "$mes" >>"$tmp/cap/01.qmd"
done
cala "data da consulta em qualquer mês"
capitulo 'O relatório de março de 2020 cita a placa [@mankani]. A cópia foi consultada.'
aponta "a data de uma frase não é a da consulta de outra" "fonte sem ano"
capitulo 'As placas [@mankani; @smith-karpinski]. Este livro não consultou o relatório de março de 2020.'
aponta "a data num aviso de não consultou não vale" "consulta: mankani"
capitulo 'As placas [@mankani; @smith-karpinski]. Este livro não a consultou em março de 2020.'
aponta "o mesmo, com pronome" "consulta: mankani"
capitulo 'Consultada em março de 2026, a cópia traz o ano [@mankani].' '' 'De novo, a placa [@mankani].'
cala "só a primeira citação pede a data"
capitulo 'De início, a placa [@mankani].' '' 'Consultada em março de 2026, a cópia [@mankani].'
aponta "data só na segunda citação" "01.qmd:1: fonte sem ano"
capitulo '| Lugar | Fonte |' '| --- | --- |' '| Mankani | [@mankani] |'
aponta "citação na tabela conta" "01.qmd:1: fonte sem ano"
capitulo 'O livro diz isso [@raji-bases].'
aponta "campo year vazio é fonte sem ano" "raji-bases"
capitulo 'O livro diz isso [@smith-karpinski; @com-date].'
cala "year e date com número têm ano"
capitulo 'O livro diz isso [@cerca].'
cala "ano aproximado, com número, tem ano"
capitulo 'O livro diz isso [@smith-karpinski; @mankani].'
aponta "a segunda chave do colchete também é lida" "consulta: mankani"
capitulo 'Segundo @mankani: a placa é falsa.'
aponta "chave sem colchete, seguida de dois-pontos" "consulta: mankani"
capitulo 'Ver o capítulo [-@sec-mankani] e a @tbl-mankani.'
cala "referência cruzada não é citação"
capitulo '```' 'x [@mankani] de Bruno Kaye. Este livro não consultou Lam.' '```' '' 'Fim.'
cala "bloco de código fica de fora das três buscas"

# Nome de pessoa
capitulo 'Para G. F. Hill, do museu, a de Gwalior era a primeira [@smith-karpinski].'
aponta "nome que não é autor" "01.qmd:1: nome que não é de autor do referencias.bib nem está num aviso ou na frase anterior a ele: G. F. Hill"
capitulo 'Para G. F. Hill, era a primeira [@smith-karpinski]. Este livro não consultou Hill.'
cala "nome que está num aviso"
capitulo 'O artigo é de G. F. Hill [@smith-karpinski]. Este livro não consultou esse artigo.'
cala "nome na frase antes do aviso"
capitulo 'O artigo é de G. F. Hill [@smith-karpinski]. Este livro não consultou Kaye. Este livro não consultou esse artigo.'
cala "nome na frase antes de uma fila de avisos"
capitulo 'Para G. F. Hill, era a primeira [@smith-karpinski]. Para Kaye, não [@smith-karpinski]. Este livro não consultou Kaye.'
aponta "o aviso de um não dispensa o outro nome do parágrafo" "G. F. Hill"
capitulo 'Diz Carlos Reis.' '' 'Há texto [@smith-karpinski]. Este livro não consultou Reisner.'
aponta "o nome no aviso vale por inteiro" "Carlos Reis"
capitulo 'Diz Chen Liang Zuo.' '' 'Há texto [@smith-karpinski]. Este livro não consultou Chen.'
cala "basta uma palavra do nome no aviso"
capitulo 'Diz G. F. Hill.' '' 'Há texto de G. Kaye [@smith-karpinski]. Este livro não consultou Kaye.'
aponta "a inicial em comum não basta" "G. F. Hill"
capitulo 'Para G. F. Hill, era a primeira [@smith-karpinski]. Hill disse isso.' '' 'De novo, George Hill.'
aponta "cada sobrenome sai uma vez" "01.qmd:1: nome"
capitulo 'Louis Karpinski e João Silva dizem. Wissam Raji também.' 'É da The Indian Analyst.'
cala "autor, editor e organização do .bib"
capitulo 'Ana Comentada escreveu.'
aponta "autor dentro de @comment não conta" "Ana Comentada"
capitulo 'Diz Bia Linha.'
aponta "autor em linha comentada com % não conta" "Bia Linha"
capitulo 'Para Léon Brunschvicg, é assim.'
aponta "acento no meio do nome" "Léon Brunschvicg"
capitulo 'Para Émile Ávila, é assim.'
aponta "nome com inicial acentuada" "Émile Ávila"
capitulo 'Como Karpinski diz. Para Hill, vale. O Japão também. Vem de 50 a.C. Conheciam os sinais. A letra L. Com ela, 50.'
cala "nome de uma palavra só, artigo, a.C. e inicial antes de frase"
capitulo '# Com Bruno Kaye' '' '| Bruno Kaye | 1 |' '' ': Tabela de Bruno Kaye' '' '![De Bruno Kaye](a.png)' '' \
  'Em *Bruno Kaye*, `Bruno Kaye`, $Bruno Kaye$ e https://x.org/Bruno Kaye.' '' '::: {title="Bruno Kaye"}' ':::'
cala "título, tabela, legenda, itálico, código, fórmula e endereço"
capitulo 'O .NET Framework é uma plataforma, com os pontos A. B. marcados [ver Bruno Kaye, @smith-karpinski].'
cala "nome começado por ponto, só iniciais e texto dentro da citação"
capitulo 'O **Bruno Kaye** é citado.'
aponta "nome em negrito conta" "Bruno Kaye"
capitulo 'Nos Estados Unidos, Bruno Kaye e Carlos Reis falam.'
printf '# Nota Solta\n\nEstados Unidos  \nKaye\n' >"$tmp/nomes.txt"
rodar "$tmp/nomes.txt"
verificar "lista dispensa pelo nome inteiro e pelo sobrenome" 1 "$(printf '%s\n' "$saida" | grep -c .)"
verificar "o que não está na lista continua a sair" 1 "$(printf '%s\n' "$saida" | grep -c 'Carlos Reis')"
capitulo 'Diz Ana Solta.'
printf '# Solta\n#Solta\n' >"$tmp/nomes.txt"; rodar "$tmp/nomes.txt"
verificar "comentário da lista não dispensa" 1 "$(printf '%s\n' "$saida" | grep -c 'Ana Solta')"

: >"$tmp/cap/01.qmd"
n=0
for palavra in O A Os As Um Uma Para De 'Do' Da Dos Das Em No Na Nos Nas Ao Por Com Sem Segundo Como Quando Se E Mas Já Foi Quem Este Esta Esse Essa Também Depois Antes Entre Até Só Que Cada; do # um sobrenome para cada palavra, porque cada um só sai uma vez
  n=$((n + 1))
  printf '%s Hill%s disse.\n\n' "$palavra" "$(printf '%s' "$n" | tr '0-9' 'a-j')" >>"$tmp/cap/01.qmd"
done
cala "palavra comum no começo da frase não é nome"
capitulo '“Louis Karpinski” e “Editora Norte” dizem, por US$ 5 o volume.'
cala "aspas curvas não entram no nome, e o ponto do .bib também não"
capitulo 'Custou US$ 5 a Bruno Kaye e US$ 6 a outro.'
aponta "o cifrão de preço não abre fórmula" "Bruno Kaye"
capitulo 'Custou R$ 5 a Bruno Kaye e R$ 6 a outro.'
aponta "o cifrão do real também não" "Bruno Kaye"
capitulo 'Para Leonardo da Vinci, G.F. Hill e J. O'"'"'Connor, vale.'
cala "limites declarados: partícula, iniciais coladas e apóstrofo"
capitulo '---' 'author: Bruno Kaye' '---' '' 'Fim. <!-- Bruno Kaye -->' '' '<!--' 'Diz Bruno Kaye [@mankani].' '-->' '' '  ```' '  Bruno Kaye' '  ```' '' 'Nada.'
cala "cabeçalho YAML, comentário HTML e bloco recuado ficam de fora"
capitulo '---' 'title: a' '---' '<!-- a' 'b -->' '' 'Diz Bruno Kaye.'
aponta "o texto depois do cabeçalho e do comentário é lido" "01.qmd:7: nome"
capitulo 'Diz <!-- nota --> Bruno Kaye.'
aponta "o texto ao lado do comentário é lido" "Bruno Kaye"
capitulo 'Há texto.' '---' 'Diz Bruno Kaye.'
aponta "a linha --- fora do começo não abre cabeçalho" "Bruno Kaye"
capitulo 'Diz Ana Cadeia e diz Bia Preambular.'
rodar; verificar "autor dentro de @string e de @preamble não conta" 2 "$(printf '%s\n' "$saida" | grep -c 'nome que')"
capitulo 'Diz Ana Solta.'
printf 'Ana Solta\r\n' >"$tmp/nomes.txt"; rodar "$tmp/nomes.txt"
verificar "lista com fim de linha do Windows" "0:" "$status:$saida"

# Comentário HTML e cabeçalho: só o que é deles fica de fora
capitulo 'O comentário começa com `<!--` no HTML.' '' 'Diz Bruno Kaye.'
aponta "a marca de comentário entre crases não abre comentário" "01.qmd:3: nome"
capitulo '```html' '<!--' '```' 'Diz Bruno Kaye.'
aponta "a marca de comentário num bloco de código também não" "01.qmd:4: nome"
capitulo 'Nada. <!-- nota' '```' '-->' 'Diz Bruno Kaye.'
aponta "a cerca de código dentro do comentário não abre bloco" "01.qmd:4: nome"
capitulo 'Diz Bruno Kaye. <!-- nota' 'Ana Solta --> Nada.'
aponta "o texto antes do comentário é lido" "Bruno Kaye"
capitulo 'Nada. <!-- Ana Solta' '--> Diz Bruno Kaye.'
aponta "o texto depois do comentário é lido" "Bruno Kaye"
capitulo '<!-- a -> Ana Solta --> Diz Bruno Kaye.'
aponta "a seta não fecha o comentário" "Bruno Kaye"
capitulo 'Nada. <!-- Ana Solta --> Nada. <!-- Bia Solta --> Nada.'
cala "dois comentários na mesma linha"
for fecho in '---' '--- ' '...' '... '; do
  capitulo '---' 'author: Ana Solta' "$fecho" 'Diz Bruno Kaye.'
  aponta "cabeçalho fechado com '$fecho'" "01.qmd:4: nome"
done
printf -- '---\r\nauthor: Ana Solta\r\n---\r\nDiz Bruno Kaye.\n' >"$tmp/cap/01.qmd"
aponta "cabeçalho com fim de linha do Windows" "01.qmd:4: nome"
capitulo '---	' 'author: Ana Solta' '---	' 'Diz Bruno Kaye.'
aponta "cabeçalho com tabulação no fim" "01.qmd:4: nome"
capitulo '	```' '	Ana Solta' '	```' 'Nada.'
cala "bloco de código recuado com tabulação"

capitulo '<!-- nota -->Bruno Kaye escreve.'
aponta "o texto colado ao fim do comentário é lido" "Bruno Kaye"

# Frase, item de lista e espaços
capitulo 'Segundo as placas [@smith-karpinski], é de 50 d.C. Este livro não consultou Kaye.'
cala "d.C. fecha a frase quando vem maiúscula"
capitulo 'As placas [@smith-karpinski] são do séc. XI e do séc. XII. Este livro não consultou Kaye.'
cala "dois séc. na mesma frase"
for marca in '-' '*' '+' '1.' '12)' '  -'; do
  capitulo "$marca Há texto [@smith-karpinski]." "$marca Este livro não consultou Kaye."
  aponta "cada item de lista é um parágrafo ($marca)" "01.qmd:2: aviso sem chave"
done
capitulo 'Há texto [@smith-karpinski], e' '*Nome* de obra. Este livro não consultou Kaye.'
cala "itálico no começo da linha não é item de lista"
capitulo 'Há texto. Este livro' '  não consultou Kaye.'
aponta "aviso quebrado numa linha recuada" "aviso sem chave"
for sinal in '.' '!' '?'; do
  capitulo "Este livro não consultou Kaye$sinal"
  rodar; verificar "o sinal $sinal do fim sai do achado" "01.qmd:1: aviso sem chave na frase anterior: livro não consultou Kaye [aviso]" "$saida"
done

# Data na mesma frase de um aviso
for negado in 'não consultou' 'não o consultou' 'não a consultou' 'não os consultou' 'não as consultou'; do
  capitulo "As placas [@mankani]. O autor $negado, e a cópia foi consultada em dezembro de 2026."
  cala "a data vale na frase que também diz $negado"
  capitulo "As placas [@mankani]. O autor $negado em dezembro de 2026."
  aponta "$negado, sozinho, não traz a data" "fonte sem ano"
done
capitulo 'As placas [@mankani]. Foi lido em dezembro de 2026.'
aponta "limite declarado: a data sem a palavra da consulta" "fonte sem ano"

# Fórmula e preço
capitulo 'Com o raio $R$, Bruno Kaye mediu $x$.'
aponta "a fórmula terminada em R não é preço" "Bruno Kaye"
capitulo 'Com $PQR$ 5 vezes, Bruno Kaye mediu $x$.'
aponta "nem a terminada em outras letras e R, com número depois" "Bruno Kaye"
capitulo 'Custou (US$5) a Bruno Kaye e (R$5) a outro.'
aponta "preço entre parênteses e sem espaço" "Bruno Kaye"
capitulo 'US$ 5 foi a Bruno Kaye, com $x$.'
aponta "preço no começo da linha" "Bruno Kaye"

capitulo 'Com $P R$, Bruno Kaye mediu $x$.'
aponta "fórmula com espaço antes do R, sem número depois" "Bruno Kaye"

# A palavra que abre a frase não é do nome
capitulo 'Escreve George Hill.' '' 'Escreve Kaye o oposto [@smith-karpinski]. Este livro não consultou Kaye.'
aponta "a palavra que abre a frase não dispensa o nome" "George Hill"
capitulo 'Escreve George Hill.' '' '"Escreve Kaye o oposto" [@smith-karpinski]. Este livro não consultou Kaye.'
aponta "o mesmo, com aspas antes" "George Hill"
capitulo 'Diz Chen Liang.' '' 'Liang escreve o oposto [@smith-karpinski]. Este livro não consultou esse artigo.'
cala "o sobrenome que abre a frase dispensa"

# Resumo da execução
resumo=$tmp/resumo.md
printf 'antes\n' >"$resumo"
capitulo 'Diz Ana Solta.'
(GITHUB_STEP_SUMMARY=$resumo; export GITHUB_STEP_SUMMARY; sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/refs.bib" >/dev/null)
verificar "resumo: mantém o que já havia" 1 "$(grep -c '^antes$' "$resumo")"
verificar "resumo: título" 1 "$(grep -c '^### Avisos ao leitor a conferir (não reprovam)$' "$resumo")"
verificar "resumo: um item por achado" 1 "$(grep -c '^- 01.qmd:1: nome .*Ana Solta$' "$resumo")"
capitulo 'Nada a dizer.'; : >"$resumo"
(GITHUB_STEP_SUMMARY=$resumo; export GITHUB_STEP_SUMMARY; sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/refs.bib" >/dev/null)
verificar "resumo: nada sem achado" 0 "$(grep -c . "$resumo")"
capitulo 'Diz Ana Solta.'
(GITHUB_STEP_SUMMARY=$tmp/nao/existe; export GITHUB_STEP_SUMMARY; sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/refs.bib" >/dev/null 2>"$tmp/erro"); verificar "resumo que não abre não reprova" 0 "$?"
verificar "resumo que não abre: diz" 1 "$(grep -cx 'não consegui escrever no resumo da execução' "$tmp/erro")"

# Falha de leitura
erro() { # descrição, mensagem, argumentos do script
  descricao=$1; mensagem=$2; shift 2
  saida=$(sh "$script" "$@" 2>&1); status=$?
  verificar "$descricao: 2" 2 "$status"
  verificar "$descricao: diz o que não leu" 1 "$(printf '%s\n' "$saida" | grep -cxF "$mensagem")"
}
erro "sem bibliografia" "bibliografia não encontrada: $tmp/nao-existe.bib" "$tmp/cap" "$tmp/vazio.txt" "$tmp/nao-existe.bib"
mkdir "$tmp/sem-qmd"
erro "pasta sem .qmd" "nenhum arquivo .qmd encontrado" "$tmp/sem-qmd" "$tmp/vazio.txt" "$tmp/refs.bib"
if [ "$(id -u)" -ne 0 ]; then
  cp "$tmp/vazio.txt" "$tmp/fechado.txt"; chmod 000 "$tmp/cap/01.qmd" "$tmp/fechado.txt"
  erro "capítulo que não abre" "não consegui ler $tmp/cap/01.qmd" "$tmp/cap" "$tmp/vazio.txt" "$tmp/refs.bib"
  erro "lista que não abre" "não consegui ler $tmp/fechado.txt" "$tmp/sem-qmd" "$tmp/fechado.txt" "$tmp/refs.bib"
  chmod 644 "$tmp/cap/01.qmd"
fi

# O arquivo temporário é apagado
mkdir "$tmp/tmpdir"; capitulo 'Diz Ana Solta.'
TMPDIR=$tmp/tmpdir sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/refs.bib" >/dev/null
verificar "não deixa arquivo temporário" 0 "$(find "$tmp/tmpdir" -type f | grep -c .)"

# Sem argumento, na raiz do livro: capítulos e prefácio, com a lista do livro; os apêndices ficam de fora
raiz=$tmp/livro
mkdir -p "$raiz/codigos-fontes/capitulos" "$raiz/codigos-fontes/apendices" "$raiz/codigos-fontes/scripts"
cp "$tmp/refs.bib" "$raiz/codigos-fontes/referencias.bib"
printf 'Diz Ana Solta.\n' >"$raiz/codigos-fontes/capitulos/01.qmd"
printf 'Diz Bia Preta.\n' >"$raiz/codigos-fontes/index.qmd"
printf 'Diz Caio Branco.\n' >"$raiz/codigos-fontes/apendices/a.qmd"
saida=$(cd "$raiz" && sh "$script" 2>&1); verificar "raiz do livro, sem a lista: não reprova" 0 "$?"
verificar "lê os capítulos e o prefácio, e não os apêndices" "Solta Preta" "$(printf '%s\n' "$saida" | sed 's/ \[aviso\]$//; s/.* //' | paste -sd ' ' -)"
echo 'Ana Solta' >"$raiz/codigos-fontes/scripts/nomes-dispensados.txt"
verificar "usa a lista do livro" 1 "$(cd "$raiz" && sh "$script" | grep -c .)"
rm "$raiz/codigos-fontes/index.qmd"
(cd "$raiz" && sh "$script" >"$tmp/erro" 2>&1); verificar "sem o prefácio: 2" 2 "$?"
verificar "sem o prefácio: diz" 1 "$(grep -cx 'prefácio não encontrado em codigos-fontes/' "$tmp/erro")"

[ "$falhas" -eq 0 ] || { printf '%s verificação(ões) falharam\n' "$falhas"; exit 1; }
echo "conferir-avisos: todas as verificações passaram"
