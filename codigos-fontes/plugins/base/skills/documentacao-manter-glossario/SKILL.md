---
name: documentacao-manter-glossario
description: Registra, troca ou confere termos do glossário do repositório (documentacoes/glossario.md), testando o nome em frases reais e evitando que uma ideia tenha dois nomes ou um nome tenha duas ideias. Use quando um termo for decidido numa entrevista ou revisão, quando o usuário pedir para registrar ou conferir um termo, ou antes de dar nome a algo novo.
---

# Manter o glossário

O glossário é o vocabulário do repositório: uma palavra para cada ideia. Com ele, o agente entende em poucas palavras o que de outro jeito exigiria um parágrafo, e o código, os textos e as tarefas usam os mesmos nomes. Fica em `documentacoes/glossario.md`, numa tabela com as colunas Termo, O que é e Evitar.

## Registrar um termo

1. **Procurar antes:** o termo, ou outro com o mesmo sentido, já está no glossário, no glossário do repositório central ou no código? Se estiver, usar o que existe.
2. **Testar em frases reais:** pôr duas ou três opções em frases sobre a mudança ("a tarefa vertical entrega...", "o leitor vê..."). Fica a que lê melhor e não colide com outro termo.
3. **Mostrar ao usuário** o termo, a definição de uma linha e o que evitar, e esperar a confirmação.
4. Incluir a linha na tabela, em ordem alfabética. Termo trocado: a palavra antiga vai para Evitar na linha do novo, e o código, os textos e as tarefas abertas que usam a antiga viram uma tarefa (skill `github-criar-tarefa`).

## Conferir

Quando o usuário pedir uma conferência: procurar no repositório (`grep -ri`) as palavras da coluna Evitar e os sinônimos dos termos, e listar arquivo e linha de cada uso. Não trocar nada sem pedido.

## Num livro

O glossário de `documentacoes/` é o vocabulário de quem escreve. Se o livro tiver um glossário para o leitor (por exemplo, um capítulo `glossario.qmd`), o termo técnico entra também lá, com a tradução quando vier do inglês, e o texto o usa em itálico na primeira ocorrência.

## Regras

- Definição curta: uma linha, sem exemplo longo.
- Um termo com dois sentidos vira dois termos.
- Tudo em português; termo em inglês só quando é o nome consagrado, com a tradução na definição.
