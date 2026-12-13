# ADR010: publicação automática depois do merge

- **Situação:** Aceito
- **Data:** 2026-12-13
- **Tarefa:** #65

## Contexto

A tag `vX.Y.Z`, o release, a tag principal (`v1`, `v2`) e o fechamento da milestone eram feitos à mão, pela skill `github-mesclar-pr`, depois do merge. Funcionava, mas dependia de alguém rodar os comandos e não existia nos repositórios gerados. O Daniel pediu CD.

Uma restrição do GitHub: uma tag criada no Actions com o `GITHUB_TOKEN` não dispara outros workflows. Um build disparado por `push: tags` não rodaria depois da tag criada pelo CD.

## Opções consideradas

1. **Continuar à mão:** sem mudança, mas depende de pessoa e não chega aos repositórios gerados.
2. **Release a partir dos commits (como o release-please):** gera a versão pelos commits, mas troca o CHANGELOG escrito para quem usa por um gerado, e o padrão do Daniel é fechar a versão no CHANGELOG.
3. **Workflow que publica a versão já fechada no CHANGELOG:** a decisão de versão continua no PR (`changelog-versao --fechar`), e o merge publica sozinho.

## Decisão

Opção 3. O workflow reutilizável `modelo-publicar.yml` roda o comando `versao-publicar` depois de cada push na branch padrão: se a primeira versão fechada no CHANGELOG não tem tag, cria a tag anotada, o release com as notas da seção, fecha a milestone e, se pedido, move a tag principal. Sem versão nova, não faz nada. No livro, o `publicar.yml` chama o `modelo-livro-quarto.yml` no mesmo workflow, depois da tag, em vez de depender de `push: tags`.

## Consequências

- Todo repositório novo nasce com `publicar.yml`; o repositório central usa o próprio, que pega o `versao-publicar` do commit do merge e move a tag `v2`.
- O workflow precisa de `contents: write` e `issues: write`.
- A skill `github-mesclar-pr` só confere a execução; o comando à mão fica como último recurso e não repete o que já foi feito.
- O comando vem do repositório central pela ref `v2` (`ref-central`), então uma correção nele chega aos repositórios quando a tag `v2` é movida.
