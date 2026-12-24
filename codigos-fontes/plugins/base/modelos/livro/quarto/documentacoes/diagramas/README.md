# Diagramas

Os diagramas de arquitetura deste repositório, em Mermaid, em pastas por tipo (`contexto/`, `conteineres/`, `processos/`, `sequencias/`, `estados/`, `dados/`, `linhas-do-tempo/`; cada pasta só nasce com o primeiro diagrama). Esta tabela os lista por assunto; a regra 8 de arquitetura confere que todo arquivo está aqui e tem a data da última conferência. As figuras do miolo do livro não entram aqui. A skill `documentacao-criar-diagramas` cria e atualiza os arquivos.

| Assunto | Tipo | Diagrama | Pergunta que responde | Última conferência |
| --- | --- | --- | --- | --- |
| Geração do livro | Contêineres | [da-fonte-ao-livro](conteineres/da-fonte-ao-livro.md) | Que peças de `codigos-fontes/` viram o EPUB e o PDF, e quais ficam de fora do livro? | 2026-12-22 |
| Fluxo de trabalho | Processo | [da-tarefa-ao-release](processos/da-tarefa-ao-release.md) | O que o livro acrescenta ao processo do repositório central, do PR ao release com o EPUB e o PDF? | 2026-12-23 |
| Publicação | Sequência | [publicar-depois-do-merge](sequencias/publicar-depois-do-merge.md) | O que acontece, e em que ordem, depois de um merge na `main` do livro? | 2026-12-21 |
| Publicação | Processo | [do-epub-ao-painel-da-kdp](processos/do-epub-ao-painel-da-kdp.md) | Que passos levam o EPUB do repositório até o livro à venda na Amazon KDP, e quais são do Daniel? | 2026-12-21 |
