# Da fonte ao livro

- **Pergunta que responde:** que peças de `codigos-fontes/` viram o EPUB e o PDF, e quais ficam de fora do livro?
- **Tipo:** contêineres
- **Assunto:** geração do livro
- **Descreve:** `codigos-fontes/_quarto.yml`, `codigos-fontes/index.qmd`, `codigos-fontes/colecao.qmd`, `codigos-fontes/agradecimentos.qmd`, `codigos-fontes/sobre-o-autor.qmd`, `codigos-fontes/capitulos/`, `codigos-fontes/apendices/`, `codigos-fontes/figuras/`, `codigos-fontes/codigo/`, `codigos-fontes/referencias.bib`, `codigos-fontes/templates/`, `codigos-fontes/capa/`
- **Última conferência:** 2026-12-30

```mermaid
flowchart TD
    subgraph fonte["codigos-fontes/"]
        texto["Texto<br/>index.qmd, colecao.qmd, agradecimentos.qmd, sobre-o-autor.qmd, capitulos/, apendices/ e referencias.qmd, em .qmd"]
        figuras["Figuras<br/>figuras/, SVG como fonte"]
        refs["Referências<br/>referencias.bib, citadas com [@chave]"]
        exemplos["Exemplos de código<br/>codigo/; o texto os cita"]
        quarto["Quarto<br/>_quarto.yml: ordem dos capítulos e formatos EPUB e PDF"]
        css["Estilo do EPUB<br/>templates/epub.css"]
        ajuste["Ajuste do EPUB<br/>templates/ajustar-epub.sh, ligado por post-render"]
        capa["Capa e contracapa<br/>capa/; a contracapa no PDF e no EPUB, a capa no PDF e, com a entrada capa-do-epub, num EPUB à parte"]
    end

    livro["Livro gerado<br/>_book/: o EPUB, já ajustado, e o PDF"]

    texto --> quarto
    figuras --> texto
    refs --> quarto
    quarto --> css
    quarto --> ajuste
    quarto --> livro
    ajuste --> livro
    exemplos -.->|só citados| texto
    capa -.->|no começo e no fim do livro| livro
```

**Legenda:** cada caixa é uma pasta ou um arquivo de `codigos-fontes/`; a caixa solta é a saída. Seta cheia é o que entra no livro, e a tracejada é o que só se relaciona com ele: os exemplos de código são citados no texto, sem entrar no EPUB, e a capa entra no PDF, em página inteira, quando o arquivo existe, e no EPUB com a capa dentro, que serve para leitura (o EPUB que vai à KDP sai sem ela, e a capa é enviada à parte). A contracapa, quando o arquivo existe, é a última página do PDF e dos dois EPUBs. O ajuste do EPUB roda depois do `quarto render` e só mexe em EPUB (entre outras coisas, agrupa o índice pelas partes do `_quarto.yml` e põe a contracapa no fim); no PDF não faz nada. As listas de `scripts/` alimentam as conferências de texto e ficam de fora deste desenho.
