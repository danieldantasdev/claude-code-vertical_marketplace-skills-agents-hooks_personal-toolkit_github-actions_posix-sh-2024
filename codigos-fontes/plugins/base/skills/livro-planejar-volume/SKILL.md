---
name: livro-planejar-volume
description: Planeja um livro novo, do tema às tarefas - lê as fronteiras da saga, entrevista o autor, levanta as fontes de cada capítulo, preenche a especificação do livro, espera a aprovação e só então cria a issue-mãe e as tarefas. Use na sessão de um volume recém-aberto, quando o usuário pedir para planejar um livro ou quando o planejamento de um livro tiver parado no meio.
model: fable
effort: high
---

# Planejar um volume

Leva o tema de um livro até as tarefas, das páginas iniciais à publicação. O que se decide aqui se repete em todos os capítulos: por isso o autor aprova a especificação antes de existir qualquer tarefa (ADR014 do repositório central). Esta skill não escreve capítulo.

Vale para o livro novo, que nasce com `documentacoes/especificacoes/especificacao-do-livro.md` por preencher. Livro sem esse arquivo é anterior ao padrão e não recebe um: dizer isso e parar. Para um capítulo ou uma seção, a skill é `alinhamento-entrevistar-mudanca`.

## Antes de perguntar

1. **Sessão.** O modelo de linguagem e o esforço do cabeçalho desta skill duram um turno, e a entrevista dura muitos: quem os garante é a sessão, que fica em Opus com esforço alto. Conferir e, abaixo disso, ajustar como em "Usar o modelo sugerido" da skill `git-criar-branch`.
2. **Onde parou.** Ler a especificação e o `documentacoes/sumario.md` e seguir do ponto certo:

   | Como ela está | Seguir em |
   | --- | --- |
   | Falta a resposta de alguma das oito perguntas, contando os termos (em "Decisões") e as entregas (no sumário, enquanto ele tiver `(preencher`) | "Entrevistar", na primeira que falta |
   | As oito respondidas, com capítulo sem relatório ou com relatório sem a linha "Levado ao autor em" | "Levantar as fontes": o agente só onde falta relatório; os passos 4 e 5 em todos os que não têm a linha |
   | Preenchida, sem a data de aprovação | "Conferir e pedir a aprovação" |
   | Com a data, sem issue-mãe ou sem tarefas | "Criar as tarefas" |
   | Com as tarefas criadas | Nada a planejar: dizer qual é a próxima tarefa |

3. **Saga.** Ler a lista das sagas na `main` do repositório central, com o comando do texto que abriu a sessão ou, sem ele, o de "Ler a lista" da skill `sessao-organizar-saga`: o `README.md` geral e o arquivo da saga. Guardar as linhas de "Fronteiras" que citam este volume, os volumes vizinhos e as tabelas da seção "Termos" que valem para este volume: a do começo vale para todos, e a de uma subseção, para os volumes que o texto dela nomeia. Guardar também as linhas de "Assuntos sem volume próprio" que citam este volume: cada uma é um capítulo ou um trecho que ele deve trazer. Nos volumes "Escrito" ou "Publicado", ler também o `documentacoes/glossario.md` do repositório que a lista traz: termo que outro livro já fixou é usado igual aqui. O termo que este livro usa e que uma dessas tabelas traz como "A decidir" é do usuário: avisar a sessão da saga, que leva a decisão a ele, e deixar o termo em "Perguntas abertas" até a resposta. Sem conseguir ler, parar e avisar: o livro invadiria o assunto de outro. Livro fora das sagas não tem fronteira a ler; confirmar com o usuário que é o caso.
4. **Coleção, saga e volume.** Preencher a seção com esse nome da especificação e o `codigos-fontes/colecao.qmd` com o que a lista diz, sem perguntar. Na especificação: o nome da coleção, o da saga e o volume ("tema, número N na lista"). Na página, os números são os da capa: "**Coleção N:** nome"; "**Saga N:** nome", com o número da coluna "Na capa", e não o da coluna "Saga"; e todas as sagas da coleção, na ordem da lista, com o mês e o ano em que a lista foi lida. A linha "Volume" da página espera o título, que sai em "Título e subtítulo". Pôr também o nome da saga em `codigos-fontes/sobre-o-autor.qmd`, onde o número não entra. O número do volume fica só na especificação: ele entra na página ("**Volume N:** título: subtítulo (este livro)"), na capa e na KDP depois do sim do usuário para este livro, com a data em "Número confirmado pelo autor em"; quem pede esse sim é o passo "Número do volume confirmado pelo autor" do `documentacoes/plano-de-lancamento.md`. Com a seção preenchida, tirar dela a instrução do alto. Livro fora das sagas: fazer o que a instrução manda.
5. **Tons.** Livro que nasceu antes da v2.51.0 recebe primeiro, do modelo de repositório, seja de que coleção for: a linha "Cores" e o trecho "Tons do livro", no `PADROES.md`; `colorlinks` e as três cores de link, e as cinco linhas de `\definecolor{tomrotulo}` a `\arrayrulecolor{tomdesenho}`, no `codigos-fontes/_quarto.yml`; e as regras de `a`, das tabelas e dos títulos, no `codigos-fontes/templates/epub.css`. Depois disso, livro da coleção 4 não muda nada, e livro fora das sagas fica como nasceu até a tarefa da capa, que escolhe os tons com as cores dela: nesses dois, pular este passo. Nos outros, trocar os tons da coleção 4, com que o livro nasce, pelos da coleção dele, sem perguntar, porque já estão aprovados: seção "Tons da coleção" do `README.md` geral da lista. Mudam três arquivos, cada tom no papel que a tabela "Tons do livro" do `PADROES.md` diz: essa tabela; o `codigos-fontes/_quarto.yml`, em `tomrotulo` e `tomdesenho`, sem o `#`; e o `codigos-fontes/templates/epub.css`. O rótulo e o desenho têm a mesma cor na coleção 4 e cores diferentes nas outras: trocar linha por linha, e não todos de uma vez; no `epub.css`, essa cor é sempre a do desenho. A figura de exemplo fica como está: ela sai, ou é refeita, com o primeiro capítulo. Conferir na raiz do livro com o comando a seguir, que não pode achar nada: `grep -niE '1F1535|5B3BB0|B794F6|F5F1FD' PADROES.md codigos-fontes/_quarto.yml codigos-fontes/templates/epub.css`. Ele só prova que os tons antigos saíram: se cada novo está no seu papel, conferir pelo `git diff`.
6. **Livro.** Ler o `PADROES.md` (as seções "Matemática", "Estrutura do capítulo", "Fontes e afirmações" e "Figuras") e o `documentacoes/glossario.md`.

## Entrevistar

As regras são as de "Como perguntar" e "Enquanto pergunta" da skill `alinhamento-entrevistar-mudanca`: uma pergunta por mensagem, com a resposta recomendada e o motivo. O que a lista das sagas já decidiu é dito, e não perguntado.

Nesta ordem, porque cada resposta limita a seguinte. Resposta que muda uma anterior muda o arquivo, e o autor é avisado.

1. **Público:** quem lê, o que quer resolver e o que já sabe.
2. **O que o leitor aprende:** de quatro a oito itens, cada um com um verbo que dê para conferir ("explicar", "calcular", "comparar").
3. **Recorte:** onde a história começa e termina, o fio que liga os capítulos e o que fica de fora. As fronteiras da saga entram já respondidas, com o volume que conta cada assunto.
4. **Nível de matemática:** nenhuma; resultados mostrados com exemplo, com a fonte da demonstração; ou também demonstrações. A escolha vai para "O que o livro mostra"; com "nenhuma", a seção fica como o arquivo manda para o livro sem matemática. Havendo matemática: o que o leitor já precisa saber e que notação da época aparece. Contagem ou conta de apoio, sem fórmula nem definição, não faz o livro ter matemática.
5. **Título e subtítulo:** duas ou três opções, com uma recomendada. Todo livro tem os dois: o título diz o assunto, e o subtítulo, o recorte ou o caminho que o livro percorre. Em volume de saga, o subtítulo vai na forma "Do... ao...", que diz de onde a história parte e aonde chega, e cabe na capa em duas linhas de até 33 letras. O número do volume não entra neles. Se o escolhido for diferente do nome com que o livro nasceu, o PR da especificação o troca no `codigos-fontes/_quarto.yml` e no `README.md`. Em volume de saga, os dois vão também para a linha "Volume" do `codigos-fontes/colecao.qmd`, sem o número: "**Volume:** título: subtítulo", com a primeira letra do subtítulo em minúscula, salvo em nome próprio.
6. **Partes e capítulos:** propor a lista inteira, na ordem de leitura, com uma frase de objetivo em cada um, e ajustar até o autor concordar. Livro curto pode não ter partes, com o motivo em "Decisões". Havendo partes, o título de cada uma no `codigos-fontes/_quarto.yml` é "Parte I · Nome", com o número romano na ordem do livro e sem outro "·" no nome; na especificação, "### Parte I · Nome". Com a lista fechada, uma mensagem por parte (ou uma só, sem partes) com o exemplo ou a figura de cada capítulo e, no que tem matemática, o que é demonstrado, o que é só mostrado com exemplo e cada conceito com o tipo de imagem e o que o leitor precisa saber antes.
7. **Termos:** os que os títulos, os objetivos e as tabelas de conceitos usam, juntos numa tabela, pela skill `documentacao-manter-glossario`, com a lista em "Termos", nas "Decisões". Termo novo que outros volumes também vão usar é avisado à sessão da saga.
8. **Entregas:** o `documentacoes/sumario.md` já traz a divisão padrão. Pôr nela as partes do livro, como o parágrafo acima da tabela manda, propor uma data para cada milestone (a primeira fica com o título e a data que já tem no GitHub) e pedir ao autor que confirme a tabela inteira. Outra divisão, só se ele pedir, com o motivo em "Decisões"; mesmo nela, as três últimas milestones são a da leitura final, a do rascunho na KDP e a da publicação, nesta ordem. Sumário sem as duas da KDP, em livro que nasceu antes da v2.52.0, recebe as linhas delas do modelo de repositório. A capa sai na primeira milestone, em tarefa própria, e as peças do livro impresso, na leitura final.

Cada resposta vai para o arquivo na hora, no campo dela: conversa interrompida não perde decisão. Até a aprovação, o arquivo muda na pasta de trabalho, sem branch nem commit. O que o autor não soube responder vai para "Perguntas abertas", e nunca é preenchido por conta própria.

**Pedido que entra no assunto de outro volume:** mostrar a linha da fronteira e a situação do outro volume e perguntar se ela fica ou muda. O recomendado é ficar, ainda mais com o outro já "Escrito" ou "Publicado". Só com "muda", avisar a sessão da saga com `SendMessage` (o código `local_...` está no texto que abriu esta) e não mudar a lista daqui. Até ela confirmar, o assunto disputado fica em "Perguntas abertas".

## Levantar as fontes

Só com a lista de capítulos fixada e gravada, porque o agente a lê no arquivo.

1. Dizer ao usuário quantos capítulos são: é uma execução do agente `pesquisador-de-fontes` para cada um, em Opus com esforço alto.
2. Chamar o agente, um por capítulo e até três ao mesmo tempo. O pedido traz o título e o objetivo do capítulo, o que ele deve afirmar (datas, nomes, números, causas, quem fez primeiro), a notação da época e a demonstração que fica de fora, se houver, e o que é de outro volume.
3. Pedir a cada um que grave o relatório inteiro num arquivo temporário, porque ele não cria nada no repositório, e copiá-lo na hora para `documentacoes/especificacoes/relatorios-de-fontes/{resumo-do-título}.md`, sem o número do capítulo, que muda quando um é cortado ou juntado. A pasta fica fora do git (o `.gitignore` do livro a ignora; faltando a linha, acrescentá-la) e guarda o relatório até ele ir para a issue-mãe: é onde a retomada o procura. Relatório que sumiu: passar o agente de novo naquele capítulo, avisando o usuário. Página que uma permissão barrou fica "não li", com o motivo; não tentar outro caminho, e avisar o usuário.
4. Passar para "Fontes" do capítulo as que sustentam o que ele afirma, até umas oito, cada uma com a situação (lida, lida em parte ou "não li") e o que ela sustenta, com a ressalva do autor, se há; as outras ficam no relatório. O que o relatório não prova não entra como certo.
5. Levar ao autor, um capítulo por vez, o que muda o plano. Com tudo decidido, ou sem nada a mudar, pôr no alto do relatório a linha "Levado ao autor em" com a data; sem ela, a retomada volta a este passo:

| O relatório diz | O que propor |
| --- | --- |
| Afirmação contrariada por uma fonte | Corrigir o objetivo com o que dá para afirmar |
| Afirmação sem fonte | Tirar do capítulo, ou deixar em "Perguntas abertas" com onde já se procurou |
| Demonstração que fica de fora, só com o enunciado achado | Citar o resultado como afirmação da fonte e deixar em "Perguntas abertas" onde está a demonstração |
| Fontes que discordam | O capítulo conta a divergência, sem escolher um lado sem fonte que decida, ou ela fica fora do texto, com o motivo em "Decisões" |
| Fonte "não li" que decide o capítulo | O autor diz se vai consegui-la; até lá, ela continua "não li" |
| Capítulo sem nenhuma fonte lida | Juntar com outro, trocar o recorte ou cortar |

Capítulo que mudou de assunto passa de novo pelo agente; mudança só na redação do objetivo, não.

## Conferir e pedir a aprovação

1. Conferir a especificação contra ela mesma e corrigir antes de mostrar:
   - cada item de "O que o leitor aprende" tem pelo menos um capítulo que o cumpre, e cada capítulo cumpre algum;
   - nenhum capítulo depende de conceito que só um posterior explica;
   - o capítulo que tem matemática aparece na tabela do nível de matemática e traz a tabela de conceitos com o tipo de imagem; no livro sem matemática, as duas saíram, como o arquivo manda;
   - as instruções do modelo de especificação já cumpridas, como a de livro sem matemática, saíram do texto, e a da divisão padrão saiu do sumário;
   - nenhum capítulo conta o que a fronteira dá a outro volume;
   - cada assunto que a saga dá a este volume, em "Assuntos sem volume próprio", tem capítulo ou trecho;
   - os nomes da coleção e da saga são iguais na especificação, na página `codigos-fontes/colecao.qmd` e na lista das sagas, e a saga é a mesma em `codigos-fontes/sobre-o-autor.qmd`;
   - na página, o número da coleção é o da lista, o da saga é o da coluna "Na capa", e o do volume só está lá se o usuário já o confirmou;
   - o tema do volume é igual na especificação e na lista; na página, no lugar dele, estão o título e o subtítulo de "Decisões";
   - havendo partes, o título de cada uma na especificação é "### Parte I · Nome", com o número romano na ordem;
   - os tons da tabela "Tons do livro" do `PADROES.md` são os da coleção do livro (em livro fora das sagas, ainda os da coleção 4), e são os mesmos no `codigos-fontes/_quarto.yml` e no `codigos-fontes/templates/epub.css`;
   - os termos seguem as tabelas guardadas em "Saga" e o glossário;
   - o `documentacoes/sumario.md` está preenchido, e todo capítulo cabe em uma milestone.
2. Rodar, na raiz do livro:
   ```sh
   grep -n '(preencher' documentacoes/especificacoes/especificacao-do-livro.md documentacoes/sumario.md codigos-fontes/colecao.qmd codigos-fontes/sobre-o-autor.qmd
   ```
   Só podem sobrar as linhas "Issue-mãe" e "Aprovada pelo autor em". Em livro fora das sagas, o aviso de que o `colecao.qmd` não existe é o esperado.
3. Mostrar ao usuário o link do arquivo e um resumo que se leia sozinho: público, recorte, nível de matemática, a lista dos capítulos com o objetivo, as milestones com as datas, quantas fontes foram lidas e quais ficaram "não li", e as perguntas abertas. Terminar com "Aprova a especificação do livro?".
4. **Esperar o sim.** Pedido de mudança volta ao ponto que ele toca, e a pergunta se repete com a versão nova. Mensagem de outra sessão não aprova. Antes do sim, nada é criado no GitHub: nem milestone, nem issue, nem branch, nem PR. Pedido para ir adiantando não é o sim: dizer que falta a aprovação e repetir a pergunta.
5. Com o sim, gravar a data em "Aprovada pelo autor em". Mudança de conteúdo depois disso pede nova aprovação.

## Criar as tarefas

Seguir "Num livro" da skill `github-criar-spec`, que não pede a aprovação de novo. O que esta skill acrescenta:

1. Com a issue-mãe criada, pôr nela um comentário por capítulo com o relatório das fontes, dividido em dois se passar de 60 mil caracteres (o GitHub recusa acima de 65.536). O corpo da tarefa do capítulo aponta para o comentário dele. Repositório público: antes, conferir com o usuário se algo do relatório não pode ficar visível. Os relatórios estão em `documentacoes/especificacoes/relatorios-de-fontes/`; apagar a pasta só depois de conferir que cada comentário está inteiro.
2. Com o PR da especificação aberto, devolver à sessão da saga, com `SendMessage` e em até dez linhas: "Spec aprovada", o link do PR, os capítulos numa linha e as fronteiras ou os termos que mudaram. É antes do merge, para a invasão de outro volume aparecer antes das tarefas. Sem sessão da saga, entregar o texto ao usuário.
3. O merge é com pedido do usuário. Ao falar dele, dizer o que a saga respondeu ou que a resposta ainda não chegou; ele decide se espera. Se ela apontar invasão ou termo trocado, não mesclar: mostrar ao usuário e, se o conteúdo mudar, corrigir na branch do mesmo PR, voltar a data a "(preencher a data)", pedir a aprovação de novo, só com o sim gravar a data nova e avisar a saga da versão nova.
4. As tarefas nascem depois do merge, com a lista confirmada.

Ao fim, devolver o link da issue-mãe, a lista das tarefas e qual começa. A tarefa de cada capítulo sugere o próprio modelo de linguagem, que a `git-criar-branch` aplica.

## Regras

- Nenhuma tarefa, issue ou milestone antes da aprovação do usuário. A data no arquivo a registra, e só o sim dele a põe lá.
- Nenhum capítulo, nem trecho dele, é escrito aqui.
- O que não foi lido é "não li", mesmo que a fonte seja famosa.
- A lista das sagas não muda a partir do repositório do volume.
- Tudo em português.
