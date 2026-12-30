#!/bin/sh
# Confere que o projeto criado pela skill github-criar-repositorio mudou o que devia: nenhum
# marcador "(preencher" esquecido em CLAUDE.md, PADROES.md e README.md, nenhum "(definir"
# esquecido no ROADMAP.md (os quatro arquivos são obrigatórios), nenhum "(preencher" nos
# .qmd que ficam direto em codigos-fontes/ (num livro, o prefácio, por exemplo), a raiz só com codigos-fontes/,
# documentacoes/, testes/, arquivos .md, licença e dotfiles, e o índice de diagramas sem linha
# sem data (a regra 8 de arquitetura confere o resto dos diagramas).
# POSIX sh.
#
# Uso: conferir-estrutura-do-projeto.sh [--aviso] [raiz-do-projeto]   (padrão: a pasta atual)
#   --aviso  os achados saem como aviso e o comando termina com 0 (padrão: erro, termina com 1)
# Sai com 0 sem achado, com 1 com achado e com 2 em erro de uso ou ferramenta que falha (com --aviso,
# o achado sai com 0, mas o erro de uso e a ferramenta que falha continuam saindo com 2).
# A regra 8 vem do repositório central, ao lado deste script (../testes-de-livro/): o script roda a partir
# de um checkout do central, e não de uma cópia no projeto. Num projeto com git, a regra só vê os
# arquivos rastreados: rode depois do git add (o checkout do CI já é todo rastreado).
# REGRA_DIAGRAMAS troca o script da regra 8 (para o teste).

set -u

aqui=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd) || exit 2
regra=${REGRA_DIAGRAMAS:-$aqui/../testes-de-livro/regra-08-diagramas.sh}

erro() { printf 'erro: %s\n' "$1" >&2; exit 2; }
nivel=error
if [ "${1-}" = --aviso ]; then nivel=warning; shift; fi
achou=0
achado() { printf '::%s::%s\n' "$nivel" "$1"; achou=1; }

[ $# -le 1 ] || erro "uso: conferir-estrutura-do-projeto.sh [--aviso] [raiz-do-projeto]"
raiz=${1-.}
[ -n "$raiz" ] || erro "a raiz do projeto está vazia"
raiz=$(CDPATH='' cd -- "$raiz" 2>/dev/null && pwd) || erro "raiz inválida: $1"

# 1. marcador esquecido: "(preencher" em CLAUDE.md, PADROES.md, README.md e codigos-fontes/*.qmd; "(definir" no ROADMAP.md
set -- CLAUDE.md:preencher PADROES.md:preencher README.md:preencher ROADMAP.md:definir
for pagina in "$raiz"/codigos-fontes/*.qmd; do
  [ -f "$pagina" ] || continue
  set -- "$@" "codigos-fontes/${pagina##*/}:preencher"
done
for par in "$@"; do
  arquivo=${par%%:*} marcador=${par#*:}
  if [ ! -f "$raiz/$arquivo" ]; then achado "$arquivo: o arquivo não existe na raiz"; continue; fi
  saida=$(grep -nF "($marcador" "$raiz/$arquivo" 2>&1); estado=$?
  case $estado in
    0)
      while IFS= read -r linha; do
        achado "$arquivo:${linha%%:*}: marcador ($marcador esquecido"
      done <<FIM
$saida
FIM
      ;;
    1) ;;
    *) erro "o grep falhou ao ler $arquivo" ;;
  esac
done

# 2. raiz fora do padrão
entradas=$(ls -A "$raiz") || erro "não consegui listar $raiz"
while IFS= read -r nome; do
  [ -n "$nome" ] || continue
  case $nome in
    codigos-fontes | documentacoes | testes | LICENSE* | LICENCA* | COPYING* | .*) ;;
    *.md) [ -d "$raiz/$nome" ] && achado "raiz fora do padrão: $nome é uma pasta, e só arquivos .md ficam na raiz" ;;
    *) achado "raiz fora do padrão: $nome (só codigos-fontes/, documentacoes/, testes/, .md, licença e dotfiles)" ;;
  esac
done <<FIM
$entradas
FIM

# 3. índice de diagramas com linha sem data, e o resto da regra 8
if [ -d "$raiz/documentacoes/diagramas" ]; then
  indice=$raiz/documentacoes/diagramas/README.md
  if [ -f "$indice" ]; then
    saida=$(awk '/\]\([a-z-]+\/[A-Za-z0-9._-]+\.md\)/ && !/[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9][ \t]*\|[ \t]*$/ { print FNR }' "$indice") || erro "o awk falhou ao ler o índice de diagramas"
    while IFS= read -r numero; do
      [ -n "$numero" ] || continue
      achado "documentacoes/diagramas/README.md:$numero: linha do índice sem a data da última conferência"
    done <<FIM
$saida
FIM
  fi
  saida=$(sh "$regra" "$raiz" 2>&1); estado=$?
  case $estado in
    0) ;;
    1)
      falhas=0
      while IFS= read -r linha; do
        case $linha in
          FALHA*) achado "diagramas: ${linha#FALHA }"; falhas=$((falhas + 1)) ;;
        esac
      done <<FIM
$saida
FIM
      [ "$falhas" -gt 0 ] || erro "a regra 8 dos diagramas saiu com 1 sem dizer o motivo"
      ;;
    *) erro "a regra 8 dos diagramas falhou (saída $estado)" ;;
  esac
fi

[ "$achou" -eq 0 ] && exit 0
[ "$nivel" = warning ] && exit 0
exit 1
