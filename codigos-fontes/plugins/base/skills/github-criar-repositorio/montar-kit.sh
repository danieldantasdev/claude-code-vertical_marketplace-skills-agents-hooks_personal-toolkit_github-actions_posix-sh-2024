#!/bin/sh
# Monta numa pasta os arquivos do kit: o modelo comum, o modelo do tipo por cima, a licença e os
# marcadores {{...}} preenchidos. Usado pelo criar-repositorio.sh e pela skill github-adotar-repositorio,
# para que o repositório novo e o adotado recebam os mesmos arquivos.
# POSIX sh.
#
# Uso: montar-kit.sh --destino PASTA --licenca reservados|agpl-3.0|mit --nome NOME --descricao TEXTO
#        [--tipo backend/dotnet|frontend/node|livro/quarto] [--projeto NUMERO] [--marketplace REPO]

set -eu

erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }

destino="" tipo="" licenca="" nome="" descricao="" projeto="(preencher: número do Project)"
marketplace="danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024"
MARKETPLACE_NOME="danieldantasdev"
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] || erro "a opção $1 precisa de um valor"
  case "$1" in
    --destino) destino=$2 ;;
    --tipo) tipo=$2 ;;
    --licenca) licenca=$2 ;;
    --nome) nome=$2 ;;
    --descricao) descricao=$2 ;;
    --projeto) projeto=$2 ;;
    --marketplace) marketplace=$2 ;;
    *) erro "opção desconhecida: $1" ;;
  esac
  shift 2
done
[ -n "$destino" ] && [ -n "$nome" ] && [ -n "$descricao" ] || erro "--destino, --nome e --descricao são obrigatórios"

base_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
modelos=$(CDPATH='' cd -- "$base_dir/../../modelos" && pwd)
[ -n "$licenca" ] && [ -f "$base_dir/licencas/$licenca.txt" ] || erro "licença desconhecida: $licenca (use reservados, agpl-3.0 ou mit)"
case "$tipo" in
  "" | backend/dotnet | frontend/node | livro/quarto) ;;
  *) [ -d "$modelos/$tipo" ] || erro "tipo desconhecido: $tipo (veja $modelos)" ;;
esac
mkdir -p "$destino"
hoje=$(date +%Y-%m-%d)

# 1. Modelo comum + modelo do tipo, se houver
cp -R "$modelos/comum/." "$destino/"
[ -z "$tipo" ] || cp -R "$modelos/$tipo/." "$destino/"
rm -f "$destino/.gitkeep"
cp "$base_dir/licencas/$licenca.txt" "$destino/LICENSE"
if [ -f "$destino/gitignore.extra" ]; then
  { printf '\n'; cat "$destino/gitignore.extra"; } >>"$destino/.gitignore"
  rm "$destino/gitignore.extra"
fi
# O modelo do tipo pode acrescentar à seção de padrões e ao glossário do modelo comum
for extra in padroes.extra:PADROES.md glossario.extra:documentacoes/glossario.md; do
  origem=${extra%%:*}; alvo=${extra#*:}
  if [ -f "$destino/$origem" ]; then
    cat "$destino/$origem" >>"$destino/$alvo"
    rm "$destino/$origem"
  fi
done

# 2. Preenche os marcadores {{...}} nos arquivos de texto
escapar() { printf '%s' "$1" | sed 's/[&|\\]/\\&/g'; }
find "$destino" -type f ! -path '*/.git/*' | while IFS= read -r arquivo; do
  if grep -q '{{' "$arquivo" 2>/dev/null; then
    sed -e "s|{{NOME}}|$(escapar "$nome")|g" \
        -e "s|{{DESCRICAO}}|$(escapar "$descricao")|g" \
        -e "s|{{PROJETO}}|$(escapar "$projeto")|g" \
        -e "s|{{MARKETPLACE_REPO}}|$(escapar "$marketplace")|g" \
        -e "s|{{MARKETPLACE_NOME}}|$(escapar "$MARKETPLACE_NOME")|g" \
        -e "s|{{ANO}}|$(date +%Y)|g" \
        -e "s|{{DATA}}|$hoje|g" \
        "$arquivo" >"$arquivo.tmp"
    mv "$arquivo.tmp" "$arquivo"
  fi
done
