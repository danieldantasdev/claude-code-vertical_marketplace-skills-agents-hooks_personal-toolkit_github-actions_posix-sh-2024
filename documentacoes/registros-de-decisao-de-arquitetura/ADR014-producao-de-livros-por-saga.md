# ADR014: Produção de livros por saga, com spec aprovada e verificação separada da escrita

- **Situação:** Aceito
- **Data:** 2026-12-23
- **Tarefa:** #238

## Contexto

Os dois primeiros livros nasceram de decisões guardadas em conversas. Para produzir vários livros em sequência, cada sessão nova precisa saber o que o livro é, o que fica para outro volume e que fontes sustentam cada capítulo, sem reler conversas antigas. Os testes de livro conferem a forma (termos, citações, siglas), mas não dizem se uma data ou um nome está certo.

## Opções consideradas

1. **Uma sessão por saga, que escreve todos os volumes:** uma conversa só guarda o contexto, mas ela mistura muitos livros, cresce demais e perde os detalhes dos primeiros.
2. **Uma sessão por volume, sem coordenação:** cada livro fica isolado, mas ninguém cuida das fronteiras entre volumes nem da ordem.
3. **Uma sessão por saga, que coordena, e uma por volume, que escreve:** mais sessões para acompanhar, e o que uma sabe precisa estar em arquivo para a outra ler.
4. **Ferramenta externa de desenvolvimento guiado por especificação:** traz um processo pronto, mas repete a entrevista, a spec e as tarefas que o plugin `base` já tem.

## Decisão

Opção 3. O caminho do livro é: spec aprovada pelo Daniel, fontes levantadas antes da escrita, uma tarefa por capítulo, verificação de fatos em contexto novo e versão final aprovada pelo Daniel. O `pesquisador-de-fontes` e o `verificador-de-fatos` são agentes separados, para que quem levanta a fonte não confira o próprio trabalho. As peças novas ficam no plugin `base`; a spec de cada livro fica no repositório dele.

## Consequências

- Uma sessão nova retoma o livro pela spec e pelas tarefas, sem depender da memória de uma conversa.
- O Daniel aprova em dois pontos fixos, a spec e a versão final, além de pedir cada merge.
- As tarefas de capítulo levam `execução: com humano`: o `implementador` e o loop autônomo não escrevem capítulos.
- O verificador reduz o erro de fato, mas não alcança fonte impressa ou paga; essas ficam marcadas e com o Daniel.
- Abrir sessões depende do aplicativo do Claude; fora dele, a skill entrega o texto para colar numa sessão nova.
- Fica em aberto, para a tarefa #239, onde a lista das sagas é versionada, porque este repositório é público (ADR003).
