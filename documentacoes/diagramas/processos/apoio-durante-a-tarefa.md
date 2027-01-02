# Apoio durante a tarefa

- **Pergunta que responde:** que peças entram no meio de uma tarefa, e quem as chama?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/hooks/`
- **Última conferência:** 2027-01-02

Estas peças não são um passo fixo do caminho: entram quando a situação pede. O caminho em si está em [da tarefa ao release](da-tarefa-ao-release.md), e a lista de todas as skills e agentes, com quem chama cada um, em [quem chama cada skill e cada agente](quem-chama-cada-skill-e-agente.md).

```mermaid
flowchart LR
    tarefa["Tarefa em andamento"] -.->|"oferecido em execução: autônoma"| impl["Agente implementador"]
    impl -.->|indica o que revisar| revisor["Agente revisor-de-codigo"]
    tarefa -.->|"oferecida ao terminar a tarefa, se a conversa<br/>já foi resumida, ou ao mudar de sessão"| continuar{"Daniel quer uma<br/>conversa limpa?"}
    continuar -->|sim| passagem["sessao-criar-passagem<br/>comentário na tarefa"]
    passagem -->|"sessão de livro ou aninhada"| limpar["Mesma sessão,<br/>depois do /clear"]
    passagem -->|demais sessões| nova["Sessão seguinte aberta,<br/>com o mesmo nome"]
    nova -.->|"só com o sim do Daniel"| arquivar["Sessão antiga arquivada"]
    continuar -->|não| segue["Segue na mesma conversa"]
    tarefa -->|bugfix ou hotfix| erro["codigo-diagnosticar-erro<br/>teste, causa e correção"]
    tarefa -->|"antes do PR, salvo só conteúdo de livro"| diagramas["documentacao-criar-diagramas"]
    tarefa -->|"termo novo ou trocado, ou glossário mudado, antes do PR"| glossario["documentacao-manter-glossario"]
    tarefa -->|"antes do PR, salvo mudança mínima"| revisor
    tarefa -->|"3º, texto, figura ou referência mudou"| texto["Agente revisor-de-texto"]
    tarefa -->|"1º, texto, figura ou referência mudou"| fatos["Agente verificador-de-fatos"]
    tarefa -->|"2º, matemática mudou"| contas["Agente verificador-de-matematica"]
    tarefa -->|"muda comportamento, antes do ensaio"| qa["github-planejar-qa<br/>sem o plano, não há merge"]
    antes["Antes de existir a tarefa"] -.->|Daniel pede, em repositório antigo| diag["Agente diagnosticador-de-repositorio"]
    comando["Todo comando de terminal"] --> hooks[["Hooks: barram coautoria, rodapé,<br/>no-verify, token, push na main<br/>e merge sem a skill; avisam da<br/>skill não chamada no commit e no PR"]]
```

**Legenda:** Seta cheia: o texto da skill manda seguir. Seta pontilhada: a skill só sugere, ou é o Daniel que pede (o rótulo diz qual). Losango: o Daniel decide. Barras laterais: automático, sem ninguém chamar. Ficou de fora o `revisor-do-livro-inteiro`, que entra uma vez por livro, na tarefa de leitura final. A troca de sessão, passo a passo, está em [da sessão longa à sessão seguinte](../sequencias/da-sessao-longa-a-sessao-seguinte.md). Os agentes trabalham em contexto novo e devolvem um relatório: não conversam entre si nem fazem commit. A skill `documentacao-criar-diagramas` só se aplica a repositório com `documentacoes/diagramas/`; no PR que só acrescenta ou altera conteúdo de livro, a sessão abre os diagramas da lista sem chamá-la, e só a chama se o desenho muda ou há dúvida. Em PR que muda texto do livro (`.qmd`), salvo mudança mínima, a `github-criar-pr` roda o `verificador-de-fatos`, o `verificador-de-matematica` (se a matemática mudou) e o `revisor-de-texto`, nesta ordem. O `revisor-de-codigo` vem por último e é obrigatório em toda mudança que não seja mínima.
