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
5. **Sincronizar e criar** com `gh issue develop`, que liga a branch à issue no GitHub:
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

O `gh issue develop` e o `projeto-atualizar-tarefa` usam o GraphQL do GitHub; com o limite de requisições estourado, os dois falham (confirmar com `gh api rate_limit --jq .resources.graphql`). Não insistir em laço:

1. Criar e enviar a branch sem o GraphQL:
   ```sh
   git fetch origin
   git switch -c "$tipo/$resumo/$issue" "origin/$base"
   git push -u origin "$tipo/$resumo/$issue"
   ```
2. Avisar o usuário de que a branch ainda não está ligada à tarefa e de que o Status "Em andamento" e a Data de início ficaram pendentes.
3. Com o limite de volta, ligar a branch com `gh issue develop "$issue" --name "$tipo/$resumo/$issue"` (sem `--checkout`) e refazer o passo 6.

## Regras

- O número da issue fica sempre no final, como último trecho do nome.
- Se uma branch foi enviada com nome errado, criar a certa com `gh issue develop` e apagar a remota antiga (`git push origin --delete <nome-antigo>`).
