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
