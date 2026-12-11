---
name: github-criar-tarefa
description: Cria uma tarefa (issue) completa no repositório atual e a coloca no GitHub Project do Daniel, com responsável, tipo de issue, campos de issue, rótulos, milestone e campos do Project preenchidos, tudo em português. Use quando o usuário pedir para criar uma tarefa, issue ou card, ou quando precisar do número de uma tarefa que ainda não existe (por exemplo, para criar uma branch).
---

# Criar tarefa no GitHub Projects

Toda branch nasce de uma tarefa. A tarefa é uma issue do repositório, sempre completa: responsável, tipo de issue, campos de issue, rótulos, milestone, corpo detalhado e campos do Project. Tudo em português.

## Pré-requisitos

- `gh` autenticado com o escopo `project`. Se `gh project` responder erro de escopo, pedir ao usuário para rodar `gh auth refresh -s project` e parar.
- Project: o número está no `CLAUDE.md` do repositório (linha `GitHub Project: <número>`). O padrão do Daniel para todos os repositórios é o **8**, "Tarefas pessoais: todos os repositórios" (https://github.com/users/danieldantasdev/projects/8).
- Rótulos padrão no repositório. Se faltarem (`gh label list` sem os rótulos `tipo: ...`), aplicar com `sh "${CLAUDE_PLUGIN_ROOT}/skills/github-criar-repositorio/aplicar-rotulos.sh" <dono/repositorio>`.

## Tipos

O tipo define o prefixo do título, o rótulo, o tipo de issue, o campo Tipo do Project e o primeiro trecho da branch:

| Tipo (título e branch) | Rótulo | Tipo de issue | Campo Tipo do Project |
| --- | --- | --- | --- |
| `feature` | `tipo: funcionalidade` | Funcionalidade | Funcionalidade |
| `bugfix` | `tipo: correção` | Erro | Correção |
| `hotfix` | `tipo: correção urgente` | Erro (com Prioridade Urgente) | Correção urgente |
| `docs` | `tipo: documentação` | Documentação | Documentação |
| `chore` | `tipo: manutenção` | Manutenção | Manutenção |
| `refactor` | `tipo: refatoração` | Refatoração | Refatoração |
| `test` | `tipo: testes` | Testes | Testes |

O tipo de issue Tarefa fica para trabalho que não vira código nem documento, como estudo ou organização.

## O que montar

| Item | Regra |
| --- | --- |
| Título | `{tipo}: resumo no presente, 3ª pessoa`, por exemplo `docs: escreve o capítulo 3 sobre ponteiros` |
| Corpo | Seções `## Objetivo`, `## O que fazer` (lista de `- [ ]`), `## Critério de pronto` e, se houver, `## Referências` |
| Responsável | Sempre o Daniel: `--assignee @me` |
| Tipo de issue | Pela tabela acima |
| Campos de issue | Prioridade (Urgente, Alta, Média, Baixa), Esforço (Alto, Médio, Baixo), Data de início, Data de entrega e Estimativa (horas). São campos da conta e aparecem em todos os repositórios |
| Rótulos | Um de tipo e um de prioridade (`prioridade: alta`, `prioridade: média` ou `prioridade: baixa`); `situação: ...` só se já nascer bloqueada |
| Milestone | A milestone aberta a que a tarefa pertence (`gh api repos/{dono}/{repo}/milestones --jq '.[].title'`). Se não houver uma adequada, propor criar (título `vX.Y.Z · Tema`, descrição e data de entrega) |
| Campos do Project | Status `A fazer`, Prioridade, Tipo, Estimativa (horas), Data de início e Data de entrega |

## Passos

1. Montar tudo o que está na tabela acima. Perguntar o que não der para deduzir (prioridade, esforço, estimativa, datas, milestone).
2. **Mostrar ao usuário** título, corpo, tipo, rótulos, milestone e campos, e esperar a confirmação.
3. Se precisar de milestone nova:
   ```sh
   gh api "repos/$repo/milestones" -f title="$milestone" -f description="$descricao_milestone" -f due_on="${entrega}T23:59:59Z"
   ```
4. Criar a issue:
   ```sh
   url=$(gh issue create --title "$titulo" --body-file "$arquivo_corpo" \
     --assignee @me --label "$rotulo_tipo,$rotulo_prioridade" --milestone "$milestone")
   ```
5. Definir o tipo e os campos de issue (comando no `bin/` do plugin):
   ```sh
   issue-definir-campos --issue "$url" --tipo "$tipo_issue" --prioridade "$prioridade" \
     --esforco "$esforco" --inicio "$inicio" --entrega "$entrega" --estimativa "$horas"
   ```
6. Pôr no Project e preencher os campos (o comando fica no `bin/` do plugin, já no PATH):
   ```sh
   projeto-atualizar-tarefa --projeto 8 --issue "$url" --status "A fazer" \
     --prioridade "$prioridade" --tipo "$campo_tipo" --estimativa "$horas" \
     --inicio "$inicio" --entrega "$entrega"
   ```
7. Devolver o número e o link. O número vai no final do nome da branch (skill `git-criar-branch`).

## Regras

- Nunca inventar número de tarefa. Se a issue não existe, criar antes.
- Uma tarefa, um tipo. Trabalho de tipos diferentes vira tarefas diferentes; se forem partes de uma entrega maior, usar sub-issues (`gh issue edit` não cria; usar a interface ou `gh api graphql` com `addSubIssue`).
- Tudo em português: título, corpo, tipo, rótulos, milestone e campos.
- Os tipos e campos de issue da conta são criados e traduzidos por `conta/configurar-conta.sh` no repositório central.
- Não fechar issue manualmente: ela fecha no merge do PR, pelo `Closes #N` (skill `github-criar-pr`).
