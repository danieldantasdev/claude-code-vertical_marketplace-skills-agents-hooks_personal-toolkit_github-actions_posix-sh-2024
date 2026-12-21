# ADR008: workflows dos repositórios chamam o repositório central

- **Situação:** Aceito
- **Data:** 2026-12-13
- **Tarefa:** #60

## Contexto

No teste da skill `github-criar-repositorio`, o `changelog.yml` dos repositórios gerados era uma cópia inteira do `changelog.yml` deste repositório. Com cópia, uma correção feita aqui não chega aos repositórios que já existem: cada um precisa ser editado à mão. O modelo de livro já fazia diferente, com um `livro.yml` que só chama o `livro-quarto.yml@v1` daqui. O Daniel quer o padrão dos templates do Azure Pipelines (um YAML que aponta para outro) em tudo o que der.

## Opções consideradas

1. **Copiar os workflows:** cada repositório fica independente, mas as correções não se propagam.
2. **Workflows reutilizáveis (`workflow_call`) chamados pela tag `v1`:** o repositório gerado só tem o gatilho e o `uses:`. Funciona em repositório público e privado, porque este repositório é público (ADR003). Uma correção chega a todos quando a tag `v1` é movida (skill `github-mesclar-pr`).
3. **Composite actions:** reaproveitam passos, não o job inteiro. Ficam para quando um repositório precisar misturar passos próprios com passos daqui.

## Decisão

Opção 2. Todo workflow que o modelo gera é fino: gatilho, permissões e um job com `uses: <este repositório>/.github/workflows/<arquivo>.yml@v1`. O teste de integração recusa workflow gerado com `runs-on` ou `steps`.

## Consequências

- Parâmetro novo num workflow reutilizável entra sempre com valor padrão, para não quebrar quem já chama.
- Mudança incompatível vai para uma tag `v2`, e os repositórios migram quando quiserem.
- O `changelog.yml` daqui tinha os dois gatilhos (`pull_request` e `workflow_call`). Desde o ADR009, o reutilizável é o `modelo-changelog.yml`, e o `changelog.yml` daqui só o chama, como nos outros repositórios.
- O que o GitHub não deixa herdar de outro repositório continua copiado pelo modelo:
  - `.githooks/pre-push`: o git não baixa hooks; o clone liga a pasta com `core.hooksPath`.
  - `.github/CODEOWNERS`, `LICENSE`, `.gitignore`, `.editorconfig` e `.gitattributes`: o GitHub e o git só leem o arquivo do próprio repositório.
  - `.github/dependabot.yml`: não tem herança nem chamada a outro repositório.
  - Rulesets: numa conta pessoal não há ruleset da conta (só em organização); o `aplicar-protecao.sh` aplica um por repositório.
- Os modelos de issue e de PR e os arquivos de comunidade (`CONTRIBUTING.md`, `SECURITY.md`, `SUPPORT.md`, `CODE_OF_CONDUCT.md`, `FUNDING.yml`) poderiam vir de um repositório público `danieldantasdev/.github`, que o GitHub usa como padrão de todos os repositórios da conta. Não foi feito aqui: exige um repositório novo e tira esses arquivos de dentro de cada repositório. Fica para outra decisão.

## Atualização (2026-12-21)

A tag principal passou a ser a `v2`, como a seção "Consequências" previa: a `v2.0.0` saiu em 2026-12-13, no mesmo dia deste ADR, e os workflows dos repositórios novos chamam `...@v2`. Onde este texto diz `@v1`, leia a tag principal do repositório central (hoje `v2`). Os arquivos chamados também ganharam o prefixo `modelo-` (ADR009): onde este texto diz `livro-quarto.yml`, o arquivo de hoje é `modelo-livro-quarto.yml`. A decisão, workflows finos que chamam os do repositório central pela tag principal, continua valendo.
