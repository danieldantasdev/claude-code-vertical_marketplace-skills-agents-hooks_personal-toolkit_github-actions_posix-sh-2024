#!/bin/sh
# Cria um repositório no GitHub no padrão do Daniel: monta tudo localmente a partir de um
# modelo, faz um commit único e só então cria o repositório remoto e envia.
# POSIX sh. Requer git e gh autenticado (exceto com --simular).

set -eu

MARKETPLACE_REPO_PADRAO="danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024"
MARKETPLACE_NOME="danieldantasdev"

uso() {
  cat <<'EOF'
Uso: criar-repositorio.sh --nome NOME --descricao TEXTO [--tipo TIPO] [opções]

Obrigatórios:
  --nome NOME          nome do repositório (até 100 caracteres: letras, números, . _ -)
  --descricao TEXTO    descrição do repositório

Opções:
  --tipo TIPO          backend/dotnet | frontend/node | livro/quarto; sem --tipo, só o modelo comum
  --topicos LISTA      tópicos do tema, separados por vírgula; somados aos do modelo (topicos/), o total deve chegar a 20
  --visibilidade VIS   publico | privado (obrigatório). Público: licença AGPL-3.0 (código) e a main protegida pelo ruleset
                       do GitHub. Privado: licença "todos os direitos reservados" e só a guarda local por hooks
  --conteudo CAMINHO   pasta ou .zip com conteúdo inicial (vai para codigos-fontes/)
  --projeto NUMERO     usa um GitHub Project que já existe (padrão: cria um Project só deste repositório)
  --destino PASTA      onde montar o clone local (padrão: ./NOME)
  --marketplace REPO   repositório do marketplace (padrão: o repositório central do Daniel)
  --licenca TIPO       reservados | agpl-3.0 | mit; troca a licença padrão. Padrão: agpl-3.0 em código
                       público; reservados em privado e em livro (livro/quarto), mesmo público
  --milestone TITULO   primeira milestone (padrão: "v0.1.0 · Estrutura inicial")
  --entrega DATA       data de entrega da milestone e da tarefa inicial, AAAA-MM-DD (padrão: daqui a 14 dias)
  --sem-tarefa-inicial não cria a milestone nem a primeira tarefa
  --simular            monta localmente e mostra o resultado, sem criar nada no GitHub
EOF
}

erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }

nome="" descricao="" tipo="" topicos="" visibilidade="" conteudo="" projeto=""
destino="" marketplace="$MARKETPLACE_REPO_PADRAO" simular=0
milestone="v0.1.0 · Estrutura inicial" entrega="" tarefa_inicial=1 licenca=""

while [ $# -gt 0 ]; do
  case "$1" in
    --nome) nome=${2-}; shift 2 ;;
    --descricao) descricao=${2-}; shift 2 ;;
    --tipo) tipo=${2-}; shift 2 ;;
    --topicos) topicos=${2-}; shift 2 ;;
    --visibilidade) visibilidade=${2-}; shift 2 ;;
    --conteudo) conteudo=${2-}; shift 2 ;;
    --projeto) projeto=${2-}; shift 2 ;;
    --destino) destino=${2-}; shift 2 ;;
    --marketplace) marketplace=${2-}; shift 2 ;;
    --simular) simular=1; shift ;;
    --licenca) licenca=${2-}; shift 2 ;;
    --milestone) milestone=${2-}; shift 2 ;;
    --entrega) entrega=${2-}; shift 2 ;;
    --sem-tarefa-inicial) tarefa_inicial=0; shift ;;
    -h|--help) uso; exit 0 ;;
    *) uso >&2; erro "opção desconhecida: $1" ;;
  esac
done

[ -n "$nome" ] || erro "--nome é obrigatório"
[ -n "$descricao" ] || erro "--descricao é obrigatória"
case "$visibilidade" in
  publico) case "$tipo" in livro/*) licenca_padrao=reservados ;; *) licenca_padrao=agpl-3.0 ;; esac ;;
  privado) licenca_padrao=reservados ;;
  "") erro "--visibilidade é obrigatória: publico ou privado" ;;
  *) erro "visibilidade desconhecida: $visibilidade (use publico ou privado)" ;;
esac
[ -n "$licenca" ] || licenca=$licenca_padrao

hoje=$(date +%Y-%m-%d)
if [ -z "$entrega" ]; then
  entrega=$(date -v+14d +%Y-%m-%d 2>/dev/null || date -d '+14 days' +%Y-%m-%d)
fi
case "$entrega" in
  [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;;
  *) erro "--entrega deve estar no formato AAAA-MM-DD" ;;
esac

[ "${#nome}" -le 100 ] || erro "o nome tem ${#nome} caracteres; o GitHub aceita até 100"
case "$nome" in
  *[!A-Za-z0-9._-]*) erro "o nome só pode ter letras, números, ponto, sublinhado e hífen" ;;
esac

base_dir=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
[ -f "$base_dir/licencas/$licenca.txt" ] || erro "licença desconhecida: $licenca (use reservados, agpl-3.0 ou mit)"
modelos=$(CDPATH='' cd -- "$base_dir/../../modelos" && pwd)
case "$tipo" in
  comum|comum/*) erro "comum não é tipo: é a base de todo repositório; para só ela, omita --tipo" ;;
  "") ;;
  *[!a-z0-9/-]*|*/*/*|/*|*/) erro "tipo inválido: $tipo (use categoria/tecnologia, como backend/dotnet)" ;;
  */*) [ -d "$modelos/$tipo" ] || erro "tipo desconhecido: $tipo (veja $modelos)" ;;
  *) erro "tipo inválido: $tipo (use categoria/tecnologia, como backend/dotnet)" ;;
esac

lista_dir="$base_dir/lista-do-que-mudar"
[ -s "$lista_dir/comum.txt" ] && [ -s "$lista_dir/final.txt" ] && [ -s "$lista_dir/readme-do-conteudo.txt" ] || \
  erro "faltam comum.txt, final.txt ou readme-do-conteudo.txt em $lista_dir"
[ -z "$tipo" ] || [ -s "$lista_dir/$(printf '%s' "$tipo" | tr / -).txt" ] || erro "falta a lista do que mudar do tipo $tipo em $lista_dir"

command -v git >/dev/null 2>&1 || erro "git não encontrado"
if [ "$simular" -eq 0 ]; then
  command -v gh >/dev/null 2>&1 || erro "gh não encontrado"
  gh auth status >/dev/null 2>&1 || erro "gh não está autenticado (rode: gh auth login)"
  dono=$(gh api user --jq .login)
  if gh repo view "$dono/$nome" >/dev/null 2>&1; then
    erro "o repositório $dono/$nome já existe"
  fi
fi

sh "$base_dir/aplicar-topicos.sh" --listar "repositorio/$nome" "$tipo" "$topicos" || exit 1

destino=${destino:-./$nome}
[ ! -e "$destino" ] || erro "o destino já existe: $destino"
mkdir -p "$destino"

# 0. Project do repositório: cada repositório tem o seu, criado aqui e ligado depois do push
if [ "$simular" -eq 0 ] && [ -z "$projeto" ]; then
  projeto=$(sh "$base_dir/../../bin/projeto-criar" --repo "$dono/$nome" --descricao "$descricao" --visibilidade "$visibilidade" --sem-ligar) || \
    erro "não consegui criar o GitHub Project do repositório"
  printf "Project criado: https://github.com/users/%s/projects/%s\n" "$dono" "$projeto"
fi

# Lista do que o projeto novo precisa mudar: comum, depois o tipo, depois a conferência final.
# Um item por linha, de lista-do-que-mudar/ (a mesma lista vai na tarefa inicial e no fim da saída)
lista_do_que_mudar() {
  [ "$readme_do_conteudo" -eq 0 ] || cat "$lista_dir/readme-do-conteudo.txt"
  cat "$lista_dir/comum.txt"
  [ -z "$tipo" ] || cat "$lista_dir/$(printf '%s' "$tipo" | tr / -).txt"
  cat "$lista_dir/final.txt"
}
mostrar_lista_do_que_mudar() {
  printf '\nO que o projeto novo ainda precisa mudar (a mesma lista está na tarefa inicial):\n'
  lista_do_que_mudar | sed 's/^/  - /'
}
# Só o livro: o EPUB e o PDF das releases ficam baixáveis por qualquer pessoa quando o repositório é público
mostrar_aviso_de_visibilidade() {
  case "$tipo" in
    livro/*)
      printf '\nVisibilidade do livro: se o repositório for público, o EPUB e o PDF das releases ficam baixáveis por qualquer pessoa. Antes de torná-lo público, ou de publicar na Amazon KDP, confira as regras atuais da KDP Select (exclusividade do conteúdo digital) e do DRM: este repositório não aplica DRM ao arquivo da release.\n' ;;
  esac
}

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
projeto_texto=${projeto:-"(número definido na criação real)"}
find "$destino" -type f ! -path '*/.git/*' | while IFS= read -r arquivo; do
  if grep -q '{{' "$arquivo" 2>/dev/null; then
    sed -e "s|{{NOME}}|$(escapar "$nome")|g" \
        -e "s|{{DESCRICAO}}|$(escapar "$descricao")|g" \
        -e "s|{{PROJETO}}|$(escapar "$projeto_texto")|g" \
        -e "s|{{MARKETPLACE_REPO}}|$(escapar "$marketplace")|g" \
        -e "s|{{MARKETPLACE_NOME}}|$(escapar "$MARKETPLACE_NOME")|g" \
        -e "s|{{ANO}}|$(date +%Y)|g" \
        -e "s|{{DATA}}|$hoje|g" \
        "$arquivo" >"$arquivo.tmp"
    mv "$arquivo.tmp" "$arquivo"
  fi
done

# 3. Conteúdo inicial
if [ -n "$conteudo" ]; then
  alvo="$destino/codigos-fontes"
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

# O README.md do conteúdo cai em codigos-fontes/ e a raiz fica com o do modelo: avisar e pôr o item na lista
# Vale o README.md na raiz do conteúdo e, só num .zip, dentro da pasta única que o envolve (zip baixado do GitHub ou criado no macOS)
readme_do_conteudo=0
if [ -n "$conteudo" ]; then
  if [ -d "$conteudo" ]; then
    entradas_do_conteudo=$(find "$conteudo" -mindepth 1 -maxdepth 1 -exec basename {} \; | grep -vxE '__MACOSX|\.DS_Store' || true)
  else
    entradas_do_conteudo=$(unzip -Z1 "$conteudo" | cut -d/ -f1 | sort -u | grep -vxE '__MACOSX|\.DS_Store' || true)
  fi
  if printf '%s\n' "$entradas_do_conteudo" | grep -qix 'README.md'; then
    readme_do_conteudo=1
  elif [ ! -d "$conteudo" ] && [ "$(printf '%s\n' "$entradas_do_conteudo" | grep -c .)" -eq 1 ] && \
    [ -n "$(find "$destino/codigos-fontes/$entradas_do_conteudo" -maxdepth 1 -iname README.md -print -quit 2>/dev/null)" ]; then
    readme_do_conteudo=1
  fi
fi
if [ "$readme_do_conteudo" -eq 1 ]; then
  printf 'aviso: o README.md do conteúdo ficou dentro de codigos-fontes/; a raiz tem o README.md do modelo de repositório\n' >&2
fi

# A pasta codigos-fontes/ só guarda o .gitkeep enquanto estiver vazia
if [ -n "$(find "$destino/codigos-fontes" -mindepth 1 ! -name .gitkeep -print -quit)" ]; then
  rm -f "$destino/codigos-fontes/.gitkeep"
fi

# 4. Commit único
cd "$destino"
git init -q -b main
git add -A
git commit -q -F - <<EOF
chore(repositorio): cria estrutura inicial do projeto

- adiciona modelo ${tipo:-comum} com README, CLAUDE.md e .gitignore
- adiciona licença, guias de contribuição, conduta, segurança, suporte e governança, mantenedores, roadmap, changelog, padrões, glossário, ADRs e modelos de issue e de PR
- configura o marketplace $MARKETPLACE_NOME e o plugin base do Claude Code
$( [ -n "$conteudo" ] && printf -- '- importa o conteúdo inicial de %s' "$(basename -- "$conteudo")" )
EOF

if [ "$simular" -eq 1 ]; then
  printf '\nSimulação: nada foi criado no GitHub. Resultado em %s\n\n' "$(pwd)"
  git log --stat --format='%s%n%n%b' | sed -n '1,60p'
  mostrar_lista_do_que_mudar
  mostrar_aviso_de_visibilidade
  exit 0
fi

# 5. Cria o repositório remoto e envia
if [ "$visibilidade" = publico ]; then opcao_visibilidade=--public; else opcao_visibilidade=--private; fi
gh repo create "$dono/$nome" "$opcao_visibilidade" --description "$descricao" --source . --remote origin --push
git config core.hooksPath .githooks

sh "$base_dir/aplicar-topicos.sh" "$dono/$nome" "$tipo" "$topicos" >/dev/null || \
  printf 'aviso: não consegui aplicar os tópicos\n' >&2

sh "$base_dir/aplicar-rotulos.sh" "$dono/$nome" "${tipo:-sem-tipo}" >/dev/null || \
  printf 'aviso: não consegui aplicar os rótulos padrão\n' >&2

if [ -n "$projeto" ]; then
  gh project link "$projeto" --owner "$dono" --repo "$nome" >/dev/null || \
    printf 'aviso: não consegui ligar o repositório ao Project %s\n' "$projeto" >&2
fi

gh repo edit "$dono/$nome" --delete-branch-on-merge --enable-issues --enable-projects --enable-discussions=false >/dev/null || \
  printf 'aviso: não consegui ajustar as configurações do repositório\n' >&2

# Dependency graph: a API não tem chave só para ele; ligar os alertas do Dependabot liga os dois.
gh api -X PUT "repos/$dono/$nome/vulnerability-alerts" >/dev/null || \
  printf 'aviso: não consegui ligar o Dependency graph\n' >&2

# Botão "Sponsor" (FUNDING.yml): a opção Sponsorships só é ligada pelo GraphQL.
id_repo=$(gh api "repos/$dono/$nome" --jq .node_id)
# shellcheck disable=SC2016 # $id é variável do GraphQL, não do shell
gh api graphql -f query='mutation($id: ID!) { updateRepository(input: {repositoryId: $id, hasSponsorshipsEnabled: true}) { repository { hasSponsorshipsEnabled } } }' \
  -f id="$id_repo" >/dev/null || printf 'aviso: não consegui ligar o Sponsorships do repositório\n' >&2

# Público: a main é protegida pelo GitHub e o SECURITY.md aponta para o relato privado de vulnerabilidades.
# Privado: no plano Free o GitHub não aceita ruleset; vale só a guarda local (pre-push e hook do Claude).
if [ "$visibilidade" = publico ]; then
  sh "$base_dir/aplicar-protecao.sh" "$dono/$nome" >/dev/null || \
    printf 'aviso: a main não ficou protegida no GitHub (veja a mensagem acima); a guarda local continua valendo\n' >&2
  gh api -X PUT "repos/$dono/$nome/private-vulnerability-reporting" >/dev/null || \
    printf 'aviso: não consegui ligar o relato privado de vulnerabilidades\n' >&2
fi

if [ "$tarefa_inicial" -eq 1 ]; then
  gh api "repos/$dono/$nome/milestones" -f title="$milestone" \
    -f description="Configuração inicial do repositório: estrutura, documentação e primeiras tarefas." \
    -f due_on="${entrega}T23:59:59Z" >/dev/null
  corpo=$(mktemp)
  cat >"$corpo" <<FIM
## Objetivo

Deixar o repositório pronto para o trabalho do dia a dia.

## O que fazer

$(lista_do_que_mudar | sed 's/^/- [ ] /')

## Critério de pronto

- CLAUDE.md e README descrevem o projeto e os comandos de build e teste
FIM
  url_tarefa=$(gh issue create --repo "$dono/$nome" \
    --title "chore: completa a configuração inicial do repositório" --body-file "$corpo" \
    --assignee @me --milestone "$milestone" --label "área: documentação")
  rm -f "$corpo"
  sh "$base_dir/../../bin/issue-definir-campos" --issue "$url_tarefa" --tipo "Manutenção" \
    --prioridade "Média" --esforco "Baixo" --inicio "$hoje" --entrega "$entrega" --estimativa 1 >/dev/null || \
    printf 'aviso: não consegui definir o tipo e os campos da tarefa inicial\n' >&2
  if [ -n "$projeto" ]; then
    sh "$base_dir/../../bin/projeto-atualizar-tarefa" --projeto "$projeto" --dono "$dono" --issue "$url_tarefa" \
      --status "A fazer" >/dev/null || \
      printf 'aviso: não consegui preencher a tarefa inicial no Project\n' >&2
  fi
  printf 'Milestone: %s (entrega %s)\nTarefa inicial: %s\n' "$milestone" "$entrega" "$url_tarefa"
fi

printf '\nRepositório criado: https://github.com/%s/%s\n' "$dono" "$nome"
mostrar_lista_do_que_mudar
mostrar_aviso_de_visibilidade
