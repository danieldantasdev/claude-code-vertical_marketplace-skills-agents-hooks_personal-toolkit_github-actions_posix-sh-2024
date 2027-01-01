# Especificação do livro

- **Issue-mãe:** (preencher: `[#N](endereço da issue)`)
- **Situação:** em andamento
- **Aprovada pelo autor em:** (preencher a data)
- **Descreve:** `codigos-fontes/index.qmd`, `codigos-fontes/colecao.qmd`, `codigos-fontes/agradecimentos.qmd`, `codigos-fontes/sobre-o-autor.qmd`, `codigos-fontes/capitulos/`, `codigos-fontes/apendices/`, `codigos-fontes/figuras/`, `codigos-fontes/_quarto.yml`

É a spec do livro: o que ele é, antes de existir capítulo. O autor a aprova antes da primeira linha de texto, e o livro que mudar muda este arquivo no mesmo PR. Cada campo marcado entre parênteses pede texto; o que não se aplica sai, com o motivo em "Decisões".

## Coleção, saga e volume

Os nomes são os da lista das sagas do repositório central. Livro fora das sagas: deixar aqui só "Livro fora das sagas, porque" com o motivo, e apagar o `codigos-fontes/colecao.qmd`, a linha dele no `codigos-fontes/_quarto.yml` e as outras menções a ele: em "Descreve" acima, no `CLAUDE.md`, na linha "Coleção" do `documentacoes/publicacao-kdp.md` e no diagrama `documentacoes/diagramas/conteineres/da-fonte-ao-livro.md`. Apagar também, em `codigos-fontes/sobre-o-autor.qmd`, a frase que começa com "Este livro faz parte da saga".

- **Coleção:** (preencher)
- **Saga:** (preencher)
- **Volume:** (preencher: o tema, número N na lista)
- **Número confirmado pelo autor em:** ainda não (sem a data, o número não aparece na capa, na página da coleção nem na KDP)

## Público

- **Quem lê:** (preencher)
- **O que o leitor quer resolver:** (preencher)
- **O que ele já sabe:** (preencher)

## O que o leitor aprende

1. (preencher: um verbo que dê para conferir, como "explicar" ou "calcular")

## Fora do escopo

O que fica de fora, e o que só é citado porque outro volume da saga o conta.

- (preencher)

## Nível de matemática

Livro sem matemática: escrever "Sem matemática" e apagar o resto da seção e, em cada capítulo, a linha "Matemática" e a tabela que vem abaixo dela. As regras de como escrevê-la estão na seção "Matemática" do [PADROES.md](../../PADROES.md).

- **O que o livro mostra:** (preencher: só resultados com exemplo, com a fonte da demonstração, ou também demonstrações)
- **O que o leitor já precisa saber:** (preencher)
- **Notação da época:** (preencher: qual aparece ao lado da moderna)

| Capítulo com matemática | O que é demonstrado | O que é só mostrado com exemplo |
| --- | --- | --- |
| (preencher) | (preencher) | (preencher) |

## Partes e capítulos

Um bloco por capítulo, na ordem de leitura. Nas fontes, dar a chave do `referencias.bib` ou o endereço e dizer o que cada uma sustenta e se foi lida; a lida em parte diz qual parte, e a não lida fica marcada como "não li". O agente `pesquisador-de-fontes` faz esse levantamento.

### Parte I · (preencher o nome)

#### Capítulo: (preencher o título)

- **Objetivo:** (preencher)
- **Fontes:** (preencher)
- **Exemplo ou figura:** (preencher o que o capítulo pede; cada figura é detalhada no [plano das figuras](../plano-das-figuras.md) antes do desenho)
- **Matemática:** (preencher "não tem" ou a tabela abaixo)

| Conceito | Imagem (tipo) | O que o leitor precisa saber antes |
| --- | --- | --- |
| (preencher) | (preencher: figura geométrica, reta numérica, gráfico de função, árvore, grafo, algoritmo passo a passo ou "sem imagem", com o motivo) | (preencher) |

## Decisões

O que foi decidido sobre título, ordem, recorte, termos e fontes que discordam e ficam fora do texto, e o que foi descartado.

- **Título e subtítulo:** (preencher)
- **Recorte:** (preencher: onde a história começa, onde termina e o fio que liga os capítulos)
- **Termos:** (preencher: os que os títulos, os objetivos e as tabelas de conceitos usam; a definição fica no [glossário](../glossario.md))

## Perguntas abertas

A que for respondida sai daqui e vira decisão.

- (preencher)
