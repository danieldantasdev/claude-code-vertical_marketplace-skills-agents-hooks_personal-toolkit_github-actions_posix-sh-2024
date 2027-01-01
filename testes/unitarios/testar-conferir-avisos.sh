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
capitulo 'Há texto. Este livro não o consultou.'
aponta "não o consultou também é aviso" "livro não o consultou"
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
aponta "nome que não é autor" "01.qmd:1: nome que não é de autor do referencias.bib nem está num aviso: G. F. Hill"
capitulo 'Para G. F. Hill, era a primeira [@smith-karpinski]. Este livro não consultou Hill.'
cala "nome que está num aviso"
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
(GITHUB_STEP_SUMMARY=$tmp/nao/existe; export GITHUB_STEP_SUMMARY; sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/refs.bib" >/dev/null 2>&1); verificar "resumo que não abre não reprova" 0 "$?"

# Falha de leitura
verificar "sem bibliografia: diz qual falta" 1 "$(sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/nao-existe.bib" 2>&1 | grep -c "^bibliografia não encontrada: $tmp/nao-existe.bib$")"
if [ "$(id -u)" -ne 0 ]; then
  chmod 000 "$tmp/cap/01.qmd"
  sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/refs.bib" >/dev/null 2>&1; verificar "capítulo que não abre: 2" 2 "$?"
  chmod 644 "$tmp/cap/01.qmd"
fi
sh "$script" "$tmp/cap" "$tmp/vazio.txt" "$tmp/nao-existe.bib" >/dev/null 2>&1; verificar "sem bibliografia: 2" 2 "$?"
mkdir "$tmp/sem-qmd"
sh "$script" "$tmp/sem-qmd" "$tmp/vazio.txt" "$tmp/refs.bib" >/dev/null 2>&1; verificar "pasta sem .qmd: 2" 2 "$?"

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
(cd "$raiz" && sh "$script" >/dev/null 2>&1); verificar "sem o prefácio: 2" 2 "$?"

[ "$falhas" -eq 0 ] || { printf '%s verificação(ões) falharam\n' "$falhas"; exit 1; }
echo "conferir-avisos: todas as verificações passaram"
