# Da tarefa ao release

- **Pergunta que responde:** que passos uma mudança percorre, da ideia ao release, e onde o Daniel decide?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `.github/workflows/publicar.yml`, `.github/workflows/modelo-publicar.yml`, `codigos-fontes/plugins/base/bin/plugin-atualizar`
- **Última conferência:** 2027-01-02

Este desenho começa com o repositório pronto. O planejamento de um livro inteiro, antes das tarefas de capítulo, está em [do tema às tarefas do livro](do-tema-as-tarefas-do-livro.md). O que vem antes está em [do repositório vazio à primeira tarefa](do-repositorio-vazio-a-primeira-tarefa.md); a conversa entre o Daniel, o Claude Code, as skills, os hooks e os agentes está em [ciclo de uma tarefa](../sequencias/ciclo-de-uma-tarefa-com-hooks-e-agentes.md), e o que cada hook bloqueia, em [hooks por momento](hooks-por-momento.md).

```mermaid
flowchart TD
    ideia(["Ideia ou problema"]) --> grande{"Mudança grande?"}
    grande -->|sim| entrevista["Entrevista e spec<br/>alinhamento-entrevistar-mudanca e github-criar-spec"]
    grande -->|não| tarefa["Tarefa no Project<br/>github-criar-tarefa"]
    entrevista --> tarefa
    tarefa --> branch["Branch<br/>git-criar-branch"]
    branch --> codigo["Mudança com testes<br/>e documentação"]
    codigo --> commit["Commit<br/>git-criar-commit"]
    commit --> pr["Itens da tarefa conferidos,<br/>revisão de código e<br/>pull request com Closes<br/>github-criar-pr"]
    pr --> ci{"CI passa?"}
    ci -->|não| codigo
    ci -->|sim| conferencia{{"Daniel confere e pede o merge"}}
    conferencia --> merge["Merge e limpeza<br/>github-mesclar-pr"]
    merge --> ultima{"Última tarefa<br/>da milestone?"}
    ultima -->|não| fim(["Tarefa concluída"])
    ultima -->|sim| versao["Versão fechada no CHANGELOG<br/>e no número do plugin, com a<br/>porta sem volta marcada no PR,<br/>antes do merge"]
    versao --> publicar["Workflow publicar<br/>tag, release e milestone fechada"]
    publicar --> central{"Repositório<br/>central?"}
    central -->|não| fim
    central -->|sim| atualizar["Plugin atualizado na máquina<br/>plugin-atualizar"]
    atualizar --> fim

    classDef humano stroke-dasharray: 5 5
    class conferencia humano
```

**Legenda:** a spec é um arquivo de `documentacoes/especificacoes/`, que entra num PR próprio antes das tarefas e é atualizado com a documentação quando o comportamento muda. Losango é decisão e o hexágono tracejado é o ponto em que só o Daniel decide: nenhum merge acontece sem o pedido dele. Ficaram fora do desenho a decisão que a tarefa deixa para ele, perguntada à parte antes de gravar o que depende dela, e a conferência que um PR deixa para outra tarefa, posta na lista dela antes de o PR abrir. O fechamento da versão entra na branch do último PR da milestone, antes do merge, porque a `main` não aceita commit direto; o número do plugin só muda no repositório que publica um. No repositório central, o `plugin-atualizar` roda depois do release, para a máquina do Daniel pegar a versão nova do plugin; as sessões abertas só a pegam ao reiniciar. Os livros seguem o mesmo processo, com o EPUB e o PDF anexados ao release (diagrama próprio de cada livro).
