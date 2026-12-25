#!/bin/sh
# Confere se o número do plugin é o da última versão fechada no CHANGELOG.md: o version de cada
# plugin.json e, no marketplace.json, o de cada plugin e o de metadata. A última versão é a primeira
# seção "## [X.Y.Z]", a mesma que o versao-publicar lê. O plugin que vem de outro repositório (source em
# objeto) tem número próprio e fica de fora.
# Status: 0 sem defeito, 1 com algum (um por linha) e 2 se não conseguiu ler os arquivos.
# POSIX sh. Requer jq.
#
# Uso: conferir-versao-do-plugin.sh [PASTA_DO_REPOSITORIO]
set -eu

erro() { printf 'conferir-versao-do-plugin: %s\n' "$1" >&2; exit 2; }

command -v jq >/dev/null 2>&1 || erro "jq não encontrado"
cd "${1:-.}" || erro "pasta não encontrada: ${1:-.}"
loja=.claude-plugin/marketplace.json
[ -r CHANGELOG.md ] || erro "não foi possível ler CHANGELOG.md"
fechada=$(sed -n 's/^## \[\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)\].*/\1/p' CHANGELOG.md | head -n 1)
[ -n "$fechada" ] || erro "nenhuma versão fechada em CHANGELOG.md"
fontes=$(jq -r '.plugins[].source | strings' "$loja") || erro "não foi possível ler $loja"
[ -n "$fontes" ] || erro "nenhum plugin deste repositório em $loja"
numeros=$(jq -r '(.plugins[] | select(.source | type == "string") | "\(.version) plugin \(.name)"), "\(.metadata.version) metadata"' "$loja") || erro "não foi possível ler $loja"

defeitos=0
confere() { # número e onde ele está
  [ "$1" = "$fechada" ] && return 0
  printf '%s: versão %s, e a última fechada no CHANGELOG.md é a %s\n' "$2" "$1" "$fechada"
  defeitos=1
}
while read -r numero onde; do
  confere "$numero" "$loja ($onde)"
done <<LISTA
$numeros
LISTA
while IFS= read -r fonte; do
  manifesto="$fonte/.claude-plugin/plugin.json"
  numero=$(jq -r .version "$manifesto") || erro "não foi possível ler $manifesto"
  confere "$numero" "$manifesto"
done <<LISTA
$fontes
LISTA
exit "$defeitos"
