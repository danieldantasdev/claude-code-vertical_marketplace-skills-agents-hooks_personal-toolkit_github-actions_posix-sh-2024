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

for tipo in comum backend/dotnet frontend/node livro/quarto; do
  destino="$saida/$tipo"
  if [ "$tipo" = comum ]; then opcao_tipo=""; else opcao_tipo="--tipo $tipo"; fi
  # shellcheck disable=SC2086 # opcao_tipo vazio some de propósito
  sh "$script" --nome "teste_$(printf %s "$tipo" | tr / -)" --descricao "teste" $opcao_tipo --destino "$destino" --visibilidade privado --simular >/dev/null 2>&1
  confere $? 0 "$tipo: simulação roda"

  for item in codigos-fontes documentacoes/registros-de-decisao-de-arquitetura/README.md \
    documentacoes/glossario.md PADROES.md \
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

  # Workflows finos: cada um só chama o repositório central pela tag v2 (ADR008 e ADR009)
  for wf in "$destino"/.github/workflows/*.yml; do
    nome_wf="$tipo: $(basename "$wf")"
    usos=$(grep -cE '^ +uses:' "$wf" || true)
    usos_v2=$(grep -cE '^ +uses: danieldantasdev/claude-code-vertical_[^/]+/\.github/workflows/modelo-[a-z-]+\.yml@v2$' "$wf" || true)
    confere "$( [ "$usos" -ge 1 ] && [ "$usos" -eq "$usos_v2" ] && echo sim || echo não)" sim "$nome_wf só chama modelo- do repositório central pela tag v2"
    confere "$(grep -cE '^ +(runs-on|steps):' "$wf" || true)" 0 "$nome_wf sem passos copiados"
  done
done

for tipo in comum backend/dotnet frontend/node livro/quarto; do
  confere "$(existe "$saida/$tipo" .github/workflows/publicar.yml)" sim "$tipo: publicar.yml (CD) depois do merge na main"
done
confere "$(grep -c 'modelo-ci-dotnet.yml@v2' "$saida/backend/dotnet/.github/workflows/ci.yml")" 1 "backend/dotnet: ci.yml chama o modelo-ci-dotnet.yml"
confere "$(grep -c 'caminho: codigos-fontes' "$saida/backend/dotnet/.github/workflows/ci.yml")" 1 "backend/dotnet: CI em codigos-fontes/"
confere "$(grep -c 'modelo-ci-node.yml@v2' "$saida/frontend/node/.github/workflows/ci.yml")" 1 "frontend/node: ci.yml chama o modelo-ci-node.yml"
confere "$(grep -c 'pasta: codigos-fontes' "$saida/frontend/node/.github/workflows/ci.yml")" 1 "frontend/node: CI em codigos-fontes/"
confere "$(existe "$saida/comum" .github/workflows/ci.yml)" não "sem tipo: sem CI de linguagem"
confere "$(existe "$saida/livro/quarto" .github/workflows/ci.yml)" não "livro/quarto: sem CI de linguagem (o livro.yml faz o build)"

# Rótulos: área: código e área: ci não são comuns; vêm do tipo ou do sem-tipo
rotulos="$(dirname "$script")/rotulos"
area() { cut -f1 "$rotulos/$1.tsv" | grep -cx "área: $2" || true; }
confere "$(area comum código)$(area comum ci)" 00 "comuns sem área: código nem área: ci"
confere "$(area comum documentação)" 1 "comuns com área: documentação (rótulo da tarefa inicial)"
confere "$(area sem-tipo código)$(area sem-tipo ci)" 11 "sem-tipo com área: código e área: ci"
confere "$(area livro/quarto ci)" 0 "livro/quarto sem área: ci"
for tipo in backend/dotnet frontend/node; do
  confere "$(area "$tipo" código)$(area "$tipo" ci)$(area "$tipo" testes)" 111 "$tipo com área: código, ci e testes"
done
# shellcheck disable=SC2016 # o ${tipo:-sem-tipo} é texto procurado no script, não deve expandir aqui
confere "$(grep -c '"${tipo:-sem-tipo}"' "$script")" 1 "repositório sem --tipo recebe os rótulos sem-tipo"
confere "$(grep -c 'modelo-livro-quarto.yml@v2' "$saida/livro/quarto/.github/workflows/publicar.yml")" 1 "livro/quarto: publicar.yml gera o EPUB e o PDF do release"
confere "$(grep -c 'tags:' "$saida/livro/quarto/.github/workflows/livro.yml" || true)" 0 "livro/quarto: livro.yml só roda nos PRs"
confere "$(grep -c 'modelo-verificar-links.yml@v2' "$saida/livro/quarto/.github/workflows/verificar-links.yml")" 1 "livro/quarto: verificar-links.yml chama o modelo de verificação"
confere "$(grep -c 'pull_request' "$saida/livro/quarto/.github/workflows/verificar-links.yml" || true)" 0 "livro/quarto: verificar-links.yml nunca roda em PR"
confere "$(grep -c -E 'schedule:|workflow_dispatch:' "$saida/livro/quarto/.github/workflows/verificar-links.yml")" 2 "livro/quarto: verificar-links.yml roda por agenda e à mão"
confere "$(existe "$saida/backend/dotnet" codigos-fontes/.gitignore)" sim "backend/dotnet: .gitignore do .NET em codigos-fontes/"
confere "$(grep -c '^node_modules/$' "$saida/frontend/node/codigos-fontes/.gitignore")" 1 "frontend/node: .gitignore do Node em codigos-fontes/"
confere "$(existe "$saida/livro/quarto" codigos-fontes/_quarto.yml)" sim "livro/quarto: projeto Quarto em codigos-fontes/"
confere "$(grep -c 'pasta: codigos-fontes' "$saida/livro/quarto/.github/workflows/livro.yml")" 2 "livro/quarto: os dois jobs do workflow apontam para codigos-fontes/"
confere "$(grep -c 'modelo-testes-livro.yml@v2' "$saida/livro/quarto/.github/workflows/livro.yml")" 1 "livro/quarto: livro.yml chama o modelo de testes"
confere "$(existe "$saida/livro/quarto" codigos-fontes/.gitkeep)" não "livro/quarto: sem .gitkeep em codigos-fontes/ com conteúdo"
confere "$(grep -c '^## Diagramas$' "$saida/livro/quarto/PADROES.md")" 1 "livro/quarto: PADROES.md traz uma só seção Diagramas"
confere "$(grep -c '^## Diagramas do livro$' "$saida/livro/quarto/PADROES.md")" 1 "livro/quarto: PADROES.md traz a seção Diagramas do livro"
confere "$(grep -c '^## Portas sem volta' "$saida/livro/quarto/PADROES.md")" 1 "livro/quarto: PADROES.md mantém o texto do modelo comum"
confere "$(grep -c '^| Diagrama de contêineres' "$saida/livro/quarto/documentacoes/glossario.md")" 1 "livro/quarto: glossário traz os termos de diagrama"
confere "$(existe "$saida/livro/quarto" documentacoes/diagramas/README.md)" sim "livro/quarto: índice de diagramas"
confere "$(existe "$saida/livro/quarto" padroes.extra)$(existe "$saida/livro/quarto" glossario.extra)" nãonão "livro/quarto: arquivos .extra não ficam no repositório"
confere "$(grep -c 'Diagramas conferidos' "$saida/livro/quarto/.github/pull_request_template.md")" 1 "livro/quarto: modelo de PR traz Diagramas conferidos"
confere "$(grep -c '^## Diagramas$' "$saida/comum/PADROES.md" || true)" 1 "sem tipo: PADROES.md traz a seção Diagramas"
confere "$(existe "$saida/comum" documentacoes/diagramas/README.md)" sim "sem tipo: índice de diagramas"
confere "$(existe "$saida/comum" codigos-fontes/.gitkeep)" sim "sem tipo: codigos-fontes/ vazio guarda o .gitkeep"
confere "$(sh "$script" --nome teste_tipo_comum --descricao teste --tipo comum --destino "$saida/tipo-comum" --visibilidade privado --simular >/dev/null 2>&1 && echo aceita || echo recusa)" recusa "--tipo comum: recusa"
confere "$(existe "$(dirname "$script")/../../modelos" generico)" não "sem a pasta generico/"
for invalido in backend generico ../modelos/comum backend/dotnet/x; do
  confere "$(sh "$script" --nome teste_invalido --descricao teste --tipo "$invalido" --destino "$saida/invalido" --visibilidade privado --simular >/dev/null 2>&1 && echo aceita || echo recusa)" recusa "--tipo $invalido: recusa"
done
confere "$(grep -c -- '--enable-discussions=false' "$script")" 1 "repositório real nasce com o Discussions desligado"

# Visibilidade: licença padrão, troca pela --licenca e parâmetro obrigatório
simula() {
  caso=$1; shift
  if sh "$script" --nome "teste_$caso" --descricao "teste" --destino "$saida/vis-$caso" --simular "$@" >/dev/null 2>&1; then echo 0; else echo 1; fi
}
primeira_linha() { head -1 "$saida/vis-$1/LICENSE" 2>/dev/null || echo sem-licenca; }
confere "$(simula publico --visibilidade publico)" 0 "público: simulação roda"
confere "$(grep -c "GNU AFFERO GENERAL PUBLIC LICENSE" "$saida/vis-publico/LICENSE")" 1 "público: AGPL-3.0 por padrão"
confere "$(cmp -s "$saida/vis-publico/LICENSE" "$(dirname "$script")/licencas/agpl-3.0.txt" && echo igual || echo diferente)" igual "público: texto oficial da AGPL-3.0, sem modificações"
confere "$(simula livro --visibilidade publico --tipo livro/quarto)" 0 "livro público: simulação roda"
confere "$(grep -c "Todos os direitos reservados" "$saida/vis-livro/LICENSE")" 1 "livro público: todos os direitos reservados por padrão"
confere "$(simula mit --visibilidade publico --licenca mit)" 0 "público com --licenca mit: simulação roda"
confere "$(primeira_linha mit)" "MIT License" "--licenca mit continua disponível"
confere "$(simula privado --visibilidade privado)" 0 "privado: simulação roda"
confere "$(grep -c "Todos os direitos reservados" "$saida/vis-privado/LICENSE")" 1 "privado: todos os direitos reservados por padrão"
confere "$(simula troca --visibilidade publico --licenca reservados)" 0 "público com --licenca reservados: simulação roda"
confere "$(grep -c "Todos os direitos reservados" "$saida/vis-troca/LICENSE")" 1 "--licenca troca a licença padrão"
confere "$(simula sem)" 1 "sem --visibilidade: recusa"
confere "$(simula errada --visibilidade interno)" 1 "visibilidade desconhecida: recusa"
confere "$(grep -c 'aplicar-protecao.sh' "$script")" 1 "ruleset aplicado só num lugar do script"
# shellcheck disable=SC2016 # o $visibilidade é texto procurado no script, não deve expandir aqui
confere "$(grep -A1 'if \[ "$visibilidade" = publico \]; then$' "$script" | grep -c aplicar-protecao)" 1 "ruleset só para repositório público"
confere "$(grep -c 'vulnerability-alerts"' "$script")" 1 "repositório real nasce com o Dependency graph ligado"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
