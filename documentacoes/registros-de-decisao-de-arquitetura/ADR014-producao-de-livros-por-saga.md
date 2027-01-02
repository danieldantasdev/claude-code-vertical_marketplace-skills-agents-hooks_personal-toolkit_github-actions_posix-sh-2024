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

Opção 3. O caminho do livro é: spec aprovada pelo Daniel, fontes levantadas antes da escrita, uma tarefa por capítulo, verificação de fatos em contexto novo e versão final aprovada pelo Daniel. O `pesquisador-de-fontes` e o `verificador-de-fatos` são agentes separados, para que quem levanta a fonte não confira o próprio trabalho. As peças novas ficam no plugin `base`; a spec de cada livro é um arquivo no repositório dele, para o qual a issue-mãe aponta.

A matemática, que pesa nos primeiros volumes, tem três partes: o formato da fórmula e as regras ficam no modelo de repositório `livro/quarto` (#250), o roteiro de escrita na skill `livro-escrever-matematica` (#251) e a conferência no agente `verificador-de-matematica` (#252). As regras não ficam na skill porque valem o tempo todo, para quem escreve e para quem revisa; o verificador de matemática é separado do de fatos porque refaz a conta e a demonstração, em vez de comparar com uma fonte.

O livro novo nasce com as regras gerais que os livros do C# e do .NET aprenderam, levadas ao modelo de repositório (#253). Antes da leitura final do Daniel, o agente `revisor-do-livro-inteiro` (#254) lê o livro completo em contexto novo, porque os outros revisores olham um PR por vez e não comparam um capítulo com o outro.

Desde 27/12/2026, as sagas se reúnem em coleções (#334), e a lista tem três níveis: coleção › saga › volume. "Série" foi descartada porque é o nome do campo da KDP, que recebe a saga. Um volume pode entrar na lista com o ano a conferir, mas só se abre depois de conferidos os anos de toda a coleção, porque um ano errado muda a ordem dos volumes.

No mesmo dia, o Daniel aprovou o plano completo, com 19 coleções, 127 sagas e 5.880 volumes, que substitui as 3 sagas iniciais (#335). Produtos e assuntos diferentes ficam em volumes separados, mesmo quando são próximos. A lista saiu de `documentacoes/sagas/` para `documentacoes/livros/`, com uma pasta por coleção e um arquivo por saga, porque 127 arquivos numa pasta só não se leem.

Com até 15 sagas por coleção, as sessões passam a ter três níveis (#358): uma por coleção, que confere os anos e cuida do que passa de uma saga para outra, uma por saga e uma por volume. Sem a da coleção, as sagas dividiriam entre si a conferência dos anos e as fronteiras, sem ninguém para decidir a ordem delas. O custo é mais uma sessão para acompanhar e mais uma parada, já que uma sessão só abre outra com o pedido do Daniel escrito nela. Na lista do aplicativo, elas ficam aninhadas como a lista dos livros: a do volume na da saga, a da saga na da coleção, e a da coleção na `livros-central`, que recebe os pedidos sobre os livros. Como a sessão nasce aninhada na que a abre, cada nível só é aberto pelo de cima. Pela mesma razão, a conversa que fica longa recomeça na mesma sessão, com o `/clear`, que mantém o código e o lugar dela e das que estão dentro. A outra saída, a sessão de cima abrir uma substituta, também funcionou no ensaio, mas pede ao Daniel que mova as aninhadas à mão, muda o código que as outras usam e deixa a antiga por arquivar. A skill continua uma só, `sessao-organizar-saga`: os dois papéis usam a mesma lista e as mesmas regras, e um nome novo obrigaria a mudar quem já a chama.

Até 28/12/2026, a sessão da coleção ficava no topo da lista do aplicativo. O Daniel a pôs dentro da `livros-central` (#373), para todas as sessões dos livros ficarem num ramo só; ela continua a responder a ele, e a `livros-central` só repassa pedidos. No mesmo dia, ele decidiu que a saga que já tem livro aberto, escrito ou publicado pode ter sessão antes da conferência dos anos, para o livro ter a quem devolver o andamento; volume novo continua a esperar a conferência.

Até 29/12/2026, na coleção de uma saga só, uma sessão fazia os dois papéis, porque duas coordenariam a mesma coisa. O Daniel decidiu (#385) que toda coleção tem também a sessão da saga, para os três níveis serem iguais em todas. O custo é uma sessão e uma parada a mais nesse caso, que hoje é só o da coleção 1. Em troca, a coleção que ganhar outra saga não precisa mudar as sessões que já tem.

Até 02/01/2027, os repositórios dos livros ficavam lado a lado numa pasta só da máquina. O Daniel aprovou (#514) a mesma divisão das sessões: uma pasta por coleção, com uma por saga dentro dela e os repositórios dos volumes na da saga. O custo é um caminho longo, que passa de 200 caracteres em alguns livros.

Até 02/01/2027, cada sessão de coleção e de saga trabalhava num worktree do repositório central e gravava ali a sua parte da lista. O Daniel tirou o worktree (#523): cada uma trabalha só na pasta do nível dela e decide com ele o que muda, e só a `plugin-central`, a sessão do repositório central, grava na lista, com o texto que as outras deixam numa tarefa. O custo é uma aprovação a mais, porque o commit e o PR são aprovados em outra sessão, e uma fila, porque a mudança num arquivo da lista que um PR aberto já muda espera o merge dele; com no máximo 2 volumes abertos, a espera pesa pouco. A outra saída, uma cópia temporária do repositório em cada sessão, pouparia as duas coisas, mas deixaria todas mexendo no repositório central. O worktree pode voltar a ser pensado mais adiante.

O livro mostra ao leitor o lugar dele nessa lista (#336). Entre três desenhos de capa, o Daniel escolheu, em 28/12/2026, o da coleção numa faixa colorida no alto, com a saga embaixo, porque é o que se lê melhor na miniatura da loja. As cores eram de cada livro, conforme o assunto. Em 30/12/2026 (#425), ele trocou esse desenho pelo de aparência antiga, com a cor da coleção no alto e uma gravura de cada livro no meio, para a coleção ser reconhecida pela cor. No mesmo dia (#431), ficou com o fundo todo na cor da coleção, um desenho de cada livro no centro e o selo do volume, com o número da coleção e o da saga, este contado a partir do 1 em cada coleção. Uma página depois do prefácio traz a coleção, a saga, o volume e as sagas da coleção, desde 01/01/2027 (#459) com os números da capa. O número do volume só aparece com o sim dele para aquele livro, porque a lista ainda pode mudar.

A cor da coleção passou também para dentro do livro em 01/01/2027 (#461): as figuras, os títulos, os links e as tabelas usam cinco tons da família da cor da capa, no lugar de um roxo igual em todos. A cor exata da capa não servia: a da coleção 1 é quase preta, e o destaque sumia no meio do texto. O Daniel aprovou os tons das 19 coleções de uma vez, com o contraste conferido, porque trocá-los depois obriga a refazer as figuras publicadas. Pelo mesmo motivo, o roxo que os livros do C# e do .NET já usavam virou o da coleção 4, a dos dois. No EPUB, entre um tom só e um claro para o modo escuro, ele ficou com um só nos títulos e nos links: o tom claro some quando o aparelho está em modo escuro e a página continua branca.

O livro nasce planejado até a loja desde 01/01/2027 (#464): depois da leitura final vêm as milestones "Rascunho na KDP" e "Publicação em produção", cada uma com a sua tarefa. O rascunho vem depois da leitura final, e não antes, como nos livros do C# e do .NET, porque usa o texto e a capa finais. O Daniel decidiu que a issue-mãe, que é a de escrever o livro, fecha na leitura final, e que as duas tarefas ficam fora dela: a data da publicação depende da KDP, e um livro pronto não deve segurar o volume seguinte. A outra saída, fechar a issue-mãe na publicação, manteria tudo numa lista só, mas prenderia a vaga até a venda.

Isso troca, para os livros, a regra da `github-criar-spec` de que a spec concluída não vira documento no repositório. O [ADR015](ADR015-specs-versionadas-no-repositorio.md) faz a troca para todos os repositórios.

## Consequências

- Uma sessão nova retoma o livro pela spec e pelas tarefas, sem depender da memória de uma conversa.
- O Daniel aprova em dois pontos fixos, a spec e a versão final, além de pedir cada merge.
- As tarefas de capítulo levam `execução: com humano`, o que as tira do loop autônomo. Que o `implementador` não escreva capítulos é regra de uso, porque o rótulo não o impede.
- Em PR que muda texto do livro (`.qmd`: capítulo, apêndice, introdução), em figura do miolo ou no `referencias.bib`, salvo mudança mínima, o `verificador-de-fatos` e o `revisor-de-texto` são obrigatórios antes de abrir o PR, com o `verificador-de-matematica` entre os dois quando houver matemática, seguidos do `revisor-de-codigo`, obrigatório em toda mudança que não seja mínima (#248). Mudança em fórmula, conta ou demonstração nunca é mínima. Na segunda leitura, a sessão só para no que bloqueia o PR e no que a fonte ou a conta não resolve; o resto ela corrige e conta no pedido do PR, sem terceira leitura (decisão do Daniel em 01/01/2027, #437).
- O verificador de fatos reduz o erro de fato, mas não alcança fonte impressa ou paga; essas ficam marcadas e com o Daniel.
- Abrir sessões depende do aplicativo do Claude; fora dele, a skill entrega o texto para colar numa sessão nova.
- A lista das sagas, com as fronteiras e os termos comuns, fica em `documentacoes/livros/` deste repositório (#239). Ele é público (ADR003), e o Daniel aceitou que o plano dos livros fique visível: um repositório privado só para isso seria mais um a manter. O que foi publicado não se recolhe, mesmo que a visibilidade mude depois.
