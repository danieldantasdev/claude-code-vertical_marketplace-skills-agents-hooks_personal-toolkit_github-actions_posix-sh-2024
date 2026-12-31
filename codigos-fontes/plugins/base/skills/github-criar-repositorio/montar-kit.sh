#!/bin/sh
# Monta numa pasta os arquivos do kit: o modelo comum, o modelo do tipo por cima, a licença e os
# marcadores {{...}} preenchidos. Usado pelo criar-repositorio.sh e pela skill github-adotar-repositorio,
# para que o repositório novo e o adotado recebam os mesmos arquivos.
# POSIX sh.
#
# Uso: montar-kit.sh --destino PASTA --licenca reservados|agpl-3.0|mit --nome NOME --descricao TEXTO
#        [--tipo backend/dotnet|frontend/node|livro/quarto] [--projeto NUMERO] [--marketplace REPO]
#        [--pasta-ci PASTA]  pasta do projeto no ci.yml (padrão: codigos-fontes)
#        [--adocao sim]      repositório que já existe: o ADR001 não afirma o que a adoção pode não aplicar

set -eu

erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }

destino="" pasta_ci="" adocao="" tipo="" licenca="" nome="" descricao="" projeto="(preencher: número do Project)"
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
    --pasta-ci) pasta_ci=$2 ;;
    --adocao) adocao=$2 ;;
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

adr=documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md
[ "$adocao" != sim ] || cp "$base_dir/../github-adotar-repositorio/adr001.md" "$destino/$adr"
ci="$destino/.github/workflows/ci.yml"
pasta_ci=${pasta_ci#./}
[ "$pasta_ci" = / ] || pasta_ci=${pasta_ci%/}
# Aspas e barra invertida mudariam de sentido dentro da string do YAML
case "$pasta_ci" in *'"'* | *\\* | *'
'*) erro "pasta do CI com aspas, barra invertida ou quebra de linha: $pasta_ci" ;; esac
if [ -n "$pasta_ci" ] && [ "$pasta_ci" != codigos-fontes ] && [ -f "$ci" ]; then
  alvo_ci=$(printf '%s' "$pasta_ci" | sed 's/[&#\\]/\\&/g')
  sed -E -e "s#^( *(pasta|caminho): )codigos-fontes *\$#\\1\"$alvo_ci\"#" -e "s#codigos-fontes/#$alvo_ci/#g" "$ci" >"$ci.tmp"
  mv "$ci.tmp" "$ci"
fi

# 2. Preenche os marcadores {{...}} nos arquivos de texto (o -I do grep pula os binários, como a fonte da capa)
escapar() { printf '%s' "$1" | sed 's/[&|\\]/\\&/g'; }
find "$destino" -type f ! -path '*/.git/*' | while IFS= read -r arquivo; do
  if grep -Iq '{{' "$arquivo" 2>/dev/null; then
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
