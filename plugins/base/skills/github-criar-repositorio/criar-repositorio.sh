#!/bin/sh
# Cria um repositório no GitHub no padrão do Daniel: monta tudo localmente a partir de um
# modelo, faz um commit único e só então cria o repositório remoto e envia.
# POSIX sh. Requer git e gh autenticado (exceto com --simular).

set -eu

MARKETPLACE_REPO_PADRAO="danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024"
MARKETPLACE_NOME="danieldantasdev"

uso() {
  cat <<'EOF'
Uso: criar-repositorio.sh --nome NOME --descricao TEXTO --tipo TIPO [opções]

Obrigatórios:
  --nome NOME          nome do repositório (até 100 caracteres: letras, números, . _ -)
  --descricao TEXTO    descrição do repositório
  --tipo TIPO          generico | curso-dotnet | livro-quarto

Opções:
  --topicos LISTA      tópicos separados por vírgula (até 20)
  --publico            cria público (padrão: privado)
  --conteudo CAMINHO   pasta ou .zip com conteúdo inicial (vai para developments/ em curso-dotnet)
  --projeto NUMERO     número do GitHub Project das tarefas (gravado no CLAUDE.md)
  --destino PASTA      onde montar o clone local (padrão: ./NOME)
  --marketplace REPO   repositório do marketplace (padrão: o repositório central do Daniel)
  --simular            monta localmente e mostra o resultado, sem criar nada no GitHub
EOF
}

erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }

nome="" descricao="" tipo="" topicos="" visibilidade="--private" conteudo="" projeto=""
destino="" marketplace="$MARKETPLACE_REPO_PADRAO" simular=0

while [ $# -gt 0 ]; do
  case "$1" in
    --nome) nome=${2-}; shift 2 ;;
    --descricao) descricao=${2-}; shift 2 ;;
    --tipo) tipo=${2-}; shift 2 ;;
    --topicos) topicos=${2-}; shift 2 ;;
    --publico) visibilidade="--public"; shift ;;
    --conteudo) conteudo=${2-}; shift 2 ;;
    --projeto) projeto=${2-}; shift 2 ;;
    --destino) destino=${2-}; shift 2 ;;
    --marketplace) marketplace=${2-}; shift 2 ;;
    --simular) simular=1; shift ;;
    -h|--help) uso; exit 0 ;;
    *) uso >&2; erro "opção desconhecida: $1" ;;
  esac
done

[ -n "$nome" ] || erro "--nome é obrigatório"
[ -n "$descricao" ] || erro "--descricao é obrigatória"
[ -n "$tipo" ] || erro "--tipo é obrigatório"

[ "${#nome}" -le 100 ] || erro "o nome tem ${#nome} caracteres; o GitHub aceita até 100"
case "$nome" in
  *[!A-Za-z0-9._-]*) erro "o nome só pode ter letras, números, ponto, sublinhado e hífen" ;;
esac

base_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
modelos="$base_dir/modelos"
[ -d "$modelos/$tipo" ] || erro "tipo desconhecido: $tipo (veja $modelos)"

command -v git >/dev/null 2>&1 || erro "git não encontrado"
if [ "$simular" -eq 0 ]; then
  command -v gh >/dev/null 2>&1 || erro "gh não encontrado"
  gh auth status >/dev/null 2>&1 || erro "gh não está autenticado (rode: gh auth login)"
  dono=$(gh api user --jq .login)
  if gh repo view "$dono/$nome" >/dev/null 2>&1; then
    erro "o repositório $dono/$nome já existe"
  fi
fi

if [ -n "$topicos" ]; then
  qtd=$(printf '%s\n' "$topicos" | tr ',' '\n' | grep -c .)
  [ "$qtd" -le 20 ] || erro "são $qtd tópicos; o GitHub aceita até 20"
fi

destino=${destino:-./$nome}
[ ! -e "$destino" ] || erro "o destino já existe: $destino"
mkdir -p "$destino"

# 1. Modelo comum + modelo do tipo
cp -R "$modelos/comum/." "$destino/"
cp -R "$modelos/$tipo/." "$destino/"
rm -f "$destino/.gitkeep"
if [ -f "$destino/gitignore.extra" ]; then
  { printf '\n'; cat "$destino/gitignore.extra"; } >>"$destino/.gitignore"
  rm "$destino/gitignore.extra"
fi

# 2. Preenche os marcadores {{...}} nos arquivos de texto
escapar() { printf '%s' "$1" | sed 's/[&|\\]/\\&/g'; }
projeto_texto=${projeto:-"(definir: número do GitHub Project)"}
find "$destino" -type f ! -path '*/.git/*' | while IFS= read -r arquivo; do
  if grep -q '{{' "$arquivo" 2>/dev/null; then
    sed -e "s|{{NOME}}|$(escapar "$nome")|g" \
        -e "s|{{DESCRICAO}}|$(escapar "$descricao")|g" \
        -e "s|{{PROJETO}}|$(escapar "$projeto_texto")|g" \
        -e "s|{{MARKETPLACE_REPO}}|$(escapar "$marketplace")|g" \
        -e "s|{{MARKETPLACE_NOME}}|$(escapar "$MARKETPLACE_NOME")|g" \
        "$arquivo" >"$arquivo.tmp"
    mv "$arquivo.tmp" "$arquivo"
  fi
done

# 3. Conteúdo inicial
if [ -n "$conteudo" ]; then
  alvo="$destino"
  [ "$tipo" = "curso-dotnet" ] && alvo="$destino/developments"
  mkdir -p "$alvo"
  if [ -d "$conteudo" ]; then
    cp -R "$conteudo/." "$alvo/"
  else
    case "$conteudo" in
      *.zip) command -v unzip >/dev/null 2>&1 || erro "unzip não encontrado"
             unzip -q "$conteudo" -d "$alvo" ;;
      *) erro "--conteudo deve ser uma pasta ou um .zip" ;;
    esac
  fi
  find "$alvo" \( -name '__MACOSX' -o -name '.DS_Store' -o -name '.git' -o -name '.idea' -o -name '.vs' \) \
    -prune -exec rm -rf {} +
fi

# 4. Commit único
cd "$destino"
git init -q -b main
git add -A
git commit -q -F - <<EOF
chore(repositorio): cria estrutura inicial do projeto

- adiciona modelo $tipo com README, CLAUDE.md e .gitignore
- configura o marketplace $MARKETPLACE_NOME e o plugin base do Claude Code
$( [ -n "$conteudo" ] && printf -- '- importa o conteúdo inicial de %s' "$(basename -- "$conteudo")" )
EOF

if [ "$simular" -eq 1 ]; then
  printf '\nSimulação: nada foi criado no GitHub. Resultado em %s\n\n' "$(pwd)"
  git log --stat --format='%s%n%n%b' | sed -n '1,60p'
  exit 0
fi

# 5. Cria o repositório remoto e envia
gh repo create "$dono/$nome" "$visibilidade" --description "$descricao" --source . --remote origin --push

if [ -n "$topicos" ]; then
  printf '%s\n' "$topicos" | tr ',' '\n' | while IFS= read -r topico; do
    topico=$(printf '%s' "$topico" | tr -d ' ')
    [ -n "$topico" ] && gh repo edit "$dono/$nome" --add-topic "$topico" >/dev/null
  done
fi

sh "$base_dir/aplicar-rotulos.sh" "$dono/$nome" >/dev/null || \
  printf 'aviso: não consegui aplicar os rótulos padrão\n' >&2

if [ -n "$projeto" ]; then
  gh project link "$projeto" --owner "$dono" --repo "$nome" >/dev/null || \
    printf 'aviso: não consegui ligar o repositório ao Project %s\n' "$projeto" >&2
fi

printf '\nRepositório criado: https://github.com/%s/%s\n' "$dono" "$nome"
