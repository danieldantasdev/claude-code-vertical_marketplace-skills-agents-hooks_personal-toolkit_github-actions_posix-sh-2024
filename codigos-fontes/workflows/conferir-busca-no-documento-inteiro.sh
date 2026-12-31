#!/bin/sh
# Reprova o teste que procura uma linha ou frase num arquivo .md inteiro, em vez de só na seção que a deve ter: com ela
# no lugar errado, o teste passaria. É a busca com o grep que recebe o arquivo, e não o trecho recortado por um "|".
# Passa a que prova ausência, porque achar a frase leva a "falha" ou "faltou=". As formas aceitas são:
#   grep ... && falha                       ! grep ... || falha
#   if grep ...; then falha                 if ! grep ...; then ok ...; else falha (na mesma linha)
#   [ -n "$(grep ...)" ] && falha           [ -z "$(grep ...)" ] || falha           e as duas com if
#   [ "$(grep -c ...)" -eq 0 ] || falha     [ "$(grep -c ...)" -ne 0 ] && falha     (ou -gt 0) e as duas com if
#   x=$(grep ...) e, depois, [ -z "$x" ] || falha, [ -n "$x" ] && falha, if [ -n "$x" ]; then falha
#   ou if [ -z "$x" ]; then ok
# LISTA traz as exceções, duas linhas para cada: "busca: " com o comando grep como está no teste e, logo abaixo,
# "motivo: ". A que está na lista só avisa. Cada entrada vale para uma busca, e a que não acha a sua reprova também.
# O arquivo guardado numa variável é procurado nas atribuições, no for e no read de cima; num for, basta um item ser .md.
# Sem descobrir o que ela guarda (um parâmetro, um mktemp), a busca é acusada, e por isso pode ser acusada sem precisar.
# O que ela não vê: a busca feita com awk, sed, case ou git grep, a busca numa pasta (grep -r), o documento inteiro que
# chega por "|" ou por uma variável, o grep com outro nome, entre crases ou chamado por outro comando (egrep, command,
# xargs, find), o recorte largo demais e o arquivo que não é .md. A linha informada é a do começo do comando, quando ele
# ocupa várias.
# Saída: 0 sem achado (ou só avisos), 1 com algum e 2 para erro de uso ou se não conseguiu ler. POSIX sh.
#
# Uso: conferir-busca-no-documento-inteiro.sh LISTA ARQUIVO...

set -u
export LC_ALL=C # o awk do macOS para em texto com acento quando o terminal está em UTF-8

if [ $# -lt 2 ]; then
  echo "uso: conferir-busca-no-documento-inteiro.sh LISTA ARQUIVO..." >&2
  exit 2
fi
for arquivo in "$@"; do
  [ -f "$arquivo" ] && [ -r "$arquivo" ] || { echo "erro: não consegui ler $arquivo" >&2; exit 2; }
done

awk '
  # Separa em palavras, sem as aspas, o comando do começo do texto; "fim" fica na posição do que vem depois dele
  function separar(texto,    i, c, d, aspas, palavra, dentro, tamanho, nivel) {
    split("", palavras); total = 0; aspas = palavra = ""; dentro = nivel = 0; tamanho = length(texto)
    for (i = 1; i <= tamanho; i++) {
      c = substr(texto, i, 1); d = substr(texto, i, 2)
      if (aspas == "\047") { if (c == aspas) aspas = ""; else palavra = palavra c }
      else if (c == "\\") { palavra = palavra substr(texto, ++i, 1); dentro = 1 }
      else if (d == "$(") { nivel++; palavra = palavra d; i++; dentro = 1 }
      else if (nivel > 0) { if (c == ")") nivel--; palavra = palavra c }
      else if (aspas != "") { if (c == aspas) aspas = ""; else palavra = palavra c }
      else if (c == "\"" || c == "\047") { aspas = c; dentro = 1 }
      else if (c == " " || c == "\t") { if (dentro) palavras[++total] = palavra; palavra = ""; dentro = 0 }
      else if (c ~ /[|;)]/ || (c == "&" && palavra !~ />$/)) break
      else { palavra = palavra c; dentro = 1 }
    }
    if (dentro) palavras[++total] = palavra
    fim = i
  }
  # A palavra é um .md, ou uma variável que guarda um ou que não dá para saber o que guarda? Uma variável pode guardar
  # várias palavras, uma por linha: as do for e as das atribuições que só valem às vezes
  function documento(palavra, voltas,    nome, partes, quantas, k) {
    quantas = split(palavra, partes, "\n")
    for (k = 1; k <= quantas; k++) {
      if (partes[k] ~ /\.md/) return 1
      if (partes[k] ~ /\.[a-z]+$/ || partes[k] !~ /\$/) continue
      nome = partes[k]
      sub(/.*\$\{?/, "", nome); sub(/[^A-Za-z0-9_].*/, "", nome)
      if (valores[nome] == "" || voltas == 5 || documento(valores[nome], voltas + 1)) return 1
    }
    return 0
  }
  function reprova(texto) { return texto ~ /^[ \t{]*(falha |faltou=)/ }
  # Achar a frase leva à reprovação?
  function ausencia(antes, depois,    nega, se, resto) {
    se = sub(/^(.*[ \t;])?(if|elif)[ \t]/, "", antes) && antes !~ /[; \t]then[ \t]/
    sub(/[A-Za-z_][A-Za-z0-9_]*=[^ \t$(]*[ \t]+$/, "", antes)
    if (antes ~ /![ \t]*[{(]/ || antes ~ /(^|[^|])\|[ \t]*$/) return 0
    if (match(antes, /\[ (-[nz] )?"\$\([ \t]*$/)) {
      nega = substr(antes, RSTART) ~ /-z/
      if (substr(antes, RSTART) !~ /-[nz]/) {
        if (depois !~ /^\)" -(eq|ne|gt) 0 \]/) return 0
        nega = depois ~ /^\)" -eq/
      } else if (depois !~ /^\)" \]/) return 0
      if (substr(antes, 1, RSTART - 1) ~ /![ \t]*$/) nega = !nega
      sub(/^[^]]*\][ \t]*/, "", depois)
    } else {
      nega = antes ~ /![ \t]*$/
      while (gsub(/\([^()]*\)/, "", antes)) continue
      if (antes ~ /\$\(/ || antes ~ /(^|[ \t])![ \t]+[^ \t;&|][^;&|]*$/) return 0
    }
    if (se) {
      if (depois ~ /^\|[^|]/ || !match(depois, /[; \t]then[ \t]/)) return 0
      resto = " " substr(depois, RSTART + RLENGTH)
      if (!nega) return reprova(resto)
      if (!match(resto, /[; \t](else|elif|if)[ \t]/)) return 0
      return reprova(substr(resto, RSTART + RLENGTH))
    }
    if (depois ~ /^&&/) return !nega && reprova(substr(depois, 3))
    if (depois ~ /^\|\|/) return nega && reprova(substr(depois, 3))
    return 0
  }
  function buscas(texto, linha,    pos, resto, antes, i, p, padrao, achou, faltando, nome) {
    pos = 1
    while (match(substr(texto, pos), /grep[ \t]/)) {
      pos += RSTART - 1
      antes = substr(texto, 1, pos - 1); resto = substr(texto, pos)
      pos += 5
      if (antes !~ /(^|[|;&(){!]|(^|[ \t;])(if|elif|then|else|do|while|until)|[A-Z_]=[^ \t]*)[ \t]*$/) continue
      separar(resto)
      padrao = achou = faltando = 0
      for (i = 2; i <= total; i++) {
        p = palavras[i]
        if (p == "--") { i++; break }
        if (p !~ /^-./) break
        if (p ~ /^--(regexp|file)=/) padrao = 1
        if (p ~ /^-[a-zA-Z]*L/ || p == "--files-without-match") faltando = 1 # lista o arquivo sem a frase
        if (p ~ /^-[a-zA-Z]*[ef]/) padrao = 1
        if (p ~ /^-[a-zA-Z]*[efmABC]$/) i++
      }
      if (!padrao) i++
      for (; i <= total; i++) {
        p = palavras[i]
        if (p ~ /^[0-9]*>/) continue
        if (documento(p, 0)) achou = 1
      }
      if (!achou || !faltando && ausencia(antes, substr(resto, fim))) continue
      n++
      comando[n] = substr(resto, 1, fim - 1); sub(/[ \t]+$/, "", comando[n])
      lugar[n] = anterior ":" linha
      if (!faltando && match(antes, /[A-Za-z0-9_]+="?\$\([ \t]*$/)) {
        nome = substr(antes, RSTART); sub(/=.*/, "", nome); guardada[nome] = n
      }
    }
  }
  # A busca guardada numa variável prova ausência se a variável com texto leva à reprovação
  function achar(texto, parte,    p) { # onde está a parte, se não vem depois de um "!"
    p = index(texto, parte)
    return p && substr(texto, 1, p - 1) !~ /![ \t]*$/ ? p : 0
  }
  function provar(texto,    nome, p, vazia, cheia) {
    for (nome in guardada) {
      vazia = "[ -z \"$" nome "\" ]"; cheia = "[ -n \"$" nome "\" ]"
      if ((p = achar(texto, vazia " || ")) && reprova(substr(texto, p + length(vazia) + 4)) ||
        achar(texto, vazia "; then ok ") ||
        (p = index(texto, "if " cheia "; then ")) && reprova(substr(texto, p + length(cheia) + 10)) ||
        (p = achar(texto, cheia " && ")) && reprova(substr(texto, p + length(cheia) + 4))) {
        provada[guardada[nome]] = 1
      }
    }
  }
  function guardar(texto,    nome, lidas, k, quantas, comeco) {
    sub(/^[ \t]*/, "", texto)
    if (match(texto, /(^|[ ;])read -r /)) {
      comeco = substr(texto, RSTART + RLENGTH); sub(/;.*/, "", comeco)
      quantas = split(comeco, lidas, " ")
      for (k = 1; k <= quantas; k++) valores[lidas[k]] = ""
    }
    if (match(texto, /^for [A-Za-z0-9_]+ in /)) {
      nome = substr(texto, 5, RLENGTH - 8); separar(substr(texto, RLENGTH + 1))
      valores[nome] = ""
      for (k = 1; k <= total; k++) valores[nome] = valores[nome] (k > 1 ? "\n" : "") palavras[k]
    }
    # A atribuição que começa a linha troca o valor; a do meio pode não acontecer, e soma o dela ao que havia
    comeco = 1
    while (match(texto, /(^|[ \t;&|(])[A-Za-z_][A-Za-z0-9_]*=/)) {
      nome = substr(texto, RSTART, RLENGTH - 1); sub(/^[^A-Za-z_]/, "", nome)
      if (RSTART > 1) comeco = 0
      texto = substr(texto, RSTART + RLENGTH); separar(texto)
      if (comeco) { valores[nome] = palavras[1]; delete guardada[nome] }
      else if (!(nome in valores)) valores[nome] = palavras[1]
      else if (valores[nome] != "") valores[nome] = valores[nome] "\n" palavras[1]
      comeco = 0
    }
  }
  function aberto() {
    if (marca == "") return
    printf "erro: %s: não achei o fim do texto <<%s; nada depois dele foi conferido\n", anterior, marca
    ilegivel = 1; marca = ""
  }
  function conferir() {
    if (junto != "") { guardar(junto); buscas(junto, inicio); provar(junto) }
    junto = ""
  }
  function defeito(texto) { print "erro: " texto; defeitos++ }

  FNR == 1 && NR > 1 { conferir(); aberto(); split("", valores); split("", guardada) }
  { anterior = FILENAME }
  FILENAME == ARGV[1] {
    if (/^(#|$)/) next
    if (sub(/^busca: /, "")) { if (sem_motivo) defeito(ARGV[1] ": busca sem motivo: " excecao[e]); excecao[++e] = $0; sem_motivo = 1 }
    else if (sem_motivo && sub(/^motivo: ./, "&")) { motivo[e] = substr($0, 9); sem_motivo = 0 }
    else defeito(ARGV[1] ":" FNR ": linha que não é \"busca: \" nem o \"motivo: \" dela")
    next
  }
  marca != "" { t = $0; sub(/^\t+/, "", t); if (t == marca) marca = ""; next }
  /^[ \t]*#/ { next }
  {
    if (esperando) { if (/^[ \t]*then([ \t]|$)/) junto = junto "; "; else conferir() } # o if com o then na linha de baixo
    if (junto == "") inicio = FNR
    texto = $0
    continua = sub(/\\$/, "", texto) || texto ~ /(&&|\||(^|[ \t;])then)[ \t]*$/
    junto = junto texto " "
    esperando = !continua && junto ~ /^[ \t]*(if|elif)[ \t]/
    if (match($0, /<<-?[ \t]*["\047]?[A-Za-z_][A-Za-z0-9_]*/)) { marca = substr($0, RSTART, RLENGTH); gsub(/[^A-Za-z0-9_]/, "", marca) }
    if (!continua && !esperando) conferir()
  }
  END {
    conferir(); aberto()
    if (sem_motivo) defeito(ARGV[1] ": busca sem motivo: " excecao[e])
    for (i = 1; i <= n; i++) {
      if (provada[i]) continue
      for (k = 1; k <= e; k++) if (!usada[k] && excecao[k] == comando[i]) break
      if (k <= e) { usada[k] = 1; printf "aviso: %s: busca no documento inteiro, na lista de exceções: %s\n", lugar[i], motivo[k] }
      else defeito(lugar[i] ": a busca olha o documento inteiro; recorte a seção antes do grep ou ponha a busca em " ARGV[1] ", com o motivo (se ela prova ausência, use uma das formas do cabeçalho do script): " comando[i])
    }
    for (k = 1; k <= e; k++) if (!usada[k]) defeito(ARGV[1] ": exceção sem busca igual no teste; tire-a da lista: " excecao[k])
    exit ilegivel ? 2 : defeitos > 0
  }
' "$@"
