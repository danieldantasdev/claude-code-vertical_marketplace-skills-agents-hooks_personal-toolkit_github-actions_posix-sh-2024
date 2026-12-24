# Fluxo de ponta a ponta

- **Pergunta que responde:** por onde uma mudança entra, em repositório novo ou existente, e que caminho percorre até o release?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/hooks/`, `.github/workflows/publicar.yml`
- **Última conferência:** 2026-12-24

Este é o mapa. Cada parte tem o seu desenho de detalhe:

- repositório novo: [do repositório vazio à primeira tarefa](do-repositorio-vazio-a-primeira-tarefa.md);
- livro novo de uma saga: [do tema às tarefas do livro](do-tema-as-tarefas-do-livro.md) e [do capítulo ao livro publicado](do-capitulo-ao-livro.md);
- repositório existente: [adoção de um repositório existente](adocao-de-repositorio-existente.md);
- o que acontece antes de existir a tarefa: [caminhos até a tarefa](caminhos-ate-a-tarefa.md);
- da tarefa ao release, passo a passo: [da tarefa ao release](da-tarefa-ao-release.md) e [ciclo de uma tarefa](../sequencias/ciclo-de-uma-tarefa-com-hooks-e-agentes.md);
- as peças que entram no meio do caminho: [apoio durante a tarefa](apoio-durante-a-tarefa.md);
- agentes, loop e retrospectiva: [agentes e retrospectiva no fluxo](agentes-e-retrospectiva-no-fluxo.md);
- que skill chama cada skill e cada agente: [quem chama cada skill e cada agente](quem-chama-cada-skill-e-agente.md).

```mermaid
flowchart TD
    livro{{"Livro novo de uma saga"}} -->|Daniel escolhe o volume| saga["sessao-organizar-saga<br/>(prevista, #239)"]
    saga -->|cria o repositório| criar
    criar -->|livro: a sessão do volume planeja| planejar["livro-planejar-volume<br/>(prevista, #244)<br/>spec aprovada pelo Daniel"]
    planejar -->|uma tarefa por capítulo| tarefa
    novo{{"Repositório novo"}} -->|Daniel pede| criar["github-criar-repositorio<br/>kit, Project, milestone e tarefa 1"]
    existente{{"Repositório existente"}} -->|Daniel abre a sessão| hooks[["Hooks do plugin passam a valer"]]
    existente -.->|Daniel pede| adotar["github-adotar-repositorio<br/>kit sem sobrescrever"]
    adotar --> tarefa
    adotar -.->|skill oferece| diag["Agente diagnosticador-de-repositorio<br/>propõe tarefas"]
    diag -.->|Daniel escolhe| tarefa
    existente -.->|Daniel pede o diagnóstico| diag
    criar -->|a tarefa 1 já nasce pronta| tarefa["Tarefa no Project<br/>github-criar-tarefa"]
    hooks --> caminhos["Caminhos até a tarefa"]
    caminhos --> tarefa
    tarefa -.->|Daniel pede| branch["git-criar-branch"]
    branch -.->|Daniel pede| commit["Mudança e git-criar-commit"]
    commit -.->|Daniel pede| pr["github-criar-pr"]
    pr -.->|Daniel pede| merge["github-mesclar-pr"]
    merge --> publicar[["publicar: tag e release,<br/>se a versão fechou"]]
    publicar -.->|skill sugere| retro["github-fazer-retrospectiva"]
    retro -->|correção aceita| tarefa

    classDef humano stroke-dasharray: 5 5
    class novo,existente,livro humano
```

**Legenda:** Seta cheia: o texto da skill manda seguir. Seta pontilhada: a skill só sugere, ou é o Daniel que pede (o rótulo diz qual). Borda tracejada: o Daniel decide ou pede. Barras laterais: automático, sem ninguém chamar. O hexágono é o ponto de partida. "Prevista", com o número da tarefa, marca a peça que ainda não existe. O livro novo usa a mesma criação de repositório e o mesmo caminho da tarefa ao release; o que ele acrescenta é o planejamento antes, as verificações de fatos e de matemática em cada capítulo e a revisão do livro inteiro antes da leitura final. A adoção do padrão num repositório existente é pedida pelo Daniel; sem ela, a `github-criar-tarefa` cria o Project e os rótulos se faltarem, o resto do kit não é aplicado e, sem o workflow `publicar`, o release não sai sozinho.
