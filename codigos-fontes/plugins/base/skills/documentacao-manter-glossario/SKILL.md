---
name: documentacao-manter-glossario
description: Registra, troca ou confere termos do glossário do repositório (documentacoes/glossario.md), testando o nome em frases reais e evitando que uma ideia tenha dois nomes ou um nome tenha duas ideias. Use quando um termo for decidido numa entrevista ou revisão, quando o usuário pedir para registrar ou conferir um termo, antes de dar nome a algo novo, ou antes do PR quando a branch muda o glossário.
---

# Manter o glossário

O glossário é o vocabulário do repositório: uma palavra para cada ideia. Com ele, o agente entende em poucas palavras o que de outro jeito exigiria um parágrafo, e o código, os textos e as tarefas usam os mesmos nomes. Fica em `documentacoes/glossario.md`, numa tabela com as colunas Termo, O que é e Evitar.

## Registrar um termo

1. **Procurar antes:** o termo, ou outro com o mesmo sentido, já está no glossário, no glossário do repositório central ou no código? Se estiver, usar o que existe.
2. **Testar em frases reais:** pôr duas ou três opções em frases sobre a mudança ("a tarefa vertical entrega...", "o leitor vê..."). Fica a que lê melhor e não colide com outro termo.
3. **Testar a definição** e a coluna "Evitar": procurar o termo e cada palavra de "Evitar" no repositório (`grep -ri`; num livro, em todos os capítulos, e não só no que está sendo escrito) e ler cada uso. A definição não contraria nenhum uso certo do termo, nem alcança mais ou menos do que ele; a palavra que tem outro sentido certo em algum texto só entra em "Evitar" com o que separa os dois, como em "modelo (sozinho)".
4. **Mostrar ao usuário** o termo, a definição de uma linha e o que evitar, e esperar a confirmação.
5. Incluir a linha na tabela por assunto, ao lado dos termos que a explicam ou que ela explica; sem nenhum, no fim da tabela. As linhas que já existem não mudam de ordem. Termo trocado: a palavra antiga vai para Evitar na linha do novo, e o código, os textos e as tarefas abertas que usam a antiga viram uma tarefa (skill `github-criar-tarefa`).

## Conferir o termo já escrito

Vale para cada linha que a branch criou ou mudou no `documentacoes/glossario.md` sem esta skill e, na dúvida, como em outra sessão, também para a linha que talvez já tenha passado por ela. Antes do PR, para cada uma (`git diff "origin/<base>...HEAD" -- documentacoes/glossario.md`):

1. Fazer "Procurar antes", "Testar em frases reais" e "Testar a definição", da seção acima, sem contar a própria linha entre o que se acha.
2. Acertar na branch a definição ou o "Evitar" que não passou. Se o errado é o uso, e não a definição, ele é corrigido na branch quando está no texto que ela já muda; fora dele, vira tarefa (skill `github-criar-tarefa`).
3. Não parar para confirmar a linha: o termo, a definição e o "Evitar" vão no pedido de aprovação do PR, com o que mudou nesta conferência. Só o nome que não passou, e que por isso seria trocado, é mostrado ao usuário antes.
4. Linha retirada: procurar o termo no repositório. Se alguém ainda o usa, a linha volta; senão, a retirada vai no pedido de aprovação do PR, com o motivo.

## Conferir

Quando o usuário pedir uma conferência: procurar no repositório (`grep -ri`) as palavras da coluna Evitar e os sinônimos dos termos, e listar arquivo e linha de cada uso. Não trocar nada sem pedido.

## Num livro

O glossário de `documentacoes/` é o vocabulário de quem escreve. Se o livro tiver um glossário para o leitor (por exemplo, um capítulo `glossario.qmd`), o termo técnico entra também lá, na ordem que esse glossário já tem, com a tradução quando vier do inglês, e o texto o usa em itálico na primeira ocorrência.

## Regras

- Definição curta: uma linha, sem exemplo longo.
- Um termo com dois sentidos vira dois termos.
- Tudo em português; termo em inglês só quando é o nome consagrado, com a tradução na definição.
