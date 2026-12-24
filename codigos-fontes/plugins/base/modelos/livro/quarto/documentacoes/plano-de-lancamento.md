# Plano de lançamento

O que falta fazer antes, no dia e depois da publicação. Cada item diz quem faz e de que decisão depende. As decisões da publicação (metadados, preço, DRM) ficam no [publicacao-kdp.md](publicacao-kdp.md), que também diz o que nunca se escreve neste repositório. O que depende de recurso da KDP ou da Amazon é conferido na fonte antes, porque muda.

## Antes de enviar o livro

| Passo | Quem | Depende de |
| --- | --- | --- |
| Leitura final do livro, também no Kindle Previewer | autor | (preencher: `#N` da tarefa de leitura final) |
| Preencher o painel com os textos do [publicacao-kdp.md](publicacao-kdp.md) | autor | (preencher) |
| Marcar a declaração de IA, o KDP Select e o DRM no painel | autor | (preencher: a decisão e a data) |
| Conferir a prévia no painel e enviar para revisão | autor | livro lido e prévia sem erro |

A KDP revisa o livro antes de publicar: conferir no painel o prazo informado e não marcar data de divulgação antes da publicação.

## No dia da publicação

1. Abrir a página do livro na loja e conferir título, subtítulo, capa, descrição, preço e categorias com o [publicacao-kdp.md](publicacao-kdp.md).
2. Baixar a amostra pelo aplicativo Kindle e olhar a capa em tela pequena.
3. Anotar o link da página no `README.md` e no `CHANGELOG.md`, sem o ASIN.
4. Fechar a versão da milestone no último PR dela (skill `github-mesclar-pr`), o que dispara a tag e o release com o EPUB e o PDF.
5. Começar a divulgação.

## Divulgação

- **Mensagem única:** (preencher a frase). Nada de afirmação que o livro não sustente.
- **Canais:** (preencher, com a data da decisão)
- **Publicações:** (preencher: a do lançamento e as seguintes, cada uma com a fonte que o capítulo usa)
- **Anúncio pago:** (preencher "não" ou o teto de gasto, a plataforma e como se mede se compensa)
- **Promoção e preço de lançamento:** (preencher)

## Página do autor e avisos aos leitores

- **Página do autor:** (preencher: a biografia aprovada e como ligar a página ao livro)
- **Outros livros do autor:** (preencher: quais já estão à venda e onde pôr o link deste)
- **Atualizações:** (preencher: até onde o livro vai e se haverá nova edição)

## Depois do lançamento

- Olhar o painel e as avaliações nas primeiras semanas; erro apontado por leitor vira tarefa com o rótulo `origem: leitor`.
- Rodar a retrospectiva da milestone (skill `github-fazer-retrospectiva`).
- Trocar palavras-chave e categorias se a busca mostrar que não funcionam.
