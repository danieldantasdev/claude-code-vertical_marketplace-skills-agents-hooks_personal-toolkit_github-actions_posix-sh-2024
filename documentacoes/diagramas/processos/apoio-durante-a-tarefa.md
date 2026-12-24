# Apoio durante a tarefa

- **Pergunta que responde:** que peças entram no meio de uma tarefa, e quem as chama?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/hooks/`
- **Última conferência:** 2026-12-24

Estas peças não são um passo fixo do caminho: entram quando a situação pede. O caminho em si está em [da tarefa ao release](da-tarefa-ao-release.md), e a lista de todas as skills e agentes, com quem chama cada um, em [quem chama cada skill e cada agente](quem-chama-cada-skill-e-agente.md).

```mermaid
flowchart LR
    tarefa["Tarefa em andamento"] -.->|"oferecido em execução: autônoma"| impl["Agente implementador"]
    impl -.->|indica o que revisar| revisor["Agente revisor-de-codigo"]
    tarefa -.->|"oferecida ao terminar a tarefa, se a conversa<br/>já foi resumida, ou ao mudar de sessão"| continuar{"Daniel quer<br/>outra sessão?"}
    continuar -->|sim| passagem["sessao-criar-passagem<br/>comentário na tarefa"]
    passagem --> nova["Sessão seguinte aberta,<br/>com o mesmo nome"]
    nova -.->|"só com o sim do Daniel"| arquivar["Sessão antiga arquivada"]
    continuar -->|não| segue["Segue na mesma sessão"]
    tarefa -->|bugfix ou hotfix| erro["codigo-diagnosticar-erro<br/>teste, causa e correção"]
    tarefa -->|antes do PR| diagramas["documentacao-criar-diagramas"]
    tarefa -->|"termo novo ou trocado, antes do PR"| glossario["documentacao-manter-glossario"]
    tarefa -->|"antes do PR, salvo mudança mínima"| revisor
    tarefa -.->|"3º em livro, hoje o Daniel pede<br/>(obrigatório previsto, #243)"| texto["Agente revisor-de-texto"]
    tarefa -->|"1º, texto do livro mudou (previsto, #243)"| fatos["Agente verificador-de-fatos<br/>(previsto, #242)"]
    tarefa -->|"2º, matemática mudou (previsto, #243)"| contas["Agente verificador-de-matematica<br/>(previsto, #252)"]
    tarefa -->|muda comportamento| qa["github-planejar-qa<br/>sem o plano, não há merge"]
    antes["Antes de existir a tarefa"] -.->|Daniel pede, em repositório antigo| diag["Agente diagnosticador-de-repositorio"]
    comando["Todo comando de terminal"] --> hooks[["Hooks: barram coautoria, rodapé,<br/>no-verify, token e push na main"]]
```

**Legenda:** Seta cheia: o texto da skill manda seguir. Seta pontilhada: a skill só sugere, ou é o Daniel que pede (o rótulo diz qual). Losango: o Daniel decide. Barras laterais: automático, sem ninguém chamar. "Previsto", com o número da tarefa, marca o agente ou a ligação que ainda não existe. Ficou de fora o `revisor-do-livro-inteiro` (previsto, #254), que entra uma vez por livro, na tarefa de leitura final. A troca de sessão, passo a passo, está em [da sessão longa à sessão seguinte](../sequencias/da-sessao-longa-a-sessao-seguinte.md). Os agentes trabalham em contexto novo e devolvem um relatório: não conversam entre si nem fazem commit. A skill `documentacao-criar-diagramas` só se aplica a repositório com `documentacoes/diagramas/`. Hoje o `revisor-de-texto` não é citado por nenhuma skill; a tarefa #243 o torna obrigatório em PR que muda texto do livro (`.qmd`), depois dos verificadores (o de matemática, só quando houver). O `revisor-de-codigo` vem por último e é obrigatório em toda mudança que não seja mínima.
