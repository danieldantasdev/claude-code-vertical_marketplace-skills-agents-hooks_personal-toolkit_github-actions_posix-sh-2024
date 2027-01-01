# Plano de lançamento

O que falta fazer antes, no dia e depois da publicação. Na preparação do envio, cada passo diz quem faz e de que decisão depende. Em "Antes de enviar o livro", são da tarefa do rascunho na KDP o número do volume ainda por confirmar, o preenchimento do painel, as marcações nele e o envio como rascunho; o que as tarefas anteriores entregaram, ela só confere. São da tarefa da publicação o envio para revisão e as três seções seguintes; "Depois do lançamento" vem quando ela já fechou. As decisões da publicação (metadados, preço, DRM) ficam no [publicacao-kdp.md](publicacao-kdp.md), que também diz o que nunca se escreve neste repositório. O que depende de recurso ou regra da KDP e da Amazon é conferido antes na [ajuda da KDP](https://kdp.amazon.com/en_US/help), porque muda. Valor gasto com anúncio e número de venda ficam em notas privadas, fora do repositório.

## Antes de enviar o livro

| Passo | Quem | Depende de |
| --- | --- | --- |
| Número do volume confirmado pelo autor (livro de saga): com o sim, gravar a data na especificação e pôr o número na página da coleção ("**Volume N:** título: subtítulo (este livro)"), na capa e no [publicacao-kdp.md](publicacao-kdp.md) | autor | número na lista das sagas |
| Capa feita, em volume de saga, como na seção "Capa" da lista das sagas (`documentacoes/livros/README.md` do repositório central), com a arte escolhida pelo autor: sai na estrutura inicial e aqui só se confere, sendo refeita se o título, o subtítulo, a coleção ou a saga mudaram ou se o número do volume foi confirmado e ainda não está nela. As cinco peças do livro impresso saem na leitura final e são refeitas se o número de páginas mudou | autor | título, subtítulo e número de páginas finais |
| Prefácio, coleção (em volume de saga), agradecimentos e "Sobre o autor", em `codigos-fontes/`, sem nenhum `(preencher` | autor | capítulos escritos |
| Leitura final do livro, também no Kindle Previewer | autor | (preencher: `#N` da tarefa de leitura final) |
| Fechar a versão da milestone no último PR dela (skill `github-mesclar-pr`), o que gera a tag e o release com o EPUB e o PDF | autor | leitura final feita |
| Preencher o painel com os textos do [publicacao-kdp.md](publicacao-kdp.md) | autor | (preencher) |
| Marcar no painel a declaração de IA ([regras de conteúdo](https://kdp.amazon.com/en_US/help/topic/G200672390)), o [KDP Select](https://kdp.amazon.com/en_US/help/topic/G200798990) e o DRM | autor | (preencher: a decisão e a data) |
| Enviar os arquivos no painel, conferir a prévia e salvar como rascunho | autor | painel preenchido |
| Enviar para revisão | autor | rascunho salvo e prévia sem erro |

Conferir no painel o prazo de análise que a KDP informa e não marcar data de divulgação antes da publicação.

## No dia da publicação

1. Abrir a página do livro na loja e conferir título, subtítulo, capa, descrição, preço e categorias com o [publicacao-kdp.md](publicacao-kdp.md).
2. Baixar a amostra pelo aplicativo Kindle e olhar a capa em tela pequena.
3. Anotar o link da página no `README.md`, depois de publicada. O ASIN não é anotado à parte, mesmo que apareça no endereço.
4. Começar a divulgação.

## Divulgação

- **Mensagem única:** (preencher a frase). Nada de afirmação que o livro não sustente.
- **Canais:** (preencher, com a data da decisão)
- **Publicações:** (preencher: a do lançamento e as seguintes, cada uma com a fonte que o capítulo usa)
- **Anúncio pago:** (preencher "não" ou a plataforma; o teto de gasto fica em nota privada)
- **Promoção de lançamento:** (preencher "não" ou qual; o preço fica na tabela "Decisões" do [publicacao-kdp.md](publicacao-kdp.md))

## Página do autor e avisos aos leitores

- **Página do autor:** (preencher: a biografia aprovada e como ligar a página ao livro)
- **Outros livros do autor:** (preencher: quais já estão à venda e onde pôr o link deste)
- **Atualizações:** (preencher: até onde o livro vai e se haverá nova edição)

## Depois do lançamento

- Olhar o painel e as avaliações nas primeiras semanas; erro apontado por leitor vira tarefa com o rótulo `origem: leitor`.
- Rodar a retrospectiva da milestone (skill `github-fazer-retrospectiva`).
- Trocar palavras-chave e categorias se a busca mostrar que não funcionam.
