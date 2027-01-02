---
name: sessao-organizar-saga
description: Coordena os livros em três níveis de sessão, coleção, saga e volume - a sessão da coleção cuida dos anos, da ordem das sagas e das fronteiras entre elas; a da saga mostra o próximo volume, cria o repositório com a confirmação do usuário e abre a sessão do volume já dentro dele. Use quando o usuário quiser começar um volume novo de uma saga, abrir a sessão de uma coleção ou de uma saga, saber o andamento dos livros ou quando uma sessão de volume ou de saga devolver o andamento.
---

# Organizar a coleção, as sagas e os volumes

Uma sessão por coleção coordena as sagas, uma por saga coordena os volumes, e uma por volume escreve (ADR014 do repositório central). O que uma precisa saber da outra fica em arquivo, e não na conversa: a pasta `documentacoes/livros/` do repositório central guarda a lista dos volumes, as fronteiras entre eles e os termos comuns. A lista tem os mesmos três níveis: a coleção reúne sagas do mesmo assunto, a saga reúne volumes, e cada volume é um livro.

## Papel de cada sessão

| | Sessão da coleção | Sessão da saga | Sessão do volume |
| --- | --- | --- | --- |
| Faz | Mostra o andamento da coleção, confere os anos, cuida da ordem das sagas e das fronteiras entre elas e abre a sessão de cada saga | Mostra o próximo volume, cria o repositório, abre a sessão do volume e cuida do arquivo da saga | Planeja, escreve e revisa um livro |
| Não faz | Não abre volume nem fala com a sessão de um volume | Não escreve capítulo nem mexe no repositório de um volume depois de aberto | Não muda a lista das sagas: devolve à sessão da saga |
| Devolve a | Ninguém: responde ao usuário | Sessão da coleção | Sessão da saga |
| Pasta | O repositório central, em worktree próprio, porque outras sessões usam o mesmo clone, com acesso à pasta da coleção | Como a da coleção, em outro worktree, com acesso à pasta da saga | O repositório do volume, dentro da pasta da saga |
| Lugar na lista de sessões do aplicativo | Aninhada na `livros-central` | Aninhada na da coleção | Aninhada na da saga |
| Nome | `colecao-{nome por extenso}`, como `colecao-a-origem` | `saga-{nome por extenso}`, como `saga-historias-das-linguagens-de-programacao` | `livro-{nome por extenso}`, como `livro-historia-do-java` |
| Modelo de linguagem | Opus, esforço de raciocínio alto | O mesmo da coleção | O mesmo para abrir; depois, o que cada tarefa sugere (skill `git-criar-branch`, "Usar o modelo sugerido") |

A sessão da coleção e a da saga ficam em Opus alto também nas tarefas da lista, mesmo que elas sugiram menos (na `git-criar-branch`, vale como escolha do usuário): o aplicativo não abre sessão acima da que a abre, e a do volume precisa nascer em Opus alto.

**Nome por extenso:** nos três níveis, o nome da sessão vai em minúsculas, sem acento e sem pontuação, com hífen entre as palavras, e nada é abreviado nem cortado. Na coleção e na saga, ele leva o título inteiro da lista (o da coleção, sem o "Coleção N ·"), com os artigos e as preposições. No volume, o nome é `livro-historia-`, a preposição que o tema pede (`do`, `da`, `de`, `dos` ou `das`) e o tema inteiro da lista, sem o artigo do começo, como `livro-historia-do-csharp` e `livro-historia-da-probabilidade`. Sinal que muda o sentido sai por extenso: C# é `csharp`, .NET é `dotnet`. Nos três níveis, se o `start_session` recusar o título pelo tamanho, abrir com o que couber e pôr o nome inteiro com `set_session_title`.

**Pastas dos livros:** os repositórios dos volumes ficam em `~/repos/github/projetos/livros/`, com a mesma divisão das sessões: `{nome da sessão da coleção}/{nome da sessão da saga}/{nome do repositório}`. O livro da contagem, por exemplo, fica em `colecao-a-origem/saga-historias-da-computacao/`. As pastas da coleção e da saga levam o nome inteiro da sessão, mesmo quando o nome do repositório encurta o da saga. Em comando e em pedido de acesso, o caminho vai por extenso, sem o `~`.

**Aninhamento:** a sessão nasce aninhada na que a abre. Por isso só a `livros-central`, a sessão que recebe os pedidos sobre os livros, abre a de uma coleção (sem ela, ver "Qual abrir"), só a da coleção abre a de uma saga, e só a da saga abre a de um volume, e nenhuma das três é solta com `detach_session`: soltar não se desfaz por ferramenta. A sessão que ficou fora do lugar quem move é o usuário, no menu dela, em "Aninhar em": dizer a ele qual e dentro de qual.

**Coleção de uma saga só:** tem as mesmas sessões das outras, a da coleção e a da saga, para os três níveis serem iguais em todas. A sessão da coleção que nasceu com os dois papéis, quando a regra era outra, deixa o da saga, mesmo que o texto que a abriu diga o contrário: não abre volume nem cria o repositório dele e, no próximo pedido do usuário, oferece abrir a da saga, se "Qual abrir" o permitir num pedido sobre essa saga; se não, diz o que falta. Com um não, segue só com o papel da coleção: volume novo espera a sessão da saga, oferecida de novo só quando o usuário pedir um volume ou quando um volume já começado devolver o andamento, que ela leva ao usuário. Com o sim, os volumes que têm sessão passam a devolver à da saga, e é ela que os avisa, pelo texto de "Iniciar"; pedir ao usuário que os aninhe nela.

## Quem muda o quê na lista

| Mudança | Quem faz |
| --- | --- |
| Ano, marco e a ordem dos volumes que muda com eles | Sessão da coleção |
| Saga nova ou ordem das sagas | Sessão da coleção |
| Termo comum, assunto sem volume próprio e fronteira entre volumes de sagas diferentes | Sessão da coleção; só a fronteira que falta para abrir um volume vai no PR que o abre, pela sessão da saga, que avisa a da coleção |
| Situação e repositório do volume, volume novo, com o ano que ela mesma confere na fonte, e fronteira entre volumes da mesma saga | Sessão da saga |
| Limite de volumes abertos | Só o usuário |

- Fronteira entre duas coleções: muda a sessão da coleção que recebeu o pedido. Ela avisa a da outra coleção, se estiver aberta, também quando a fronteira entrou no PR que abriu um volume.
- Sem sessão da coleção aberta, a da saga oferece ao usuário a frase para pedi-la na `livros-central`. Se ele não quiser, leva o assunto a ele e, com o sim, faz a mudança. A tarefa que confere os anos da coleção fica de fora: é sempre da sessão da coleção.
- Antes de mudar, ver os PRs abertos que mexem na lista (o segundo comando de "Limite") e os arquivos de cada um (`gh pr diff <número> --repo "$central" --name-only`). Com um deles no mesmo arquivo, esperar o merge e dizer ao usuário que PR segura a mudança: os dois `README.md` são de todas as sessões, e a segunda mudança partiria de uma lista velha.

## Abrir a sessão da coleção ou a da saga

Se esta já é a sessão pedida, seguir para "Ler a lista". Senão:

1. **Qual abrir.** Ler a lista e ver a coleção do pedido:
   - pedido sobre a coleção ou coleção com ano a conferir: só a sessão da coleção. Com ano a conferir, a da saga não teria volume para abrir, e só se abre a da que já tem volume "Aberto", "Escrito" ou "Publicado", para cuidar dele;
   - pedido sobre uma saga ou um volume, com os anos conferidos ou com volume já "Aberto", "Escrito" ou "Publicado" na saga: a da saga, se esta é a sessão da coleção. Se não é, só a da coleção, se faltar, e pedir ao usuário que peça a saga lá, para ela nascer aninhada. No limite de volumes abertos, a da saga só se abre se ela já tiver volume aberto ou "Escrito" com tarefa do rascunho na KDP ou da publicação aberta.

   Procurar cada uma com `list_sessions`, com `limit` 200 (o padrão mostra só as 20 mais recentes), pelo nome da tabela, e também as das sagas da coleção e as dos volumes delas, para ligar a nova a elas. A que existe não se abre de novo: devolver o link dela. Cada coleção e cada saga tem uma só em uso: não contam a arquivada nem a que termina em "(até a N)" ou "(anterior)", que já passou o trabalho à seguinte.

   A da coleção só se abre na `livros-central`. Se esta é outra sessão, não abrir: devolver ao usuário o link da `livros-central` e a frase para ele colar lá, "Abra a sessão <nome da coleção>, pela skill `sessao-organizar-saga`", com a saga ou o volume do pedido. Sem `livros-central` na lista de sessões, perguntar ao usuário de que sessão a da coleção deve nascer: se for desta, abrir aqui; se for de outra, entregar a mesma frase para ele colar lá.
2. **Iniciar.** Com o sim do usuário, escrito nesta sessão e dado sabendo o nome da que vai abrir, `start_session`: `initiation` `user_asked`, `context` `fresh`, `cwd` com o clone do repositório central, `use_worktree` verdadeiro, `title` com o nome da tabela, `model` e `effort` em Opus alto, o texto abaixo no `prompt` e, no `background`, que é obrigatório, o andamento da coleção e como o usuário quer as respostas. Se esta sessão estiver abaixo de Opus alto, abrir com os dela e pedir no `prompt` que a nova se ajuste antes de começar (`set_session_model` e `set_session_effort` em `self`).
   - Coleção: "Esta é a sessão da coleção <N>, <nome da coleção>. Siga a skill `sessao-organizar-saga`: mostre o andamento da coleção e pergunte ao usuário o que fazer primeiro". Já havendo sessão de saga dela, acrescentar: "Sessões de saga abertas: <nome e código `local_...` de cada uma>". Se o pedido era sobre uma saga ou um volume, acrescentar: "O usuário quer a saga <nome>: comece perguntando se é para abrir a sessão dela".
   - Saga: "Esta é a sessão da saga <nome da saga>, da coleção <N>, <nome da coleção>. Siga a skill `sessao-organizar-saga`: mostre o próximo volume e pergunte ao usuário se é para abri-lo. Devolva o andamento à sessão da coleção (`<código local_... dela>`)". Já havendo volume "Aberto", "Escrito" ou "Publicado" na saga, acrescentar: "Volumes da saga já começados: <tema, situação e código `local_...` da sessão de cada um, ou "sem sessão">. Avise a sessão de cada um de que o andamento agora vem para esta, com o código desta". Com volume "Aberto" na saga ou com ano a conferir na coleção, trocar "mostre o próximo volume e pergunte ao usuário se é para abri-lo" por "mostre o andamento da saga e pergunte ao usuário o que fazer". Com ano a conferir, acrescentar também: "Nenhum volume novo se abre antes da conferência dos anos".
   - Nas duas, acrescentar: "Peça acesso, com `request_directory`, à pasta <caminho completo da pasta dela> e continue trabalhando na pasta atual". É a pasta da coleção ou a da saga, como em "Pastas dos livros", criada antes por esta sessão, com `mkdir -p`, se ainda não existir. Com o acesso negado, ou sem a ferramenta, a sessão nova segue sem ele, avisa o usuário e só pede de novo quando precisar gravar na pasta.

   Recusado porque o aplicativo não conhece a pasta (nunca se abriu uma sessão nela): não trocar por `use_worktree` falso, que poria a sessão no clone que as outras usam. Pedir ao usuário que abra uma sessão nessa pasta pelo aplicativo e tentar de novo; recusado outra vez, entregar a ele o texto do `prompt` para colar numa sessão com worktree.
3. **Ver se começou.** Com `get_session`: `state` diferente de `failed`, pasta no worktree dela, nome, modelo e esforço certos. Depois, o lugar: a sessão nova fica aninhada nesta. Não soltar, e conferir se `nestedUnder` traz o código desta sessão (sem o campo, `parentSessionId`, com `detached` falso).

   Devolver o link. Aberta a da coleção quando já há sessão de saga dela, avisar cada uma, com o código da nova, e pedir ao usuário que as aninhe nela. Aberta a da saga quando um volume dela já tem sessão, quem avisa a sessão do volume é a nova, pelo texto de "Iniciar", porque o texto de abertura do volume traz o código da antiga. Pedir ao usuário que aninhe a do volume na nova.
4. **Falhou logo ao abrir.** O aplicativo só cria worktree em repositório que o usuário marcou como confiável, e a falta de confiança aparece de dois jeitos. Se o `start_session` recusa na hora, o botão "Trust repository" está nesta sessão: pedir o clique e, com a resposta do usuário, repetir a mesma chamada, até duas vezes, porque a confiança pode demorar a ser gravada. Se ele responde como se tivesse aberto e o estado é `failed`, o botão está dentro da sessão que falhou: pedir que o usuário o clique lá, e a mesma sessão retoma com o texto que recebeu. Nesse caso, não abrir outra; conferir de novo depois da resposta dele. Sem o botão, com a segunda repetição recusada ou com nova falha da sessão depois do clique, mostrar ao usuário o que o aplicativo diz e parar.

Uma sessão só abre outra com o pedido do usuário escrito nela. O aplicativo também barra: recusa o `start_session` no turno que outra sessão começou, salvo o primeiro da sessão nova, e o modo automático pode bloquear a abertura que o usuário não pediu ali. O volume só se abre com o pedido do usuário escrito na própria sessão da saga. Por isso a sessão nova começa perguntando, e quem a abriu diz ao usuário para responder lá.

Para uma pergunta só sobre o andamento, não é preciso abrir sessão: ler a lista e responder. Sem `start_session`, dizer ao usuário para abrir uma sessão nova num worktree próprio do repositório central, com a mesma frase.

## Ler a lista

Sempre da `main` no GitHub, que é a versão que vale, e não de memória nem de um clone que pode estar atrasado:

```sh
central=danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024
gh api "repos/$central/contents/documentacoes/livros/README.md" -H "Accept: application/vnd.github.raw"
```

O `README.md` traz as coleções, a coleção de cada saga, o limite de volumes abertos, as fronteiras, os assuntos sem volume próprio, os termos e o caminho de cada arquivo, a partir de `documentacoes/livros/`, que se lê do mesmo jeito. Cada coleção tem uma pasta em `colecoes/`, com um `README.md`, que diz quantos anos faltam conferir em cada saga, e um arquivo por saga. Sem conseguir ler, parar e avisar: não abrir volume sem conhecer as fronteiras.

## Coordenar a coleção

Na sessão da coleção, nesta ordem:

1. **Andamento.** Mostrar as sagas da coleção na ordem da lista, com quantos anos faltam conferir em cada uma, os volumes abertos e os escritos, e dizer o próximo passo.
2. **Conferência dos anos.** Com ano por conferir, este é o próximo passo, e nenhuma sessão de saga se abre antes dele, salvo a da que já tem volume "Aberto", "Escrito" ou "Publicado"; a que já existe espera, sem abrir volume. Procurar a tarefa que confere os anos da coleção (`gh issue list --repo "$central" --state open --search "confere os anos da coleção" --limit 100`, escolhendo pelo número da coleção no título). Existindo, mostrá-la e oferecer começá-la aqui; não existindo, propor criá-la. Antes da branch dessa tarefa, a milestone que ainda se chama `Coleção N · Nome` ganha o número da versão (`PADROES.md` do repositório central, "GitHub"). Na conferência, abrir a página que cada marco liga, ou a que se vai ligar no marco "a conferir", e ler nela o acontecimento e a data; o título da página, o resumo da busca e a memória não bastam. A página que não abre, que não traz os dois ou que traz outra data segue "Ordem dos volumes", no `README.md` geral: rever o ano, outra página, a nota no arquivo da saga ou "sem fonte; ...", e o mês só entra quando a fonte o diz sem dúvida.
3. **Próxima saga.** Com os anos conferidos na `main`, recomendar a primeira saga da lista que ainda tem volume por abrir e perguntar ao usuário qual abrir. O limite de volumes abertos vale para todas as coleções juntas: no limite, dizer quais estão abertos e não abrir outra saga, que não teria vaga para um volume, salvo a que está sem sessão e já tem volume aberto ou "Escrito" com tarefa do rascunho na KDP ou da publicação aberta.
4. **Coleção terminada.** Com todos os volumes "Escrito" ou "Publicado", dizer isso ao usuário e mostrar a coleção seguinte. Quem decide passar a ela é ele.

## Abrir um volume

Na sessão da saga:

1. **Preparo.** Conferir se a skill `livro-planejar-volume` está entre as disponíveis. Sem ela, parar aqui e dizer ao usuário: o repositório ficaria criado, e uma vaga ocupada, sem ninguém para planejar o livro.
2. **Limite.** Contar os volumes com a situação "Aberto" em todas as sagas, mais os que um PR ainda não mesclado abre. O primeiro comando roda no clone do repositório central e mostra os volumes abertos na `main` (saída 1, sem nenhuma linha, quer dizer nenhum); o segundo, os PRs abertos que mexem na lista:
   ```sh
   git fetch -q origin main && git grep -E '^\| [0-9]+ \|.*\| Aberto \|' origin/main -- documentacoes/livros/colecoes
   gh pr list --repo "$central" --state open --limit 100 --json number,title,files --jq '.[] | select(any(.files[]; .path | startswith("documentacoes/livros/"))) | "\(.number) \(.title)"'
   ```
   Em cada um, `gh pr diff <número> --repo "$central" | grep -E '^\+\| [0-9]+ \|.*\| Aberto \|'` mostra os volumes que ele abre. No limite, dizer quais estão abertos e parar: só o usuário o aumenta.
3. **Anos da coleção.** Nenhum volume se abre numa coleção que tem ano por conferir, porque a ordem dos volumes ainda pode mudar. Ver no `README.md` geral a coleção desta saga e ler o README da coleção: basta uma saga com a coluna "Anos a conferir" acima de zero, mesmo que não seja esta, para parar aqui. Dizer ao usuário quantos faltam em cada saga e que a conferência é da sessão da coleção: devolver o link dela ou, se não houver, oferecer ao usuário a frase para pedi-la na `livros-central`. Com a conferência na `main`, o usuário pede o volume de novo. O marco "sem fonte", explicado no arquivo da saga, não impede.
4. **Escolher.** Mostrar os próximos da lista, com uma recomendação e o motivo. Quem escolhe é o usuário, nesta sessão: o sim repassado por outra não vale. O sim para o volume cobre a tarefa, o commit e o PR da lista; o repositório e o merge têm confirmação própria. Tema fora da lista entra nela primeiro, com o marco conferido na fonte (como em "Conferência dos anos"), a posição e as fronteiras; os volumes seguintes mudam de número, e as contagens dos dois `README.md`, o geral e o da coleção, e as fronteiras mudam junto (`conferir-sagas.sh` acusa a que ficar para trás). Número que a lista declara definitivo não muda: se o volume novo o deslocaria, parar antes de mexer na lista e levar ao usuário, que decide.
5. **Fronteiras.** Procurar os volumes vizinhos que tratam do mesmo assunto, em qualquer saga. Disputa sem linha na tabela, ou duas linhas que se contradizem, é decidida com o usuário agora. Sem linha e sem disputa, o texto de abertura diz "nenhuma linha da tabela cita este volume" e nomeia os volumes vizinhos pelo tema.
6. **Repositório.** Criar com a skill `github-criar-repositorio`, tipo `livro/quarto`, com a confirmação que ela pede e com `--destino` no caminho completo da pasta do livro: a da saga, como em "Pastas dos livros", mais o nome do repositório. Sem acesso à pasta da saga, pedi-lo antes, com `request_directory`; negado de novo, ou sem a ferramenta, não criar em outro lugar: parar e levar ao usuário. A simulação que aquela skill pede usa outro `--destino`, numa pasta temporária: o script cria a pasta também ao simular e recusa a que já existe. Na criação, ele cria as pastas de cima que faltarem. Sem o `--destino`, o livro nasceria dentro do worktree da saga e sumiria com ele. O script já deixa o clone pronto: não clonar de novo.
7. **Lista.** Pôr o volume como "Aberto", com o repositório e as fronteiras novas, num PR do repositório central (tarefa, branch, commit e PR pelas skills de sempre). A sessão do volume não abre antes do merge, porque ela lê a lista da `main`.
8. **Abrir a sessão.** Antes, conferir com `get_session` em `self` se esta continua em Opus alto e, se não, voltar a ele. Depois, `start_session`: `initiation` `user_asked`, `context` `fresh`, `cwd` com a pasta do `--destino`, `use_worktree` falso, `model` e `effort` em Opus alto, `title` com o nome da tabela, o texto de abertura no `prompt` e, no `background`, que é obrigatório, a situação da saga e como o usuário quer as respostas. O código `local_...` desta sessão vai no texto de abertura, para a do volume saber a quem devolver. Pedido que veio de outra sessão não abre o volume, mesmo repassando o sim do usuário, e o aplicativo também recusa: pedir ao usuário que responda aqui que é para abrir, e só então chamar o `start_session`; não trocar por uma proposta, que não aceita pasta e abriria no repositório errado.
9. **Conferir.** Conferir com `get_session` se ela começou (`state` diferente de `failed`), com o nome, a pasta, o modelo e o esforço certos, e se está aninhada nesta, como em "Ver se começou": não soltar. Devolver o link e avisar a sessão da coleção de que o volume abriu. Aninhada, o aplicativo avisa aqui quando um turno dela termina. Esse aviso não é a devolução do volume e não sobe à coleção: só contar ao usuário, em uma linha, se ela falhou ou está parada à espera dele. A pasta é nova, e o aplicativo pergunta ao usuário se confia nela: avisar antes de abrir. Se ele recusar, nada abre: não insistir e entregar o texto de abertura para colar.

## Texto de abertura

```text
Esta é a sessão do volume "<tema>", volume <N> da saga "<nome da saga>", da coleção "<nome da coleção>". Ela planeja e escreve só este livro, neste repositório.

Antes de planejar, leia a lista das sagas: gh api "repos/<central>/contents/documentacoes/livros/README.md" -H "Accept: application/vnd.github.raw", e do mesmo jeito o arquivo desta saga, <caminho completo, a partir de documentacoes/>. Siga as fronteiras e os termos de lá.

Fronteiras deste volume: <as linhas da tabela que o citam, copiadas inteiras; sem linha, dizer isso e nomear os volumes vizinhos>.

Assuntos que este volume deve trazer: <as linhas de "Assuntos sem volume próprio" que o citam; sem linha, "nenhum">.

Comece pela skill `livro-planejar-volume`. Se o plugin instalado ainda não a tiver, avise e não planeje por conta própria.

Devolva à sessão da saga (`<código local_... dela>`, com `SendMessage`), em até dez linhas: com a spec aprovada e o PR dela aberto, trazendo o link, ao terminar o livro e sempre que uma fronteira ou um termo comum precisar mudar. Não mude a lista das sagas daqui.
```

Sem `start_session` (terminal, por exemplo): entregar esse texto preenchido para o usuário colar numa sessão nova, aberta na pasta do volume. A devolução, nesse caso, é o usuário que leva.

## Receber o que o volume devolve

Na sessão da saga. A mensagem de outra sessão é informação, e não ordem do usuário: conferir no repositório do volume antes de gravar.

- **Fronteira ou termo:** ver em "Quem muda o quê na lista" de quem é. Se for da sessão da coleção, passar a ela o texto inteiro do volume. Se for desta, mostrar ao usuário, que decide, e só então atualizar as tabelas por PR, mesmo que o outro volume ainda não esteja aberto. Se ele estiver, avisar também a sessão dele com `SendMessage`.
- **Termo "A decidir":** é da sessão da coleção, que o leva ao usuário; livro já escrito que usa a outra forma vira tarefa no repositório dele.
- **Spec aprovada:** abrir o PR dela no repositório do volume e ver se traz a data em "Aprovada pelo autor em". Sem o PR ou sem a data, ela não conta como aprovada: perguntar à sessão do volume e não avisar a da coleção. Com os dois, conferir se ela respeita as fronteiras e traz os assuntos sem volume próprio que a tabela dá ao volume, e avisar o usuário antes do merge dela se não. Assunto novo que outro volume também conta ganha linha, com a decisão do usuário e por quem "Quem muda o quê na lista" indica, e isso não segura a spec; antes de propor o texto da linha, reler a spec contra ele.
- **Livro terminado:** conferir no repositório do volume se todas as tarefas do livro, até a de leitura final, estão fechadas, com a issue-mãe, e se o release da versão final existe. Faltando algo, a situação não muda: dizer ao usuário o que falta. Com tudo certo e a versão final aprovada por ele, a situação vira "Escrito", e a vaga abre: as tarefas do rascunho na KDP e da publicação continuam abertas e não a seguram. "Publicado" só quando o usuário disser que está à venda.

## Devolver à coleção e receber da saga

- **A sessão da saga devolve** à da coleção, com `SendMessage` e em até cinco linhas, só o que muda o andamento: volume aberto, spec aprovada, livro terminado, saga sem volume por abrir, sessão da saga encerrada e fronteira ou termo que passa da saga. Dúvida de um livro fica com o usuário e não sobe.
- **A sessão da coleção confere** antes de contar ao usuário: a situação do volume, na lista da `main`, dizendo que PR falta mesclar, se ela ainda não estiver lá; a spec e o livro, no repositório do volume. O que ela decide com ele e muda uma saga volta à sessão dessa saga com `SendMessage`; a do volume recebe pela da saga, para ouvir uma só.
- **Sessão que não responde ou já não existe:** a situação não se perde, porque está na lista: dizer ao usuário e seguir. A fronteira ou o termo sem resposta ainda não está lá: levar ao usuário, e não seguir como se estivesse decidido.

## Encerrar e trocar de sessão

- **Volume terminado:** com a lista atualizada, as tarefas do rascunho na KDP e da publicação fechadas, se o repositório as tem, e sem mudança sem commit nem PR aberto no repositório dele, a sessão da saga oferece arquivar a do volume; arquivar só com o sim do usuário.
- **Conversa longa:** qualquer uma das três recomeça nela mesma, com a passagem de contexto e o `/clear`, para não sair do lugar, mesmo sem outra sessão aninhada nela (skill `sessao-criar-passagem`, "Recomeçar na mesma sessão").
- **Saga parada:** a sessão pode ser arquivada, com o sim do usuário, quando não há volume aberto ou "Escrito" com tarefa do rascunho na KDP ou da publicação aberta nela (que ficaria sem ter a quem devolver), mudança sem commit, PR da lista aberto nem sessão seguinte na mesma pasta. Avisar a da coleção. O estado está na lista, e "Abrir a sessão da coleção ou a da saga" começa outra.
- **Coleção parada:** valem as mesmas condições, e só quando nenhuma sessão de saga dela está aberta.
- **Arquivar leva junto as aninhadas:** o aplicativo arquiva também as aninhadas que dividem o worktree e as que já pararam, salvo a que tem PR aberto próprio. Antes de pedir o sim, ver com `list_sessions`, com `limit` 200, quais têm esta em `nestedUnder` (sem o campo, em `startedBy`) e dizer ao usuário os nomes; com volume ainda aberto entre elas, ou "Escrito" com tarefa do rascunho na KDP ou da publicação aberta, não arquivar.

## Regras

- Nenhum repositório, sessão ou volume aberto sem o sim do usuário.
- A lista só muda pela sessão da coleção ou pela da saga, cada uma na sua parte ("Quem muda o quê na lista"), e por PR; o merge é com pedido explícito.
- O número do volume pode mudar quando a lista ganha outro, salvo o que a lista declara definitivo: não vai para nome de repositório, e só vai para capa ou painel com o sim do usuário.
- Tudo em português.
