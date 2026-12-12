#!/bin/sh
# Simula a criação de um repositório em cada modelo (sem tocar no GitHub) e confere o resultado:
# estrutura de pastas, arquivos de comunidade, marcadores preenchidos e commit único.
# Uso: sh testes/integracoes/testar-criar-repositorio.sh [pasta-de-saída]
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script="$raiz/codigos-fontes/plugins/base/skills/github-criar-repositorio/criar-repositorio.sh"
saida=${1:-}
if [ -z "$saida" ]; then
  saida=$(mktemp -d)
  trap 'rm -rf "$saida"' EXIT
fi
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
existe() { [ -e "$1/$2" ] && echo sim || echo não; }

for tipo in generico curso-dotnet livro-quarto; do
  destino="$saida/$tipo"
  sh "$script" --nome "teste_$tipo" --descricao "teste" --tipo "$tipo" --destino "$destino" --simular >/dev/null 2>&1
  confere $? 0 "$tipo: simulação roda"

  for item in codigos-fontes documentacoes/registros-de-decisao-de-arquitetura/README.md \
    testes/unitarios testes/integracoes testes/arquiteturas \
    LICENSE README.md CLAUDE.md CHANGELOG.md CONTRIBUTING.md CODE_OF_CONDUCT.md SECURITY.md SUPPORT.md \
    .gitignore .github/CODEOWNERS .github/FUNDING.yml .github/pull_request_template.md \
    .github/workflows/changelog.yml .githooks/pre-push; do
    confere "$(existe "$destino" "$item")" sim "$tipo: $item"
  done

  restantes=$(find "$destino" -mindepth 1 -maxdepth 1 -exec basename {} \; | grep -Ev '^(\.[^.].*|[A-Z_]+\.md|LICENSE|codigos-fontes|documentacoes|testes)$' || true)
  confere "${restantes:-nenhuma}" nenhuma "$tipo: raiz só com codigos-fontes, documentacoes, testes e arquivos de raiz"
  confere "$(grep -rlE '\{\{[A-Z_]+\}\}' "$destino" --exclude-dir=.git | head -1)" "" "$tipo: marcadores preenchidos"
  confere "$(git -C "$destino" rev-list --count HEAD)" 1 "$tipo: commit único"
done

confere "$(existe "$saida/curso-dotnet" codigos-fontes/.gitignore)" sim "curso-dotnet: .gitignore do .NET em codigos-fontes/"
confere "$(existe "$saida/livro-quarto" codigos-fontes/_quarto.yml)" sim "livro-quarto: projeto Quarto em codigos-fontes/"
confere "$(grep -c 'pasta: codigos-fontes' "$saida/livro-quarto/.github/workflows/livro.yml")" 1 "livro-quarto: workflow aponta para codigos-fontes/"
confere "$(existe "$saida/livro-quarto" codigos-fontes/.gitkeep)" não "livro-quarto: sem .gitkeep em codigos-fontes/ com conteúdo"
confere "$(existe "$saida/generico" codigos-fontes/.gitkeep)" sim "generico: codigos-fontes/ vazio guarda o .gitkeep"
confere "$(grep -c -- '--enable-discussions=false' "$script")" 1 "repositório real nasce com o Discussions desligado"
confere "$(grep -c 'vulnerability-alerts"' "$script")" 1 "repositório real nasce com o Dependency graph ligado"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
