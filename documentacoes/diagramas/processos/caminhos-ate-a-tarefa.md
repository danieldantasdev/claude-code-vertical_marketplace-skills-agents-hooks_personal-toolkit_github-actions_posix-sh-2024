# Caminhos até a tarefa

- **Pergunta que responde:** como um pedido vago, grande ou um erro vira tarefa, e onde entram o protótipo, o glossário e o registro de decisão?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/alinhamento-entrevistar-mudanca/`, `codigos-fontes/plugins/base/skills/alinhamento-criar-prototipo/`, `codigos-fontes/plugins/base/skills/github-criar-spec/`, `codigos-fontes/plugins/base/skills/codigo-diagnosticar-erro/`, `codigos-fontes/plugins/base/skills/documentacao-manter-glossario/`, `codigos-fontes/plugins/base/skills/github-criar-tarefa/`, `codigos-fontes/plugins/base/agents/diagnosticador-de-repositorio.md`
- **Última conferência:** 2026-12-23

O primeiro desenho do [fluxo de ponta a ponta](fluxo-de-ponta-a-ponta.md) resume tudo isto numa caixa só.

```mermaid
flowchart TD
    pedido{{"Pedido do Daniel"}} --> tipo{"Que pedido é?"}
    tipo -.->|"erro (obrigatório previsto, #249)"| diag["codigo-diagnosticar-erro<br/>reproduz, testa, acha a causa"]
    tipo -.->|"vago ou grande (obrigatório previsto, #249)"| entrevista["alinhamento-entrevistar-mudanca<br/>uma pergunta por vez"]
    tipo -.->|diagnóstico de repositório antigo| diagrepo["Agente diagnosticador-de-repositorio<br/>propõe tarefas"]
    diagrepo -.->|Daniel escolhe| tarefa
    tipo -->|livro novo de uma saga| saga["sessao-organizar-saga (prevista, #239)<br/>cria o repositório e abre a sessão do volume"]
    saga --> livro["livro-planejar-volume (prevista, #244)<br/>entrevista, fontes e spec do livro"]
    livro -->|spec aprovada pelo Daniel| spec
    tipo -->|pequeno e claro| tarefa["github-criar-tarefa"]
    diag -->|se não houver tarefa| tarefa
    entrevista -.->|"só vendo se decide (oferta prevista, #249)"| prototipo["alinhamento-criar-prototipo<br/>branch descartável"]
    prototipo -.->|escolha registrada| spec["github-criar-spec<br/>arquivo da spec, issue-mãe e tarefas verticais"]
    entrevista -->|cabe numa tarefa| tarefa
    entrevista -->|maior| spec
    entrevista -->|termo fixado| glossario["documentacao-manter-glossario"]
    spec -->|"termo novo (previsto, #249)"| glossario
    entrevista -.->|decisão difícil de reverter| adr["Propõe um ADR"]
    spec -->|depois do merge do arquivo| tarefa
```

**Legenda:** Seta cheia: o texto da skill manda seguir. Seta pontilhada: a skill só sugere, ou é o Daniel que pede (o rótulo diz qual); saindo de "Que pedido é?", é o Claude Code que escolhe pela descrição da skill. Borda tracejada: o Daniel decide ou pede. Barras laterais: automático, sem ninguém chamar. "Prevista", com o número da tarefa, marca a peça que ainda não existe. O caminho do livro está em [do tema às tarefas do livro](do-tema-as-tarefas-do-livro.md). A spec é um arquivo versionado, em `documentacoes/especificacoes/`, para o qual a issue-mãe aponta (ADR015); ele entra num PR próprio. A tarefa #249 faz a `github-criar-tarefa` mandar para a entrevista e para o diagnóstico de erro, e a entrevista oferecer o protótipo. Quem chama cada skill e cada agente está em [quem chama cada skill e cada agente](quem-chama-cada-skill-e-agente.md). O protótipo nunca é mesclado. A spec volta à entrevista quando falta uma decisão. No erro, a skill propõe uma regra no `PADROES.md` quando ela faltava.
