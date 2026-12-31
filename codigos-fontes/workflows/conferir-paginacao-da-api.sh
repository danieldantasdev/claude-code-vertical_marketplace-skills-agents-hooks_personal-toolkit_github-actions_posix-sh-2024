#!/bin/sh
# Avisa da consulta com gh api a uma lista do GitHub que lê só a primeira página: a API entrega 30 itens por vez (100
# com per_page=100), e o que vem depois some sem aviso (foi o que fez o milestone-conferir não achar a milestone 101).
# Lê scripts e textos com comandos (skills, agentes, workflows). É lista o endereço que termina num dos nomes de
# "listas", abaixo. Passa a consulta com --paginate, a que grava (-X ou --method que não seja GET, --input ou campo com
# -f ou -F) e a que pede um item só de propósito, com per_page=1. O comando vai até o "|", ";", "&", ")" ou crase fora
# de aspas: opção de outro comando não vale por ele.
# O que ela não vê: lista cujo nome não está em "listas", endereço que vem inteiro de uma variável ou de uma função,
# opção do gh api que recebe valor e não está em "com_valor", os comandos de lista do gh (gh issue list), que têm o
# --limit, o GraphQL e o endereço sem aspas colado num ">" ou com $(...) que tenha espaço ou outro comando dentro.
# Acusa sem precisar a consulta com a opção escrita depois de um filtro de várias linhas ou com -f per_page=1.
# Saída: 0 sem achado, 1 com algum (uma linha "aviso:" por achado) e 2 para erro de uso ou se não conseguiu ler.
# POSIX sh.
#
# Uso: conferir-paginacao-da-api.sh ARQUIVO...

set -u
export LC_ALL=C # o awk do macOS para em texto com acento quando o terminal está em UTF-8

if [ $# -eq 0 ]; then
  echo "uso: conferir-paginacao-da-api.sh ARQUIVO..." >&2
  exit 2
fi
for arquivo in "$@"; do
  [ -f "$arquivo" ] && [ -r "$arquivo" ] || { echo "erro: não consegui ler $arquivo" >&2; exit 2; }
done

awk '
  BEGIN {
    n = split("artifacts assignees blocked_by blocking branches check-runs check-suites collaborators comments commits deployments environments events fields files forks hooks issues items jobs labels milestones notifications projectsV2 pulls releases repos reviews rulesets runs secrets statuses sub_issues tags teams timeline variables workflows", nomes, " ")
    for (i = 1; i <= n; i++) listas[nomes[i]] = 1
    n = split("-X --method -f --raw-field -F --field --input -H --header -q --jq -t --template --cache --hostname -p --preview", nomes, " ")
    for (i = 1; i <= n; i++) com_valor[nomes[i]] = 1
  }
  # Separa em "palavras" o comando que começa em texto, até o primeiro separador fora de aspas
  function separar(texto,    i, c, aspas, palavra, dentro, total) {
    total = 0; aspas = ""; palavra = ""; dentro = 0
    for (i = 1; i <= length(texto); i++) {
      c = substr(texto, i, 1)
      if (c == "`") break
      if (aspas != "") {
        if (c == aspas) aspas = ""
        else if (c == "\\" && aspas == "\"") { i++; palavra = palavra substr(texto, i, 1) }
        else palavra = palavra c
      } else if (c == "\"" || c == "\047") { aspas = c; dentro = 1 }
      else if (c == " " || c == "\t") { if (dentro) palavras[++total] = palavra; palavra = ""; dentro = 0 }
      else if (c ~ /[|;)]/ || (c == "&" && palavra !~ />$/) || (c == "#" && !dentro)) break
      else { palavra = palavra c; dentro = 1 }
    }
    if (dentro) palavras[++total] = palavra
    return total
  }
  function conferir(texto, linha,    total, i, opcao, valor, endereco, metodo, campo, paginada, nome) {
    while (match(texto, /gh[ \t]+api[ \t]/)) {
      texto = substr(texto, RSTART + RLENGTH)
      total = separar(texto)
      endereco = metodo = ""; campo = paginada = 0
      for (i = 1; i <= total; i++) {
        opcao = palavras[i]
        if (opcao !~ /^-/) { if (endereco == "") endereco = opcao; continue }
        valor = ""
        if (opcao ~ /^--[a-z-]+=/) { valor = opcao; sub(/.*=/, "", valor); sub(/=.*/, "", opcao) }
        else if (opcao ~ /^-[XfF]./) { valor = substr(opcao, 3); sub(/^=/, "", valor); opcao = substr(opcao, 1, 2) }
        else if (opcao in com_valor) valor = palavras[++i]
        if (opcao == "--paginate") paginada = 1
        else if (opcao == "-X" || opcao == "--method") metodo = valor
        else if (opcao == "--input" || opcao == "-f" || opcao == "-F" || opcao == "--field" || opcao == "--raw-field") campo = 1
      }
      if (paginada || (metodo == "" && campo) || (metodo != "" && metodo != "GET")) continue
      if (endereco ~ /[?&]per_page=1(&|$)/) continue
      sub(/\?.*/, "", endereco)
      sub(/\/$/, "", endereco)
      nome = endereco
      sub(/.*\//, "", nome)
      if (nome in listas) {
        printf "aviso: %s:%d: a consulta lê só a primeira página de %s; use --paginate (ou per_page=1, se só o primeiro item interessa)\n", FILENAME, linha, nome
        total_de_avisos++
      }
    }
  }
  FNR == 1 { junto = "" }
  junto == "" && /^[ \t]*#/ { next }
  {
    if (junto == "") inicio = FNR
    if (sub(/\\$/, "")) { junto = junto $0 " "; next }
    conferir(junto $0, inicio)
    junto = ""
  }
  END { exit total_de_avisos > 0 }
' "$@"
