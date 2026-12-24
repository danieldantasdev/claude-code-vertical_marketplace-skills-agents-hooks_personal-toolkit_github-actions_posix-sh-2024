# ADR016: Fórmula como texto nos livros, com duas leituras

- **Situação:** Aceito
- **Data:** 2026-12-24
- **Tarefa:** #250 (spec #237)

## Contexto

Os primeiros volumes da saga das ideias têm matemática formal, e o modelo `livro/quarto` não dizia como a fórmula entra no livro nem como escrevê-la. O mesmo texto gera o EPUB, lido no Kindle em qualquer tamanho de letra e no modo escuro, e o PDF. O Daniel quer o livro técnico e, ao mesmo tempo, acompanhado por quem não domina a formalidade, com imagens e exemplos.

## Opções consideradas

Um protótipo com o mesmo capítulo nas três formas passou pelo conversor do Kindle Previewer 4.0.6, que aceitou todas ("Enhanced Typesetting: Supported", sem erro).

1. **Fórmula como texto (MathML):** cresce com a letra e acompanha o modo escuro. O acabamento é mais simples, e a fórmula longa pode ser cortada em tela pequena.
2. **Fórmula como imagem:** o desenho é o do LaTeX. No modo escuro, cada fórmula vira um retângulo branco, até no meio da frase; a longa encolhe até não dar para ler.
3. **Mistura:** texto na linha e imagem em destaque. Reduz os retângulos brancos, mas o mesmo símbolo aparece com dois desenhos.

## Decisão

Opção 1, com o `html-math-method: mathml` do Quarto no EPUB e o LaTeX no PDF, a partir do mesmo código. As regras de escrita ficam na seção "Matemática" do `PADROES.md` do livro. A principal é a das duas leituras: problema concreto, imagem, exemplo com números, parte formal e "Em outras palavras".

O `conferir-formulas-do-epub.sh` abre o EPUB pronto e reprova a fórmula que o Quarto não converteu, que o render só avisa, a que ele nem leu como fórmula, por ter espaço colado ao cifrão, e a que usa elemento fora da lista da Amazon.

## Fontes

Páginas da ajuda da KDP, consultadas em 2026-12-24. A Amazon pode mudá-las; antes de publicar, conferir de novo.

- [Text Guidelines - Reflowable](https://kdp.amazon.com/en_US/help/topic/GH4DRT75GWWAGBTU), seção "MathML Support": a lista de elementos aceitos, copiada para o script.
- [Image Guidelines - Reflowable](https://kdp.amazon.com/en_US/help/topic/G75V4YX5X8GRGXWV): recomenda não pôr texto em imagem.
- [Enhanced Typesetting](https://kdp.amazon.com/en_US/help/topic/G202087570): vale para livro refluível, e a Amazon o liga quando consegue, sem garantia.

## Consequências

- Quando a lista da Amazon mudar, o script muda junto; até lá, ele pode reprovar um elemento novo já aceito.
- Nenhuma conferência pega a fórmula cortada na tela pequena ou na margem do PDF: a regra das linhas curtas depende de alguém abrir o livro.
- A conferência não vê a fórmula escrita com `\(...\)` ou `\[...\]`, que some do EPUB; a regra pede uma busca nos capítulos.
- Trocar o formato num livro publicado obriga a conferir todas as fórmulas de novo.
- Os livros do C# e do .NET não têm fórmula e não mudam.
