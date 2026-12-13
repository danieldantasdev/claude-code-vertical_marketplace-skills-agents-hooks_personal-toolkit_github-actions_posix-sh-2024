# ADR009: modelos separados do que é do repositório central

- **Situação:** Aceito
- **Data:** 2026-12-13
- **Tarefa:** #63

## Contexto

Em `.github/` ficavam misturados o que é deste repositório (o `ci.yml`, os modelos de issue e de PR) e o que é modelo para os outros (`livro-quarto.yml`, `ci-dotnet.yml`, `ci-node.yml` e o `changelog.yml`, que fazia os dois papéis). Os arquivos copiados para repositórios novos ficavam escondidos em `codigos-fontes/plugins/base/skills/github-criar-repositorio/modelos/`. O Daniel pediu uma pasta de modelos com subpastas por categoria e tecnologia (comum, backend/dotnet, frontend/node, livro/quarto), para crescer com novas linguagens.

Duas restrições:

- O GitHub só aceita workflow reutilizável em `.github/workflows/`, sem subpastas.
- O plugin instalado só enxerga a pasta do plugin (`codigos-fontes/plugins/base`), então uma pasta `modelos/` na raiz não chegaria à skill fora deste clone, além de ir contra o ADR002.

## Opções consideradas

1. **`modelos/` dentro do plugin e prefixo `modelo-` nos reutilizáveis:** os modelos de repositório ficam visíveis no plugin, e os reutilizáveis se distinguem pelo nome. Renomear os workflows muda o `uses:` de quem chama.
2. **`modelos/` na raiz:** mais à vista, mas quebra a skill no plugin instalado e muda o ADR002.
3. **Só mover os modelos, sem renomear os workflows:** não quebra quem chama, mas `.github/workflows` continua misturado.

## Decisão

Opção 1, escolhida pelo Daniel.

- Modelos de repositório em `codigos-fontes/plugins/base/modelos/`: `comum/`, a base de todo repositório, e os tipos em `categoria/tecnologia`: `backend/dotnet/` (antes `curso-dotnet`), `frontend/node/` (novo) e `livro/quarto/` (antes `livro-quarto`). O tipo `generico`, que era uma pasta vazia, sai: sem `--tipo`, o repositório recebe só o `comum`. Os rótulos de área que eram do `generico` (código, ci, documentação) passam para os comuns. Uma linguagem nova entra como mais uma pasta, como `backend/go/`, e o `--tipo` usa o mesmo caminho. Os workflows reutilizáveis não podem seguir essa árvore, porque o GitHub não aceita subpasta em `.github/workflows/`; por isso ficam `modelo-<categoria>-<tecnologia>.yml`, como `modelo-livro-quarto.yml`.
- Todo workflow reutilizável se chama `modelo-<nome>.yml` e só tem o gatilho `workflow_call`. O que não tem o prefixo é deste repositório.
- O `changelog.yml` daqui passa a ser um workflow fino que chama o `modelo-changelog.yml` local, igual aos repositórios gerados.

## Consequências

- Mudança incompatível para quem chama: versão 2.0.0 e tag `v2`. A `v1` fica onde está (1.15.0), com os nomes antigos, então quem chama `@v1` não quebra.
- Os modelos gerados chamam `modelo-*.yml@v2`.
- O teste de arquitetura recusa reutilizável sem o prefixo, `modelo-` com outro gatilho e pasta `modelos/` dentro das skills.
- Rótulos, tópicos e licenças continuam em `skills/github-criar-repositorio/` (`rotulos/`, `topicos/`, `licencas/`), porque são parâmetros do script, não arquivos do repositório novo.
