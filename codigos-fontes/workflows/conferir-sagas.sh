#!/bin/sh
# Confere a lista das sagas (documentacoes/livros/): volumes numerados em sequência, situação conhecida,
# repositório em todo volume começado, limite de volumes abertos, contagens dos README e fronteiras.
# Cada coleção é uma pasta, colecoes/NN-nome/, com um README.md e um arquivo por saga: todo .md dela, menos o
# README.md, é um arquivo de saga. O README geral e o da coleção repetem o nome e a contagem de cada saga, e os
# dois precisam bater com os arquivos.
# No README geral, a coluna "Na capa" é a posição da saga na coleção, contada a partir do 1.
# A linha "Ao todo" do README geral traz quantas coleções, sagas e volumes há nos arquivos.
# O nome da pasta só é conferido pelo número, e a numeração das sagas pode ter falhas: os dois passam sem aviso.
# Todo volume diz o marco: com a fonte, "a conferir" ou "sem fonte". Coleção com ano a conferir não pode ter
# volume aberto.
# Marco com endereço que diz de outro jeito que falta conferir ("a confirmar", por exemplo) passa sem aviso.
# A fronteira cita o número e o tema do volume, "Saga 1, vol. 12 (Compiladores): ...", e os dois precisam
# bater: assim, um volume novo no meio da lista não desloca as fronteiras em silêncio.
# O mesmo vale para a coluna "Onde entra" dos assuntos sem volume próprio.
# Status: 0 sem defeito, 1 com algum (um por linha) e 2 se não conseguiu ler a pasta.
# POSIX sh.
#
# Uso: conferir-sagas.sh [PASTA_DO_REPOSITORIO]
set -eu

pasta="${1:-.}/documentacoes/livros"
[ -r "$pasta/README.md" ] || { echo "conferir-sagas: não foi possível ler $pasta/README.md" >&2; exit 2; }
cd "$pasta"
set --
for arquivo in colecoes/*/*.md; do
  case "$arquivo" in */README.md) ;; *) [ ! -r "$arquivo" ] || set -- "$@" "$arquivo" ;; esac
done
[ $# -gt 0 ] || { echo "conferir-sagas: nenhum arquivo de saga em $pasta/colecoes" >&2; exit 2; }
for arquivo in colecoes/*/README.md; do
  [ ! -r "$arquivo" ] || set -- "$@" "$arquivo"
done
perdidos=$(find . -name '*.md' ! -path ./README.md ! -path './colecoes/*/*.md' | sed 's|^\./||; s|$|: fora da pasta de uma coleção|')
fundos=$(find . -path './colecoes/*/*/*.md' | sed 's|^\./||; s|$|: fora da pasta de uma coleção|')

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
  function listada(base, saga, celula, volumes,   alvo, rotulo) {
    if (vista[caminho, saga]++) print caminho ": a saga " saga " aparece duas vezes"
    alvo = celula; sub(/.*\(/, "", alvo); sub(/\).*/, "", alvo); alvo = base alvo
    rotulo = celula; sub(/^\[/, "", rotulo); sub(/\]\(.*/, "", rotulo)
    if (de[alvo] != saga) { print caminho ": a saga " saga " aponta para " alvo ", que não é dela"; return }
    if (nome[alvo] != rotulo) print caminho ": a saga " saga " se chama \"" nome[alvo] "\", e não \"" rotulo "\""
    if (total[saga] != volumes) print caminho ": a saga " saga " diz " volumes " volumes, e a lista tem " total[saga]
  }
  function contado(n, um, varios,   texto) {
    texto = n; if (n > 999) texto = int(n / 1000) "." sprintf("%03d", n % 1000)
    return texto " " (n == 1 ? um : varios)
  }
  FNR == 1 {
    caminho = FILENAME; partes = split(caminho, parte, "/"); geral = partes == 1
    indice = !geral && parte[partes] == "README.md"; saga = ""; ultimo = 0; secao = ""
    numero = parte[2]; sub(/-.*/, "", numero); numero += 0
    if (!geral) {
      if ((numero in pasta) && pasta[numero] != parte[2]) print "a coleção " numero " tem duas pastas: " pasta[numero] " e " parte[2]
      pasta[numero] = parte[2]
    }
  }
  /^## / { secao = $0 }

  !geral && !indice && /^# / { nome[caminho] = substr($0, 3) }
  !geral && !indice && /^- \*\*Saga:\*\* [0-9]+$/ {
    saga = $0; sub(/.* /, "", saga); de[caminho] = saga; total[saga] = 0; arquivos++
    pasta_da[saga] = numero; sagas_da[numero]++
  }
  !geral && !indice && $2 ~ /^[0-9]+$/ {
    ultimo++; total[saga] = ultimo; tema[saga, $2] = $3; volumes_da[numero]++
    if ($2 != ultimo) print caminho ": esperado o volume " ultimo ", veio " $2
    if ($5 !~ /^(Ideia|Aberto|Escrito|Publicado)$/) print caminho ", vol. " $2 ": situação desconhecida: " $5
    else if ($5 != "Ideia" && $6 == "") print caminho ", vol. " $2 ": " $5 " sem repositório"
    if ($5 == "Aberto") { abertos++; abertos_da[numero]++ }
    if ($7 ~ /^a conferir($|;)/) { pendentes[saga]++; a_conferir[numero]++ }
    else if ($7 ~ /^sem fonte; ./ || ($2 == 1 && $7 == "introdução da saga")) next
    else if ($7 ~ /(^|[^A-Za-z])([Aa]|[Pp]or) conferir|ão conferid/) print caminho ", vol. " $2 ": o marco diz que falta conferir, mas não começa por \"a conferir\""
    else if ($7 !~ /\]\(https?:/) print caminho ", vol. " $2 ": marco sem fonte e sem \"a conferir\""
  }

  indice && /^# Coleção [0-9]+ · ./ {
    titulo[numero] = $0; sub(/^# Coleção /, "", titulo[numero])
    if (titulo[numero] + 0 != numero) print caminho ": o título diz a coleção " titulo[numero] + 0
  }
  indice && $2 ~ /^[0-9]+$/ {
    base = caminho; sub(/README\.md$/, "", base); na_pagina[numero]++
    listada(base, $2, $3, $4)
    if (pendentes[$2] + 0 != $5) print caminho ": a saga " $2 " diz " $5 " anos a conferir, e a lista tem " pendentes[$2] + 0
  }

  !geral { next }
  /^- \*\*Volumes abertos ao mesmo tempo:\*\* no máximo [0-9]+/ { limite = $0; sub(/.*no máximo /, "", limite); limite += 0 }
  /^\*\*Ao todo:\*\*/ { ao_todo = ao_todo $0 }
  /^<details>$/ { blocos++ }
  /^<\/details>$/ { fechados++; dona = "" }
  secao == "## Coleções" && /^<summary>/ {
    if ($0 !~ /^<summary><strong>Coleção [0-9]+ · [^<]+<\/strong> \([0-9]+ sagas?, [0-9]+ volumes\)<\/summary>$/) { print "README: coleção fora do formato: " $0; next }
    texto = $0; sub(/^<summary><strong>Coleção /, "", texto); dona = texto + 0
    if (dona in colecao) print "README: a coleção " dona " aparece duas vezes"
    else ordem[++colecoes] = dona
    contagem = texto; sub(/.*<\/strong> \(/, "", contagem); diz_sagas[dona] = contagem + 0
    sub(/^[0-9]+ sagas?, /, "", contagem); diz_volumes[dona] = contagem + 0
    sub(/<\/strong>.*/, "", texto); colecao[dona] = texto
  }
  /^\[README da coleção\]\(/ { alvo_da[dona] = $0; sub(/^[^(]*\(/, "", alvo_da[dona]); sub(/\).*/, "", alvo_da[dona]) }
  secao == "## Coleções" && $2 ~ /^[0-9]+$/ {
    listadas++
    if (dona == "") print "README: a saga " $2 " está fora do bloco de uma coleção"
    else if (($2 in pasta_da) && pasta_da[$2] != dona) print "README: a saga " $2 " está na coleção " dona ", e o arquivo, na pasta da coleção " pasta_da[$2]
    listada("", $2, $3, $4)
    if ($5 != ++na_capa[dona]) print "README: a saga " $2 " diz " ($5 == "" ? "nada" : $5) " na coluna \"Na capa\", e é a " na_capa[dona] "ª da coleção"
  }
  secao == "## Fronteiras" && /^\|/ && $2 != "Assunto" && $2 !~ /^-+$/ { fronteira($3, "fronteira"); fronteira($4, "fronteira") }
  $0 == "## Assuntos sem volume próprio" { assuntos = 1 }
  secao == "## Assuntos sem volume próprio" && /^\|/ && $2 != "Assunto" && $2 !~ /^-+$/ {
    if ($3 ~ /^Saga [0-9]+, vol\. /) fronteira($3, "assunto sem volume próprio")
    else print "assunto sem volume próprio sem dizer o volume: " $2
  }
  END {
    if (listadas != arquivos) print "README lista " listadas + 0 " sagas, e há " arquivos + 0 " arquivos"
    if (!colecoes) print "README sem nenhuma coleção na seção \"Coleções\""
    if (blocos != fechados || blocos != colecoes) print "README: " colecoes + 0 " coleções, com " blocos + 0 " blocos abertos e " fechados + 0 " fechados"
    for (i = 1; i <= colecoes; i++) {
      dona = ordem[i]
      if (!(dona in sagas_da)) { print "README: a coleção " dona " não tem nenhuma saga"; continue }
      if (diz_sagas[dona] != sagas_da[dona]) print "README: a coleção " dona " diz " diz_sagas[dona] " sagas, e a pasta tem " sagas_da[dona]
      if (diz_volumes[dona] != volumes_da[dona]) print "README: a coleção " dona " diz " diz_volumes[dona] " volumes, e a pasta tem " volumes_da[dona]
      if (alvo_da[dona] != "colecoes/" pasta[dona] "/README.md") print "README: a coleção " dona " não aponta para o README da pasta dela"
      if (titulo[dona] != "" && titulo[dona] != colecao[dona]) print "README: a coleção \"" colecao[dona] "\" se chama \"" titulo[dona] "\" na pasta dela"
    }
    for (i = 1; i < ARGC; i++) if (ARGV[i] !~ /README\.md$/ && de[ARGV[i]] == "") print ARGV[i] ": sem a linha \"Saga\" antes da tabela"
    for (dona in sagas_da) {
      if (colecoes && !(dona in colecao)) print "README: falta a coleção " dona
      if (titulo[dona] == "") print "a coleção " dona " está sem o README.md com o título \"Coleção N · Nome\""
      else if (na_pagina[dona] != sagas_da[dona]) print "o README da coleção " dona " lista " na_pagina[dona] + 0 " sagas, e a pasta tem " sagas_da[dona]
      if (a_conferir[dona] && abertos_da[dona]) print "a coleção " dona " tem volume aberto e " a_conferir[dona] " com o ano a conferir"
    }
    for (dona in sagas_da) { pastas++; volumes += volumes_da[dona] }
    certo = "**Ao todo:** " contado(pastas, "coleção", "coleções") ", " contado(arquivos, "saga", "sagas") " e " contado(volumes, "volume", "volumes") "."
    if (ao_todo != certo) print "README: a linha \"Ao todo\" devia ser \"" certo "\", e é \"" ao_todo "\""
    if (!assuntos) print "README sem a seção \"Assuntos sem volume próprio\""
    if (!limite) print "README sem o limite de volumes abertos"
    else if (abertos > limite) print abertos " volumes abertos, acima do limite de " limite
  }' "$@" README.md)
defeitos=$(printf '%s\n' "$perdidos" "$fundos" "$defeitos" | sed '/^$/d')
[ -n "$defeitos" ] || exit 0
printf '%s\n' "$defeitos"
exit 1
