# Diagramas

Os diagramas de arquitetura do repositório, em Mermaid, por tipo de pasta (ADR012). Esta tabela os lista por assunto; a regra 8 de arquitetura confere que todo arquivo está aqui e tem a data da última conferência. As figuras do miolo dos livros seguem a seção "Estilo das figuras" do `PADROES.md` de cada livro (nos dois primeiros, o ADR002 deles) e não entram aqui. Os diagramas do fluxo de ponta a ponta (do repositório vazio ao release, com hooks e agentes) vivem só aqui; os diagramas de cada livro ligam-se a eles por link, sem copiá-los. A skill `documentacao-criar-diagramas` cria e atualiza os arquivos.

| Assunto | Tipo | Diagrama | Pergunta que responde | Última conferência |
| --- | --- | --- | --- | --- |
| Visão geral | Contexto | [visao-geral](contexto/visao-geral.md) | Quem está ao redor do repositório central? | 2027-01-02 |
| Sessões | Contexto | [sessoes-do-aplicativo](contexto/sessoes-do-aplicativo.md) | Que sessões do aplicativo do Claude existem, o que cada uma faz e qual coordena qual? | 2027-01-01 |
| Plugin | Contêineres | [plugin](conteineres/plugin.md) | Que peças formam o plugin `base` e como o Claude Code as usa? | 2027-01-02 |
| Testes | Contêineres | [testes-de-livro](conteineres/testes-de-livro.md) | Como o CI de um livro roda os três tipos de teste que vivem no repositório central? | 2027-01-01 |
| Fluxo de trabalho | Processo | [da-tarefa-ao-release](processos/da-tarefa-ao-release.md) | Que passos uma mudança percorre, da ideia ao release, e onde o Daniel decide? | 2027-01-02 |
| Testes | Sequência | [livro-chama-o-modelo-de-testes](sequencias/livro-chama-o-modelo-de-testes.md) | Em que ordem o CI de um livro baixa o central e roda os três tipos de teste? | 2027-01-01 |
| Publicação | Sequência | [publicar-e-mover-a-tag-v2](sequencias/publicar-e-mover-a-tag-v2.md) | O que acontece depois do merge que fecha uma versão do central? | 2026-12-31 |
| Fluxo de trabalho | Processo | [do-repositorio-vazio-a-primeira-tarefa](processos/do-repositorio-vazio-a-primeira-tarefa.md) | O que nasce no GitHub, e em que ordem, quando o Daniel pede um repositório novo, até a primeira tarefa estar pronta? | 2027-01-02 |
| Fluxo de trabalho | Processo | [hooks-por-momento](processos/hooks-por-momento.md) | Que hook roda em que momento, e o que cada um bloqueia ou avisa? | 2027-01-01 |
| Fluxo de trabalho | Processo | [agentes-e-retrospectiva-no-fluxo](processos/agentes-e-retrospectiva-no-fluxo.md) | Em que ponto do fluxo cada agente entra, e onde a retrospectiva muda o sistema? | 2027-01-02 |
| Fluxo de trabalho | Sequência | [ciclo-de-uma-tarefa-com-hooks-e-agentes](sequencias/ciclo-de-uma-tarefa-com-hooks-e-agentes.md) | Quem fala com quem, e em que ordem, do pedido do Daniel ao merge de uma tarefa, e onde os hooks interrompem? | 2027-01-02 |
| Fluxo de trabalho | Estados | [status-da-tarefa](estados/status-da-tarefa.md) | Por que estados uma tarefa passa no Project, e qual skill move cada um? | 2027-01-02 |
| Publicação | Dados | [tags-e-milestones](dados/tags-e-milestones.md) | Como a milestone, a seção do CHANGELOG, a tag e o release se relacionam? | 2027-01-02 |
| Fluxo de trabalho | Processo | [fluxo-de-ponta-a-ponta](processos/fluxo-de-ponta-a-ponta.md) | Por onde uma mudança entra, em repositório novo ou existente, e que caminho percorre até o release? | 2027-01-02 |
| Fluxo de trabalho | Processo | [caminhos-ate-a-tarefa](processos/caminhos-ate-a-tarefa.md) | Como um pedido vago, grande ou um erro vira tarefa, e onde entram o protótipo, o glossário e o registro de decisão? | 2027-01-01 |
| Fluxo de trabalho | Processo | [quem-chama-cada-skill-e-agente](processos/quem-chama-cada-skill-e-agente.md) | Que skill ou regra chama cada skill e cada agente do plugin, e qual deles ninguém chama? | 2027-01-02 |
| Fluxo de trabalho | Processo | [apoio-durante-a-tarefa](processos/apoio-durante-a-tarefa.md) | Que peças entram no meio de uma tarefa, e quem as chama? | 2027-01-02 |
| Fluxo de trabalho | Sequência | [da-sessao-longa-a-sessao-seguinte](sequencias/da-sessao-longa-a-sessao-seguinte.md) | Quem fala com quem, e em que ordem, quando o trabalho passa de uma sessão longa para uma limpa? | 2026-12-28 |
| Fluxo de trabalho | Processo | [Adoção](processos/adocao-de-repositorio-existente.md) | Como um repositório que já existe recebe o padrão sem perder o que tem? | 2027-01-01 |
| Produção de livros | Contêineres | [producao-de-livros](conteineres/producao-de-livros.md) | Que peças produzem um livro, e em que lugar cada uma vive? | 2027-01-02 |
| Produção de livros | Processo | [do-tema-as-tarefas-do-livro](processos/do-tema-as-tarefas-do-livro.md) | Que passos levam o tema de um volume até as tarefas dos capítulos, e onde o Daniel decide? | 2027-01-02 |
| Produção de livros | Processo | [do-capitulo-ao-livro](processos/do-capitulo-ao-livro.md) | Que passos levam a tarefa de um capítulo até o livro publicado, e onde o Daniel decide? | 2027-01-02 |
