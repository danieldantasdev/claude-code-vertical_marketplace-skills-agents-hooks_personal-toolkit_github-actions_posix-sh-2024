---
name: sessao-criar-passagem
description: Escreve uma passagem de contexto, um documento curto com o que outra conversa precisa para continuar o trabalho sem reler esta (objetivo, estado, decisões, próximos passos e onde está cada coisa), guarda-a na tarefa e, com o sim do usuário, abre a sessão seguinte já com ela ou, em sessão aninhada, pede à de cima que a abra. Use ao terminar uma tarefa numa conversa que já foi resumida automaticamente, antes de trocar de conversa ou de agente, ou quando o usuário pedir uma passagem ou um resumo para continuar depois.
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

1. Conferir o estado real antes de escrever: `git status`, `git log origin/main..HEAD`, testes. Escrever o que é, não o que se lembra.
2. Escrever a passagem e mostrar ao usuário.
3. Guardar no lugar certo e devolver o link ou o caminho.
4. Abrir a sessão seguinte, pela seção abaixo (na sessão de livro aninhada em outra e na da coleção, "Trocar a sessão aninhada"), se o usuário já disse sim a isso; se ele só pediu a passagem, perguntar antes. Com um não, nada é criado: devolver a frase de continuação e seguir aqui.

A frase de continuação é a que abre a próxima conversa: "Continue a tarefa #12 a partir da passagem de contexto no último comentário" ou, sem tarefa, "Continue o trabalho a partir da passagem de contexto em `<caminho do arquivo>`". Na sessão da coleção e na da saga, ela termina com "e siga a skill `sessao-organizar-saga`", porque a conversa limpa não sabe que coordena.

## Abrir a sessão seguinte

A sessão seguinte é a mesma sessão numa conversa limpa, com o mesmo nome e o mesmo papel. Não é um agente nem uma sessão auxiliar.

1. **Abrir** com `start_session`: `initiation` `user_asked`, `context` `fresh`, `use_worktree` falso (a mesma pasta, com o que ainda não foi commitado), `title` igual ao nome desta sessão (`get_session` com `self`), sem o "(até a N)", e a frase de continuação no `prompt`. Os códigos `local_...` das sessões ligadas vão no `background`, e não no comentário da tarefa.
2. **Modelo e esforço**, em `model` e `effort`: os que o usuário escolheu para a tarefa na conversa ou, sem escolha, os que ela sugere (`tarefa-ler-sugestao`). Na sessão da coleção e na da saga, sempre Opus alto, mesmo que a tarefa sugira menos (skill `sessao-organizar-saga`, "Papel de cada sessão"). Sem tarefa, ou na parte da sugestão que falta (`-`), os desta sessão. O aplicativo não abre sessão acima desta: se a tarefa pedir mais, abrir com os desta, e a seguinte se ajusta quando começar a tarefa (skill `git-criar-branch`, "Usar o modelo sugerido").
3. **Soltar** a sessão seguinte com `detach_session`, salvo em worktree, para ela não ficar aninhada nesta nem devolver o andamento para cá.
4. **Conferir** com `get_session` da sessão seguinte: nome, pasta e, fora de worktree, `detached`. O pedido aceito não prova que valeu. Com algo errado, parar antes de renomear e dizer ao usuário.
5. **Renomear esta** com `set_session_title` em `self`: o nome mais "(até a N)", com o número da última tarefa em que se trabalhou aqui, terminada ou não. Sem nenhuma, "(anterior)".
6. **Passar as ligações:** avisar cada sessão que devolve a esta, com `SendMessage`, de que o andamento agora vai para a sessão seguinte, com o código dela. A quem esta devolve, avisar a troca, também com o código. A sessão da saga faz as duas coisas: avisa as dos volumes abertos e a da coleção.
7. **Devolver o link** da sessão seguinte e, salvo em worktree, oferecer arquivar esta; arquivar só com o sim do usuário.

- Daqui em diante, só a sessão seguinte mexe na pasta: esta não edita, não troca de branch e não faz commit.
- A sessão seguinte já nasce na mesma seção da lista e, se o Remote Control estiver ligado aqui, com ele ligado. Se não vier ligado, dizer ao usuário; ligar é com ele.
- Em worktree, as duas usam a mesma pasta, que some se esta for arquivada: por isso não soltar nem arquivar.
- Falhou ao abrir: não renomear nada, dizer o motivo e devolver a frase de continuação.
- Fora do aplicativo (terminal, por exemplo) não há `start_session`: devolver a frase de continuação para o usuário colar numa conversa nova.

## Trocar a sessão aninhada

Para a sessão de livro que está dentro de outra (`nestedUnder`, em `get_session` com `self`): a do volume na da saga, a da saga na da coleção. Aberta por ela mesma, a seguinte nasceria dentro da antiga, e só o usuário consegue mudar uma sessão de lugar. Por isso quem abre a seguinte é a sessão de cima.

1. **Na sessão que vai ser trocada:** com a passagem guardada, mandar à de cima, com `SendMessage`, a frase de continuação, o código desta e o das aninhadas nela, e pedir ao usuário que escreva lá "Abrir a seguinte da `<nome desta>`". Parar aí: não abrir, renomear nem arquivar nada. Na da saga, antes de tudo, conferir que não há mudança sem commit nem commit sem enviar, porque a seguinte nasce em outro worktree; havendo, dizer ao usuário e resolver primeiro.
2. **Na sessão de cima,** só com esse pedido do usuário escrito nela: `start_session` com os mesmos campos da abertura daquele nível (skill `sessao-organizar-saga`, "Iniciar" para a saga e "Abrir a sessão" para o volume), mas com a frase de continuação no `prompt`, seguida do código desta sessão e dos códigos das ligadas. É troca, e não volume novo: não conta no limite nem repete o repositório e a lista. Conferir como na abertura, inclusive se nasceu aninhada.
3. **Conferida a nova,** a de cima renomeia a antiga com `set_session_title` (o nome mais "(até a N)" ou "(anterior)"), avisa cada sessão aninhada na antiga, com o código da nova, e pede ao usuário que as mude para a nova, em "Aninhar em".
4. **Arquivar a antiga** só com o sim do usuário e com nenhuma sessão aberta ainda aninhada nela, porque o aplicativo arquiva junto as que já pararam.

**A da coleção** fica no topo e não tem sessão de cima: ela mesma abre a seguinte, por "Abrir a sessão seguinte", mas com `use_worktree` verdadeiro, porque a que divide o worktree com outra não se solta. Valem para ela a conferência de mudança sem commit e os dois últimos passos.

## Regras

- Decisão que vale além desta mudança vai para um ADR ou para o glossário, não só para a passagem.
- Nunca abrir sessão sem o sim do usuário. Oferta recusada não se repete na mesma tarefa.
- Volume novo de um livro não é passagem: é outra sessão, com outro papel.
- Nada de token, senha ou dado pessoal na passagem.
- Tudo em português.
