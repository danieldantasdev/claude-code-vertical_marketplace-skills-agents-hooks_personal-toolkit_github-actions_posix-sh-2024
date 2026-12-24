# Apoio durante a tarefa

- **Pergunta que responde:** que peças entram no meio de uma tarefa, e quem as chama?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/hooks/`
- **Última conferência:** 2026-12-23

Estas peças não são um passo fixo do caminho: entram quando a situação pede. O caminho em si está em [da tarefa ao release](da-tarefa-ao-release.md).

```mermaid
flowchart LR
    tarefa["Tarefa em andamento"] -.->|Daniel pede| impl["Agente implementador"]
    impl -.->|indica o que revisar| revisor["Agente revisor-de-codigo"]
    tarefa -.->|conversa longa| passagem["sessao-criar-passagem<br/>comentário na tarefa"]
    tarefa -->|antes do PR| diagramas["documentacao-criar-diagramas"]
    tarefa -.->|termo novo| glossario["documentacao-manter-glossario"]
    tarefa -.->|skill sugere antes do PR| revisor
    tarefa -.->|Daniel pede, em livro| texto["Agente revisor-de-texto"]
    tarefa -->|capítulo escrito| fatos["Agente verificador-de-fatos<br/>(previsto, #242)"]
    tarefa -->|muda comportamento| qa["github-planejar-qa<br/>antes do merge"]
    antes["Antes de existir a tarefa"] -.->|Daniel pede, em repositório antigo| diag["Agente diagnosticador-de-repositorio"]
    comando["Todo comando de terminal"] --> hooks[["Hooks: barram coautoria, rodapé,<br/>no-verify, token e push na main"]]
```

**Legenda:** Seta cheia: o texto da skill manda seguir. Seta pontilhada: a skill só sugere, ou é o Daniel que pede (o rótulo diz qual). Borda tracejada: o Daniel decide ou pede. Barras laterais: automático, sem ninguém chamar. "Previsto", com o número da tarefa, marca o agente que ainda não existe. Os agentes trabalham em contexto novo e devolvem um relatório: não conversam entre si nem fazem commit. A skill `documentacao-criar-diagramas` só se aplica a repositório com `documentacoes/diagramas/`. O `revisor-de-texto` não é citado por nenhuma skill.
