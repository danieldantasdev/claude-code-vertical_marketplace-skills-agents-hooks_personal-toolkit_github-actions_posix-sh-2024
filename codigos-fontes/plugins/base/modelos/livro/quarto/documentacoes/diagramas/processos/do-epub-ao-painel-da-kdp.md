# Do EPUB ao painel da KDP

- **Pergunta que responde:** que passos levam o EPUB do repositório até o livro à venda na Amazon KDP, e quais são do Daniel?
- **Tipo:** processo
- **Assunto:** publicação
- **Descreve:** `documentacoes/publicacao-kdp.md`, `codigos-fontes/_quarto.yml`, `codigos-fontes/capa/`
- **Última conferência:** 2027-01-01

```mermaid
flowchart TD
    subgraph repo["Repositório"]
        gerar["Gera o EPUB sem capa dentro, com a contracapa no fim<br/>quarto render --to epub; o EPUB com capa não vai ao painel"]
    end

    subgraph daniel["Daniel"]
        previewer["Abre o EPUB no Kindle Previewer"]
        avisos{"Há avisos?"}
        conferencias["Depois da leitura final, conferência das regras atuais da KDP<br/>capa, KDP Select, DRM e preço"]
    end

    subgraph painel["Painel da KDP, Kindle eBook"]
        detalhes["Detalhes<br/>título, subtítulo, série, descrição, palavras-chave e categorias"]
        ia["Declaração de conteúdo gerado por IA"]
        conteudo["Conteúdo<br/>EPUB e capa, enviados à parte"]
        previa["Prévia no visualizador do painel"]
        preco["Preço, KDP Select e DRM<br/>decididos no publicacao-kdp.md"]
        rascunho["Salva como rascunho"]
        revisao["Envia para revisão"]
        noar(["Página no ar"])
    end

    gerar --> previewer
    previewer --> avisos
    avisos -->|sim: corrige o livro por PR| gerar
    avisos -->|não| conferencias
    conferencias --> detalhes
    detalhes --> ia
    ia --> conteudo
    conteudo --> previa
    previa --> preco
    preco --> rascunho
    rascunho --> revisao
    revisao --> noar
```

**Legenda:** losango é decisão. O Kindle Previewer e a correção por PR são da leitura final; da conferência das regras até "Salva como rascunho", os passos são da tarefa do rascunho na KDP; daí em diante, da tarefa da publicação. Todo passo das raias "Daniel" e "Painel da KDP" é manual: nada no repositório envia o livro à KDP, e é o `publicar.yml` que gera o EPUB e o PDF do release. O painel muda, e nem a ordem dos campos nem os passos do painel foram verificados: confira cada um na fonte. As decisões (preço, KDP Select, DRM, declaração de IA) ficam em `documentacoes/publicacao-kdp.md`, com a data; o que o painel mostra, o ASIN e os valores de royalties nunca entram no repositório.
