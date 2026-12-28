#!/bin/sh
# Confere a lista das sagas (documentacoes/sagas/): volumes numerados em sequência, situação conhecida,
# repositório em todo volume começado, limite de volumes abertos, contagem do README e fronteiras.
# Toda saga pertence a uma coleção da tabela "Coleções", e todo volume diz o marco: com a fonte, "a conferir"
# ou "sem fonte". Coleção com ano a conferir não pode ter volume aberto.
# Marco com endereço que diz de outro jeito que falta conferir ("a confirmar", por exemplo) passa sem aviso.
# A fronteira cita o número e o tema do volume, "Saga 1, vol. 12 (Compiladores): ...", e os dois precisam
# bater: assim, um volume novo no meio da lista não desloca as fronteiras em silêncio.
# O mesmo vale para a coluna "Onde entra" dos assuntos sem volume próprio.
# Todo .md da pasta, menos o README.md, é um arquivo de saga.
# Status: 0 sem defeito, 1 com algum (um por linha) e 2 se não conseguiu ler a pasta.
# POSIX sh.
#
# Uso: conferir-sagas.sh [PASTA_DO_REPOSITORIO]
set -eu

pasta="${1:-.}/documentacoes/sagas"
[ -r "$pasta/README.md" ] || { echo "conferir-sagas: não foi possível ler $pasta/README.md" >&2; exit 2; }
cd "$pasta"
set --
for arquivo in *.md; do
  [ "$arquivo" = README.md ] || set -- "$@" "./$arquivo"
done
[ $# -gt 0 ] || { echo "conferir-sagas: nenhum arquivo de saga em $pasta" >&2; exit 2; }

defeitos=$(awk -F' *[|] *' '
  function fronteira(celula, tabela,   saga, resto, numero, volume) {
    if (celula !~ /^Saga [0-9]+(, vol\. [0-9]+ \([^)]+\)((, | e )vol\. [0-9]+ \([^)]+\))*)?: ./) {
      print tabela " fora do formato \"Saga N, vol. N (Tema): ...\": " celula
      return
    }
    saga = celula; sub(/^Saga /, "", saga); sub(/[^0-9].*/, "", saga)
    if (!(saga in total)) { print tabela " cita saga que não existe: " saga; return }
    resto = celula
    while (match(resto, /vol\. [0-9]+ \([^)]+\)/)) {
      volume = substr(resto, RSTART + 5, RLENGTH - 5); resto = substr(resto, RSTART + RLENGTH)
      numero = volume; sub(/ .*/, "", numero)
      sub(/^[0-9]+ \(/, "", volume); sub(/\)$/, "", volume)
      if (tema[saga, numero] != volume) print tabela ": o vol. " numero " da saga " saga " não é \"" volume "\""
    }
    if (resto ~ /[Vv]ol(s\.|\.|ume)/) print tabela " cita volume depois dos dois-pontos: " celula
  }
  FNR == 1 { arquivo = FILENAME; sub(/.*\//, "", arquivo); saga = ""; ultimo = 0; secao = "" }
  /^## / { secao = $0 }
  arquivo != "README.md" && /^- \*\*Saga:\*\* [0-9]+$/ { saga = $0; sub(/.* /, "", saga); de[arquivo] = saga; total[saga] = 0; arquivos++ }
  arquivo != "README.md" && $2 ~ /^[0-9]+$/ {
    if (saga == "") { if (!ultimo) print arquivo ": sem a linha \"Saga\" antes da tabela"; ultimo++; next }
    ultimo++; total[saga] = ultimo; tema[saga, $2] = $3
    if ($2 != ultimo) print arquivo ": esperado o volume " ultimo ", veio " $2
    if ($5 !~ /^(Ideia|Aberto|Escrito|Publicado)$/) print arquivo ", vol. " $2 ": situação desconhecida: " $5
    else if ($5 != "Ideia" && $6 == "") print arquivo ", vol. " $2 ": " $5 " sem repositório"
    if ($5 == "Aberto") { abertos++; aberta[saga]++ }
    if ($7 ~ /^a conferir($|;)/) pendentes[saga]++
    else if ($7 ~ /^sem fonte; ./ || ($2 == 1 && $7 == "introdução da saga")) next
    else if ($7 ~ /(^|[^A-Za-z])([Aa]|[Pp]or) conferir|ão conferid/) print arquivo ", vol. " $2 ": o marco diz que falta conferir, mas não começa por \"a conferir\""
    else if ($7 !~ /\]\(https?:/) print arquivo ", vol. " $2 ": marco sem fonte e sem \"a conferir\""
  }
  arquivo != "README.md" { next }
  /^- \*\*Volumes abertos ao mesmo tempo:\*\* no máximo [0-9]+/ { limite = $0; sub(/.*no máximo /, "", limite); limite += 0 }
  secao == "" && $2 ~ /^[0-9]+$/ {
    alvo = $3; sub(/.*\(/, "", alvo); sub(/\).*/, "", alvo); listadas++; numero_da[listadas] = $2; colecao_da[$2] = $5
    if (de[alvo] != $2) print "README: a saga " $2 " aponta para " alvo ", que não é dela"
    else if (total[$2] != $4) print "README: a saga " $2 " diz " $4 " volumes, e a lista tem " total[$2]
  }
  secao == "## Coleções" && $2 ~ /^[0-9]+$/ {
    if ($2 in colecao) print "README: a coleção " $2 " aparece duas vezes"
    else ordem[++colecoes] = $2
    colecao[$2] = $3
    if ($3 == "") print "README: a coleção " $2 " está sem nome"
  }
  secao == "## Fronteiras" && /^\|/ && $2 != "Assunto" && $2 !~ /^-+$/ { fronteira($3, "fronteira"); fronteira($4, "fronteira") }
  arquivo == "README.md" && $0 == "## Assuntos sem volume próprio" { assuntos = 1 }
  secao == "## Assuntos sem volume próprio" && /^\|/ && $2 != "Assunto" && $2 !~ /^-+$/ {
    if ($3 ~ /^Saga [0-9]+, vol\. /) fronteira($3, "assunto sem volume próprio")
    else print "assunto sem volume próprio sem dizer o volume: " $2
  }
  END {
    if (listadas != arquivos) print "README lista " listadas + 0 " sagas, e há " arquivos + 0 " arquivos"
    if (!colecoes) print "README sem a tabela da seção \"Coleções\""
    for (i = 1; colecoes && i <= listadas; i++) {
      saga = numero_da[i]; dona = colecao_da[saga]
      if (dona == "") print "README: a saga " saga " está sem coleção"
      else if (!(dona in colecao)) print "README: a saga " saga " cita coleção que não existe: " dona
      else { sagas_da[dona]++; a_conferir[dona] += pendentes[saga]; abertos_da[dona] += aberta[saga] }
    }
    for (i = 1; i <= colecoes; i++) {
      dona = ordem[i]
      if (!sagas_da[dona]) print "README: a coleção " dona " não tem nenhuma saga"
      if (a_conferir[dona] && abertos_da[dona]) print "a coleção " dona " tem volume aberto e " a_conferir[dona] " com o ano a conferir"
    }
    if (!assuntos) print "README sem a seção \"Assuntos sem volume próprio\""
    if (!limite) print "README sem o limite de volumes abertos"
    else if (abertos > limite) print abertos " volumes abertos, acima do limite de " limite
  }' "$@" ./README.md)
[ -n "$defeitos" ] || exit 0
printf '%s\n' "$defeitos"
exit 1
