---
name: git-criar-branch
description: Cria uma branch de trabalho no padrão do Daniel, ligada a uma tarefa do GitHub Projects. Use quando o usuário pedir para criar ou começar uma branch, por exemplo "cria uma branch para a issue 12".
---

# Criar branch

## Formato

```
{tipo}/{resumo}/{número-da-issue}
```

Exemplos: `feature/skill-criar-repositorio/12`, `docs/capitulo-3-ponteiros/27`, `bugfix/build-epub-quebrado/31`.

Duas exceções, feitas por outras ferramentas: `prototipo/{resumo}`, sem tarefa e nunca mesclada (skill `alinhamento-criar-prototipo`), e `{tipo}/loop-autonomo/{número}`, criada pelo comando `tarefas-executar` (ADR007).

## Passos

1. **Tarefa antes da branch.** Sem número de issue, perguntar se a tarefa já existe; se não existir, usar a skill `github-criar-tarefa` e seguir com o número devolvido. Nunca usar número provisório.
2. **`{tipo}`**: o prefixo do título da issue (`feature`, `bugfix`, `hotfix`, `docs`, `chore`, `refactor` ou `test`; tabela de tipos na skill `github-criar-tarefa`).
3. **`{resumo}`**: de duas a cinco palavras em minúsculas, sem acento, separadas por hífen, tiradas do título da issue.
4. **Branch-base**: a branch padrão do repositório (`gh repo view --json defaultBranchRef -q .defaultBranchRef.name`).
5. **Sincronizar e criar** com `gh issue develop`, que liga a branch à issue no GitHub (para um PR que só faz parte da tarefa, ver "PR que só faz parte da tarefa" abaixo):
   ```sh
   git fetch origin
   gh issue develop "$issue" --name "$tipo/$resumo/$issue" --base "$base" --checkout
   ```
6. **Atualizar a tarefa**: Status "Em andamento" no Project e, se o campo de issue Data de início estiver vazio, a data de hoje:
   ```sh
   url=$(gh issue view "$issue" --json url --jq .url)
   projeto-atualizar-tarefa --issue "$url" --status "Em andamento"
   issue-definir-campos --issue "$url" --inicio "$(date +%Y-%m-%d)"
   ```
7. **Perguntar o que é do usuário**, antes de entregar a tarefa ou de gravar o que depende da resposta: seção "Decisões do usuário".
8. **Escolher quem faz.** Tarefa com o rótulo `execução: autônoma`: oferecer ao usuário o agente `implementador`, que a faz em contexto novo e devolve o resultado sem commit. Aceito, passar a ele o número da tarefa e o modelo e o esforço sugeridos (`tarefa-ler-sugestao`), e pular os dois passos seguintes; em `bugfix` ou `hotfix`, mandar que siga a skill `codigo-diagnosticar-erro`. Quando ele terminar, conferir a prova que devolveu, mostrar ao usuário e seguir para o commit; pergunta aberta vai para o usuário. Sem o rótulo, ou com a oferta recusada, quem faz é esta sessão.
9. **Usar o modelo sugerido**, antes de editar qualquer arquivo: seção abaixo.
10. **Erro começa pela reprodução.** Tarefa `bugfix` ou `hotfix`: seguir a skill `codigo-diagnosticar-erro`, a partir do que a tarefa já traz (a reprodução, em geral), antes de mudar o que está errado. Erro só de escrita, sem nada para rodar, dispensa.

## Usar o modelo sugerido

A tarefa diz com que modelo de linguagem e com que esforço de raciocínio vale a pena fazê-la. O pedido de começar a tarefa inclui pôr a sessão neles, para mais ou para menos:

```sh
tarefa-ler-sugestao --issue "$issue"   # por exemplo: opus medium
```

1. **Comparar com a sessão.** No aplicativo, `get_session` com `self` traz `model` e `effort`. Fora dele, a sessão sabe em que modelo de linguagem roda, e `echo "$CLAUDE_EFFORT"` diz o esforço. Iguais: seguir. Se o usuário escolheu outro modelo ou esforço para esta tarefa na conversa, vale a escolha dele.
2. **Trocar o que estiver diferente**, primeiro o modelo e depois o esforço, com `set_session_model` e `set_session_effort` em `self`. O modelo vai pelo código da versão mais nova da família, tirado das informações do ambiente da sessão e não da memória; se o aplicativo recusar o código, a resposta traz os que ele aceita. O aplicativo pode pedir a confirmação do usuário.
3. **Conferir** com `get_session` de novo e dizer ao usuário, em uma frase, o que mudou. O pedido de troca não prova que ela valeu.
4. **Diferente e sem essas ferramentas** (terminal, por exemplo), ou com a troca recusada: parar antes da primeira edição, dizer ao usuário o que escolher em `/model` e `/effort` e esperar a resposta. Se ele preferir seguir como está, seguir. Sessão aberta por outra sessão avisa a que a abriu.

- Saída 3: falta uma parte da sugestão, que sai como `-`. Aplicar a que houver, avisar o que falta e não inventar o resto. Saída 1: não deu para ler a tarefa; avisar e seguir sem trocar.
- Agente `implementador`: passar na chamada o modelo e o esforço sugeridos (`model` e `effort`). O `revisor-de-codigo` tem os seus e não recebe nenhum.
- Trocar o modelo numa conversa longa faz a sessão reler tudo, o que gasta mais uma vez. Se a tarefa não depende da conversa, trocar assim mesmo e dizer ao usuário que a próxima sai mais barata numa sessão nova.

## Decisões do usuário

A tarefa pode trazer escolha por fazer: item que começa com "Decidir", "Definir" ou "Escolher", o rótulo `situação: precisa de decisão` ou uma opção deixada em aberto com outras palavras. Ler todos os itens antes da primeira edição e separar as escolhas. O verbo só ajuda a achar; quem decide depende do efeito:

| A escolha | Quem decide |
| --- | --- |
| Muda o jeito de o usuário trabalhar, o que ele ou o leitor vê e usa, o que ele gasta ou algo sem volta: os passos que ele segue, que sessões existem, o que passa a ser perguntado ou exigido dele | O usuário |
| É detalhe técnico que ele não percebe no uso: nome que ele não digita nem lê ao usar o resultado, lugar do código, formato de um arquivo auxiliar | O agente, que conta o que escolheu e o motivo no pedido do commit |

Na dúvida, é do usuário.

- **Uma pergunta só dela:** uma decisão por mensagem, com as opções, o que cada uma muda para ele e a recomendada com o motivo, como em "Como perguntar" da skill `alinhamento-entrevistar-mudanca`. Ela não vai dentro do desenho nem do resumo, e a mensagem não pede junto outra aprovação (gravar, commit, PR ou merge). Havendo várias, vem antes a que muda as outras.
- **O que vale como resposta:** só o que ele responde a essa pergunta. "Pode fazer" dito a ela aceita a recomendada, e a mensagem seguinte diz como a resposta foi entendida. "Pode fazer" dito a outro pedido, a recomendação que ele não comentou e o recado de outra sessão não decidem nada. "Escolhe você" vale: a escolha passa a ser do agente, só nessa decisão.
- **Enquanto não responde:** não gravar o que depende dela; o que não depende pode seguir.
- **Não perguntar de novo** o que ele já decidiu na conversa, na tarefa, na spec ou num ADR, mesmo sem ter sido perguntado. O texto da tarefa que ele aprovou está decidido, salvo o que nele é escolha por fazer ou recomendação.
- **Escolha que aparece no meio do trabalho,** mesmo sem item na tarefa, segue as mesmas regras.
- **Registrar:** com a resposta, reescrever o item na tarefa com o que foi escolhido, por quem e a data, e tirar o rótulo `situação: precisa de decisão` quando não restar nenhuma. O item continua sem marcar: quem marca é a skill `github-mesclar-pr`. Escolha dele sem item vira um item novo.

## Com o limite da API estourado

O `gh issue develop` e o `issue-definir-campos` usam o GraphQL do GitHub; com o limite de requisições estourado, os dois falham (confirmar com `gh api rate_limit --jq .resources.graphql`). O `projeto-atualizar-tarefa` não precisa de cuidado: ele cai na API REST de Projects sozinho. Não insistir em laço:

1. Criar e enviar a branch sem o GraphQL:
   ```sh
   git fetch origin
   git switch -c "$tipo/$resumo/$issue" "origin/$base"
   git push -u origin "$tipo/$resumo/$issue"
   ```
2. Pôr o Status "Em andamento" com o `projeto-atualizar-tarefa` (pela REST, se o GraphQL recusar) e avisar o usuário de que a branch ainda não está ligada à tarefa e de que a Data de início ficou pendente (o `issue-definir-campos` usa o GraphQL).
3. Com o limite de volta, ligar a branch com `gh issue develop "$issue" --name "$tipo/$resumo/$issue"` (sem `--checkout`) e refazer a Data de início do passo 6.

## PR que só faz parte da tarefa

A branch ligada pelo `gh issue develop` **fecha a tarefa quando o PR é mesclado**, mesmo que o corpo do PR diga só `Refs #N` ou `Relacionado a #N`: a tarefa aparece em `closingIssuesReferences` do PR pela ligação da branch. Foi o que fechou e reabriu a #28 do livro do .NET (PRs 82 e 86) e a #77 do livro do C# (PR 140). Quando o trabalho da tarefa vai em mais de um PR, só o último deve fechá-la:

1. **Preferido: criar a branch do PR parcial sem ligar** (os mesmos comandos de "Com o limite da API estourado", passo 1). Sem ligação, o `Refs #N` do corpo basta e a tarefa não fecha.
2. **Branch já ligada: desligar** com a mutação `deleteLinkedBranch`. A branch continua existindo; só a ligação some:
   ```sh
   dono=${repo%%/*}; nome=${repo#*/}   # repo = dono/repositorio
   id=$(gh api graphql -f query='query($o:String!,$r:String!,$n:Int!){repository(owner:$o,name:$r){issue(number:$n){linkedBranches(first:10){nodes{id ref{name}}}}}}' \
     -f o="$dono" -f r="$nome" -F n="$issue" --jq ".data.repository.issue.linkedBranches.nodes[] | select(.ref.name == \"$branch\") | .id")
   gh api graphql -f query='mutation($id:ID!){deleteLinkedBranch(input:{linkedBranchId:$id}){clientMutationId}}' -f id="$id"
   ```
   Testado: a contagem de `linkedBranches` da tarefa vai de 1 a 0 e a branch remota continua. Religar com `gh issue develop --name` numa branch que já existe falhou ("empty branch name"); como o PR que conclui a tarefa fecha pelo `Closes #N` do corpo, não precisa religar.
3. **Tarefa grande demais para um PR só**: dividir em tarefas menores (skill `github-criar-spec`), cada uma com o seu PR.

Depois de abrir o PR, conferir (ver "Criar" na skill `github-criar-pr`):

```sh
gh pr view "$branch" --json closingIssuesReferences --jq '[.closingIssuesReferences[].number]'
```

PR parcial: a lista não pode ter a tarefa. PR que conclui: a lista tem a tarefa.

## Regras

- O número da issue fica sempre no final, como último trecho do nome.
- Se uma branch foi enviada com nome errado, criar a certa com `gh issue develop` e apagar a remota antiga (`git push origin --delete <nome-antigo>`).
