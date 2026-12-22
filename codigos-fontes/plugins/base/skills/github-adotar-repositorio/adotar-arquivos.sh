#!/bin/sh
# Compara os arquivos do kit (montado pelo montar-kit.sh) com os de um repositório que já existe, e
# copia só o que for pedido. Não mexe no GitHub nem faz commit.
# POSIX sh e awk. Requer git.
#
# Uso: adotar-arquivos.sh tipo REPO
#        imprime os tipos com indício no repositório, um por linha (nada, se não houver)
#      adotar-arquivos.sh plano REPO KIT
#        uma linha por arquivo do kit: estado, caminho no kit e caminho no repositório, com TAB.
#        Estados: criar, igual, difere (diferença só de data ou ano conta como igual) e bloqueado (pasta ou link
#        no lugar, arquivo ignorado pelo git, outro ADR001 ou, no livro, o projeto Quarto fora de codigos-fontes/)
#      adotar-arquivos.sh criar REPO KIT CAMINHO...        copia os que estão em "criar" (o caminho como o plano mostra)
#      adotar-arquivos.sh substituir REPO KIT CAMINHO...   troca os que estão em "difere"
#      adotar-arquivos.sh publicar REPO
#        "risco vX.Y.Z" se o merge com o publicar.yml criaria essa tag; senão, "sem risco"

set -eu

erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }
[ $# -ge 2 ] || erro "uso: adotar-arquivos.sh tipo|plano|criar|substituir|publicar REPO [KIT] [CAMINHO...]"
acao=$1 repo=$2
shift 2
[ -d "$repo" ] || erro "pasta do repositório não encontrada: $repo"
repo=$(CDPATH='' cd -P -- "$repo" && pwd -P)
tab=$(printf '\t')

procura() {
  find "$repo" \( -name .git -o -name node_modules -o -name bin -o -name obj \) -prune -o -type f "$@" -print
}

tipos() {
  [ -z "$(procura \( -name '*.sln' -o -name '*.slnx' -o -name '*.csproj' \))" ] || echo backend/dotnet
  [ -z "$(procura -name package.json)" ] || echo frontend/node
  procura -name '_quarto*.yml' | while IFS= read -r arquivo; do
    if grep -Eq '^book:|^[[:space:]]+type:[[:space:]]*book' "$arquivo"; then echo livro/quarto; break; fi
  done
}

# O conteúdo de exemplo do livro não vai para um repositório que já existe
e_conteudo() {
  case "$1" in
    codigos-fontes/index.qmd | codigos-fontes/referencias.* | codigos-fontes/capitulos/* | \
      codigos-fontes/apendices/* | codigos-fontes/capa/* | codigos-fontes/codigo/* | codigos-fontes/figuras/*) return 0 ;;
  esac
  return 1
}

# Nomes, sem maiúsculas nem extensão, pelos quais o arquivo do kit pode já existir com outra grafia
variantes() {
  case "$1" in
    LICENSE) echo "license licence copying" ;;
    README.md | CONTRIBUTING.md | CODE_OF_CONDUCT.md | SECURITY.md | SUPPORT.md | GOVERNANCE.md | \
      MAINTAINERS.md | ROADMAP.md | CHANGELOG.md) printf '%s\n' "${1%.md}" | tr '[:upper:]' '[:lower:]' ;;
    .github/CODEOWNERS) echo codeowners ;;
    .github/pull_request_template.md) echo pull_request_template ;;
  esac
}

# Caminho, no repositório, do que faz o papel do arquivo do kit; vazio se não houver. O nome exato vale
# antes das outras grafias, e a pasta com o nome do arquivo também é devolvida, para ficar bloqueada
existente() {
  nomes=$(variantes "$1")
  # Sem outras grafias, vale o próprio caminho. Com elas, o nome sai da listagem da pasta: num sistema de
  # arquivos que não diferencia maiúsculas, o -e acharia o readme.md pelo nome README.md
  if [ -z "$nomes" ]; then
    { [ -e "$repo/$1" ] || [ -L "$repo/$1" ]; } && printf '%s\n' "$1"
    return 0
  fi
  pasta_kit=$(dirname -- "$1")
  if [ -d "$repo/$pasta_kit" ] && [ -n "$(find "$repo/$pasta_kit" -mindepth 1 -maxdepth 1 -name "${1##*/}")" ]; then
    printf '%s\n' "$1"
    return 0
  fi
  # Pasta com o nome do arquivo, em qualquer caixa: a cópia cairia dentro dela
  if [ -d "$repo/$pasta_kit" ]; then
    achado=$(find "$repo/$pasta_kit" -mindepth 1 -maxdepth 1 -type d -iname "${1##*/}")
    if [ -n "$achado" ]; then
      printf '%s\n' "${achado#"$repo/"}" | sed 's|^\./||'
      return 0
    fi
  fi
  for pasta in . .github docs; do
    [ -d "$repo/$pasta" ] || continue
    [ "$1" != README.md ] || [ "$pasta" = . ] || continue
    achado=$(find "$repo/$pasta" -mindepth 1 -maxdepth 1 ! -type d | LC_ALL=C sort | awk -v nomes="$nomes" '
      BEGIN { n = split(nomes, lista, " ") }
      { nome = $0; sub(/.*\//, "", nome); base = tolower(nome); sub(/\.(md|txt|rst|adoc)$/, "", base)
        for (i = 1; i <= n; i++)
          if (base == lista[i] || (lista[i] == "license" && base ~ /^(license[-._]|unlicense)/)) { print nome; exit } }')
    if [ -n "$achado" ]; then
      [ "$pasta" = . ] && printf '%s\n' "$achado" || printf '%s\n' "$pasta/$achado"
      return 0
    fi
  done
}

# Data e ano mudam de um dia para o outro sem ninguém ter mexido no arquivo
mesmo_texto() {
  [ "$(sed 's/20[0-9][0-9]-[01][0-9]-[0-3][0-9]/DATA/g; s/20[0-9][0-9]/ANO/g' "$1")" = \
    "$(sed 's/20[0-9][0-9]-[01][0-9]-[0-3][0-9]/DATA/g; s/20[0-9][0-9]/ANO/g' "$2")" ]
}

# Arquivo ignorado não entra no commit, e substituí-lo não teria volta
ignorado() {
  git -C "$repo" rev-parse --git-dir >/dev/null 2>&1 && git -C "$repo" check-ignore -q -- "$1"
}

# Alguma parte do caminho é link ou arquivo onde precisaria ser pasta
caminho_barrado() {
  atual=$(dirname -- "$1")
  while [ "$atual" != . ]; do
    if [ -L "$repo/$atual" ] || { [ -e "$repo/$atual" ] && [ ! -d "$repo/$atual" ]; }; then return 0; fi
    atual=$(dirname -- "$atual")
  done
  return 1
}

# estado<TAB>caminho-no-kit<TAB>caminho-no-repositório
classificar() {
  relativo=$1
  if caminho_barrado "$relativo"; then printf 'bloqueado\t%s\t%s\n' "$relativo" "$relativo"; return 0; fi
  case "$relativo" in
    */.gitkeep)
      if [ -d "$repo/${relativo%/.gitkeep}" ]; then return 0; fi ;;
    */ADR001-*)
      for adr in "$repo/${relativo%/*}"/ADR001*; do
        if [ -e "$adr" ] && [ "${adr##*/}" != "${relativo##*/}" ]; then
          printf 'bloqueado\t%s\t%s\n' "$relativo" "${relativo%/*}/${adr##*/}"
          return 0
        fi
      done ;;
  esac
  # Livro cujo projeto Quarto não está em codigos-fontes/: os workflows e o _quarto.yml do kit mirariam no nada
  if [ -f "$kit/codigos-fontes/_quarto.yml" ] && [ ! -f "$repo/codigos-fontes/_quarto.yml" ]; then
    case "$relativo" in
      codigos-fontes/_quarto.yml) return 0 ;;
      .github/workflows/livro.yml | .github/workflows/publicar.yml | .github/workflows/verificar-links.yml)
        printf 'bloqueado\t%s\t%s\n' "$relativo" "$relativo"
        return 0 ;;
    esac
  fi
  atual=$(existente "$relativo")
  if ignorado "${atual:-$relativo}"; then printf 'bloqueado\t%s\t%s\n' "$relativo" "${atual:-$relativo}"
  elif [ -z "$atual" ]; then printf 'criar\t%s\t%s\n' "$relativo" "$relativo"
  elif [ -L "$repo/$atual" ] || [ ! -f "$repo/$atual" ]; then printf 'bloqueado\t%s\t%s\n' "$relativo" "$atual"
  elif mesmo_texto "$kit/$relativo" "$repo/$atual"; then printf 'igual\t%s\t%s\n' "$relativo" "$atual"
  else printf 'difere\t%s\t%s\n' "$relativo" "$atual"
  fi
}

abrir_kit() {
  [ -n "${1-}" ] && [ -f "$1/CLAUDE.md" ] || erro "kit não encontrado (monte antes com o montar-kit.sh): ${1-}"
  kit=$(CDPATH='' cd -- "$1" && pwd)
}

# Os arquivos do kit que podem ir para um repositório existente
listar_kit() {
  (cd "$kit" && find . -type f ! -path './.git/*') | sed 's|^\./||' | LC_ALL=C sort | while IFS= read -r item; do
    e_conteudo "$item" || printf '%s\n' "$item"
  done
}

case "$acao" in
  tipo) tipos ;;
  plano)
    abrir_kit "${1-}"
    listar_kit | while IFS= read -r relativo; do classificar "$relativo"; done ;;
  criar | substituir)
    abrir_kit "${1-}"
    shift
    [ $# -gt 0 ] || erro "informe os caminhos a $acao"
    esperado=criar
    [ "$acao" = criar ] || esperado=difere
    linhas=""
    no_kit=$(listar_kit)
    # Confere todos antes de copiar o primeiro
    for relativo in "$@"; do
      printf '%s\n' "$no_kit" | grep -Fxq -- "$relativo" || erro "não está no kit (use o caminho como o plano mostra): $relativo"
      linha=$(classificar "$relativo")
      [ "${linha%%"$tab"*}" = "$esperado" ] || erro "$relativo não está em \"$esperado\" (${linha%%"$tab"*}); nada foi copiado"
      linhas="$linhas$linha
"
    done
    printf '%s' "$linhas" | while IFS="$tab" read -r _ relativo destino; do
      mkdir -p "$(dirname -- "$repo/$destino")"
      cp "$kit/$relativo" "$repo/$destino"
      [ ! -x "$kit/$relativo" ] || chmod +x "$repo/$destino"
      printf '%s: %s\n' "$acao" "$destino"
    done ;;
  publicar)
    changelog="$repo/CHANGELOG.md"
    versao=""
    [ ! -f "$changelog" ] || versao=$(awk '/^## \[[0-9]+\.[0-9]+\.[0-9]+\]/ { sub(/^## \[/, ""); sub(/\].*/, ""); print; exit }' "$changelog")
    if [ -z "$versao" ]; then echo "sem risco"; exit 0; fi
    command -v git >/dev/null 2>&1 || erro "git não encontrado"
    remoto=$(git -C "$repo" remote 2>/dev/null | awk '$0 == "origin" { o = 1 } NR == 1 { p = $0 } END { print o ? "origin" : p }')
    if [ -n "$remoto" ]; then
      tags=$(git -C "$repo" ls-remote --tags "$remoto") || erro "não consegui ler as tags do $remoto"
    else
      tags=$(git -C "$repo" show-ref --tags 2>/dev/null || true)
    fi
    if printf '%s\n' "$tags" | grep -Eq "refs/tags/v$(printf '%s' "$versao" | sed 's/\./\\./g')(\^\{\})?\$"; then
      echo "sem risco"
    else
      echo "risco v$versao"
    fi ;;
  *) erro "ação desconhecida: $acao" ;;
esac
