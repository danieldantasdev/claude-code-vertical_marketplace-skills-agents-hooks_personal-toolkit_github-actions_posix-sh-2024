# Status da tarefa

- **Pergunta que responde:** por que estados uma tarefa passa no Project, e qual skill move cada um?
- **Tipo:** estados
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/github-criar-tarefa/`, `codigos-fontes/plugins/base/skills/git-criar-branch/`, `codigos-fontes/plugins/base/skills/github-criar-pr/`, `codigos-fontes/plugins/base/skills/github-mesclar-pr/`
- **Última conferência:** 2026-12-26

```mermaid
stateDiagram-v2
    direction LR
    [*] --> AFazer: github-criar-tarefa
    AFazer: A fazer
    EmAndamento: Em andamento
    EmRevisao: Em revisão
    Concluido: Concluído
    AFazer --> EmAndamento: git-criar-branch
    EmAndamento --> EmRevisao: github-criar-pr
    EmRevisao --> Concluido: github-mesclar-pr
    Concluido --> [*]
```

**Legenda:** cada seta traz a skill que faz a passagem. O PR entra no Project junto com a tarefa e os dois ficam em "Em revisão" e depois em "Concluído". As skills só movem para frente: uma correção depois de CI vermelho ou de revisão continua em "Em revisão". O PR que só faz parte da tarefa (`Refs #N`), como o do arquivo da spec, não a move: ela segue em "Em andamento" até o PR que a conclui.
