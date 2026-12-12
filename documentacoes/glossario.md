# Glossário

Uma palavra para cada ideia. O agente usa estes termos em código, textos, tarefas e PRs, e a skill `glossario` registra os novos. Um termo novo entra quando uma entrevista ou uma revisão o fixa; um termo trocado fica em "Evitar".

| Termo | O que é | Evitar |
| --- | --- | --- |
| Repositório central | Este repositório: fonte das regras, skills, agentes, hooks, modelos e workflows que os outros seguem | repo vertical, repo de ferramentas |
| Repositório filho | Repositório que instala o plugin `base` e segue o repositório central; tem o tópico `claude-code` | projeto filho |
| Modelo | Conjunto de arquivos em `modelos/` de onde nasce um repositório novo: `generico`, `curso-dotnet` ou `livro-quarto` | template |
| Plugin | Pacote do Claude Code com skills, agentes, hooks e comandos; aqui, o `base` | extensão |
| Skill | Instrução em `SKILL.md` que o agente segue para um tipo de trabalho | prompt, receita |
| Agente | Subagente do Claude Code com contexto próprio, em `agents/` | bot |
| Hook | Script que roda antes de um comando do agente e pode bloqueá-lo | gatilho |
| Comando | Script em `bin/` que fica no PATH enquanto o plugin está ativo | utilitário |
| Tarefa | Issue completa no GitHub Project do repositório: tipo, campos, milestone e Status | card, ticket |
| Tarefa vertical | Tarefa que entrega um comportamento inteiro, que dá para demonstrar sozinho, em vez de uma camada | tarefa horizontal |
| Autônoma | Tarefa que um agente termina sem parar para perguntar (rótulo `execução: autônoma`) | AFK |
| Com humano | Tarefa que precisa de uma decisão ou conferência do Daniel no meio (rótulo `execução: com humano`) | HITL |
| Spec | Descrição do estado final de uma mudança grande, numa issue-mãe, de onde saem as tarefas verticais | PRD |
| Entrevista | Conversa em que o agente pergunta, uma questão por vez e com resposta recomendada, até não sobrar decisão aberta (skill `entrevistar`) | grill |
| Retro | Revisão do fim da milestone que transforma correções repetidas em regra, documento ou skill (skill `retro`) | retrospectiva informal |
| Porta sem volta | Mudança que um revert não desfaz, como licença, visibilidade ou histórico | mudança irreversível |
| Milestone | Conjunto de tarefas que vira uma versão `vX.Y.Z · Tema`, com tag e release | sprint |
