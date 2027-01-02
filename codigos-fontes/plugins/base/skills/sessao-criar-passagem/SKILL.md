---
name: sessao-criar-passagem
description: Escreve uma passagem de contexto, um documento curto com o que outra conversa precisa para continuar o trabalho sem reler esta (objetivo, estado, decisões, próximos passos e onde está cada coisa), guarda-a na tarefa e, com o sim do usuário, abre a sessão seguinte já com ela ou, na de um livro e na aninhada, recomeça na mesma. Use ao terminar uma tarefa numa conversa que já foi resumida automaticamente, antes de trocar de conversa ou de agente, ou quando o usuário pedir uma passagem ou um resumo para continuar depois.
---

# Passagem de contexto

Uma conversa longa raciocina pior e custa mais a cada mensagem. É melhor recomeçar limpa, com um documento que guarda o estado, do que depender do resumo automático, que perde detalhes. A passagem é esse documento.

## Onde guardar

- **Trabalho com tarefa:** num comentário da tarefa que vai continuar, que pode ser a próxima e não a que acabou (`gh issue comment "$numero" --body-file "$arquivo"`), com o título `## Passagem de contexto`. Fica junto do trabalho e qualquer conversa acha.
- **Sem tarefa:** num arquivo temporário fora do repositório, com o caminho dito ao usuário. Passagem não é commitada: ela envelhece rápido e engana conversas futuras.

## O que escrever

Curto, para ser lido em um minuto, sem repetir o que já está na tarefa, na spec ou no código:

```markdown
## Passagem de contexto

**Objetivo:** uma frase, com o número da tarefa ou da spec.
**Estado:** o que está pronto, o que está pela metade e em que branch.
**Decisões tomadas aqui:** cada uma com o motivo, se ainda não estiver na tarefa, na spec ou num ADR.
**Tentado e descartado:** o que não funcionou e por quê, para ninguém tentar de novo.
**Próximos passos:** em ordem, o primeiro já pronto para começar.
**Perguntas abertas:** o que depende do Daniel.
**Onde está:** arquivos, comandos e links que a próxima conversa vai usar.
**Sessões ligadas:** a quem esta sessão devolve o andamento e quais devolvem a ela, pelo nome; "nenhuma", se não houver.
**Papel no livro:** só em sessão de livro: coleção, saga ou volume, com o nome da coleção e o da saga (skill `sessao-organizar-saga`, "Papel de cada sessão").
```

## Passos

1. Conferir o estado real antes de escrever: `git status`, `git log origin/main..HEAD`, testes. Escrever o que é, não o que se lembra. Na sessão da coleção e na da saga, cuja pasta não é um clone, não há git a ler: conferir a lista na `main` e as tarefas e os PRs abertos, com `export GH_REPO=` e o nome do repositório central no começo de cada comando, inclusive no que guarda a passagem.
2. Escrever a passagem e mostrar ao usuário.
3. Guardar no lugar certo e devolver o link ou o caminho.
4. Abrir a sessão seguinte, pela seção abaixo (em sessão de livro, em sessão aninhada e na que tem outras aninhadas nela, "Recomeçar na mesma sessão"), se o usuário já disse sim a isso; se ele só pediu a passagem, perguntar antes. Com um não, nada é criado: devolver a frase de continuação e seguir aqui.

A frase de continuação é a que abre a próxima conversa: "Continue a tarefa #12 a partir da passagem de contexto no último comentário" ou, sem tarefa, "Continue o trabalho a partir da passagem de contexto em `<caminho do arquivo>`". Na sessão da coleção e na da saga, ela termina com "e siga a skill `sessao-organizar-saga`", porque a conversa limpa não sabe que coordena.

## Abrir a sessão seguinte

A sessão seguinte é a mesma sessão numa conversa limpa, com o mesmo nome e o mesmo papel. Não é um agente nem uma sessão auxiliar.

1. **Abrir** com `start_session`: `initiation` `user_asked`, `context` `fresh`, `use_worktree` falso (a mesma pasta, com o que ainda não foi commitado), `title` igual ao nome desta sessão (`get_session` com `self`), sem o "(até a N)", e a frase de continuação no `prompt`. Os códigos `local_...` das sessões ligadas vão no `background`, e não no comentário da tarefa.
2. **Modelo e esforço**, em `model` e `effort`: os que o usuário escolheu para a tarefa na conversa ou, sem escolha, os que ela sugere (`tarefa-ler-sugestao`). Sem tarefa, ou na parte da sugestão que falta (`-`), os desta sessão. O aplicativo não abre sessão acima desta: se a tarefa pedir mais, abrir com os desta, e a seguinte se ajusta quando começar a tarefa (skill `git-criar-branch`, "Usar o modelo sugerido").
3. **Soltar** a sessão seguinte com `detach_session`, salvo em worktree, para ela não ficar aninhada nesta nem devolver o andamento para cá.
4. **Conferir** com `get_session` da sessão seguinte: nome, pasta e, fora de worktree, `detached`. O pedido aceito não prova que valeu. Com algo errado, parar antes de renomear e dizer ao usuário.
5. **Renomear esta** com `set_session_title` em `self`: o nome mais "(até a N)", com o número da última tarefa em que se trabalhou aqui, terminada ou não. Sem nenhuma, "(anterior)".
6. **Passar as ligações:** avisar cada sessão que devolve a esta, com `SendMessage`, de que o andamento agora vai para a sessão seguinte, com o código dela. A quem esta devolve, avisar a troca, também com o código.
7. **Devolver o link** da sessão seguinte e, salvo em worktree, oferecer arquivar esta; arquivar só com o sim do usuário.

- Daqui em diante, só a sessão seguinte mexe na pasta: esta não edita, não troca de branch e não faz commit.
- A sessão seguinte já nasce na mesma seção da lista e, se o Remote Control estiver ligado aqui, com ele ligado. Se não vier ligado, dizer ao usuário; ligar é com ele.
- Em worktree, as duas usam a mesma pasta, que some se esta for arquivada: por isso não soltar nem arquivar.
- Falhou ao abrir: não renomear nada, dizer o motivo e devolver a frase de continuação.
- Fora do aplicativo (terminal, por exemplo) não há `start_session`: devolver a frase de continuação para o usuário colar numa conversa nova.

## Recomeçar na mesma sessão

Na sessão da coleção, na da saga e na do volume, sempre, e em qualquer outra que esteja aninhada (`nestedUnder`, em `get_session` com `self`; sem o campo, `parentSessionId`, com `detached` falso) ou que tenha outras aninhadas nela (as que trazem o código desta em `nestedUnder` ou, sem o campo, em `startedBy`, em `list_sessions` com `limit` 200). A sessão seguinte nasceria dentro desta e sairia do lugar, e as aninhadas ficariam na antiga. Com o `/clear`, a sessão é a mesma: ficam o código, o nome, a pasta, a branch e o lugar na lista.

1. **Preparar a frase de continuação** num bloco só, para copiar. No fim dela, e não no comentário da tarefa, vão os códigos `local_...` das sessões ligadas e a conferência, com os valores de agora: "Antes de tudo, confira com `get_session` em `self`: nome <nome>, pasta <pasta>, modelo <modelo>, esforço <esforço> e lugar <código da sessão de cima, ou no topo>. Nome, modelo ou esforço diferente, acerte; pasta ou lugar diferente, me diga antes de continuar".
2. **Pedir ao usuário** que copie a frase, digite `/clear` nesta sessão e, em seguida, cole a frase aqui mesmo. Antes de pedir, conferir que a passagem está guardada e que não há comando rodando em segundo plano.
3. **Parar aí.** Não abrir, renomear, soltar nem arquivar sessão, e não avisar as ligadas: o código desta não muda.

A sessão que saiu do lugar quem move é o usuário, em "Aninhar em". Sem `get_session` (terminal, por exemplo), a frase vai sem a conferência.

## Regras

- Decisão que vale além desta mudança vai para um ADR ou para o glossário, não só para a passagem.
- Nunca abrir sessão sem o sim do usuário. Oferta recusada não se repete na mesma tarefa.
- Volume novo de um livro não é passagem: é outra sessão, com outro papel.
- Nada de token, senha ou dado pessoal na passagem.
- Tudo em português.
