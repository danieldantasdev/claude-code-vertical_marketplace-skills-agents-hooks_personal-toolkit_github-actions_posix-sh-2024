# Publicação na Amazon KDP

O que vai ao painel da KDP e o que nunca se escreve neste repositório. Preencha as tabelas com as decisões e deixe o painel fora do arquivo.

## O que não escrever aqui

Enquanto o repositório for público (ou puder virar público), este arquivo e o resto do repositório não trazem:

- nota, rascunho ou captura de tela do painel da KDP;
- o ASIN do livro (nem o do rascunho);
- valores de royalties, preços por loja, vendas e relatórios.

Isso fica em notas privadas, fora do repositório. Aqui entram a decisão e a data (por exemplo, "DRM: sim, decidido em 2027-01-10"), e não o que o painel mostra. Depois de publicado, o link da página do livro na loja, que é público de qualquer forma, pode ir no `README.md`; o ASIN não.

## Antes de publicar

Confira as regras atuais da KDP, na fonte, porque elas mudam: as da capa, as de título e subtítulo em relação à capa, as condições do KDP Select, as do DRM e a faixa de preço. Este arquivo não as repete, para não envelhecer.

- [Critérios da capa](https://kdp.amazon.com/en_US/help/topic/G200645690)
- [Palavras-chave](https://kdp.amazon.com/en_US/help/topic/G201298500)
- [Categorias](https://kdp.amazon.com/en_US/help/topic/G200652170)
- [Preços](https://kdp.amazon.com/en_US/help/topic/G200634560)

Com o repositório público, o EPUB e o PDF anexados às releases ficam baixáveis por qualquer pessoa: pese isso contra o KDP Select e o DRM antes de tornar o repositório público.

## O arquivo que vai à KDP

O EPUB de `quarto render --to epub`, em `codigos-fontes/_book/`, sem a capa dentro e com a contracapa na última página. A capa vai à parte, no painel. O EPUB com a capa dentro (`-com-capa` no nome, gerado quando a entrada `capa-do-epub` está ligada nos workflows) serve só para ler e nunca vai à KDP. O PDF do livro não vai à KDP. O livro impresso tem painel próprio, que este arquivo ainda não descreve; a capa dele é o `impressa-aberta.pdf`, na pasta do volume em `codigos-fontes/capa/`.

## Metadados

| Campo | Valor |
| --- | --- |
| Título | (preencher) |
| Subtítulo | (preencher) |
| Coleção | (preencher; aparece na capa e na página `codigos-fontes/colecao.qmd`) |
| Série e volume | (preencher: a saga, no campo de série da KDP, e o número do volume, só depois do sim do autor) |
| Autor | (preencher) |
| Idioma | (preencher) |
| Edição | (preencher) |
| Descrição | (preencher) |
| Palavras-chave | (preencher) |
| Categorias | (preencher) |
| Capa | `codigos-fontes/capa/` |
| Arquivo | EPUB de `quarto render --to epub`, sem a capa dentro |

## Decisões

Uma linha por decisão, com a data. O que o painel mostra não entra.

| Decisão | Situação |
| --- | --- |
| Participação no KDP Select | (preencher) |
| DRM | (preencher) |
| Preço | (preencher) |
| Declaração de conteúdo gerado por IA | (preencher) |
| Loja principal e territórios | (preencher) |
