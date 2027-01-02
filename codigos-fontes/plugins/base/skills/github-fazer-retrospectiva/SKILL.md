---
name: github-fazer-retrospectiva
description: Faz a retrospectiva de uma milestone ou de um PR, lendo os comentários de revisão e as correções, e contando quantas vezes cada skill e cada agente foi chamado, e propõe a regra, o documento ou a skill que evitaria cada correção da próxima vez. Use ao fechar uma milestone ou quando o usuário pedir uma retro.
---

# Retrospectiva: cada correção vira regra

Se a mesma correção aparece duas vezes, faltou uma regra. O agente não erra por descuido: ele copia o que o repositório mostra e o que os padrões dizem. A retrospectiva procura a causa de cada correção e muda o sistema (padrões, glossário, documentos, skills), não o PR.

## 1. Juntar as correções

Da milestone pedida (ou da última fechada):

```sh
gh pr list --state merged --search "milestone:\"$milestone\"" --limit 500 --json number,title --jq '.[].number'
gh pr view "$pr" --comments                                        # conversa do PR
gh api --paginate "repos/{owner}/{repo}/pulls/$pr/comments" --jq '.[].body'   # comentários de revisão no código
gh api --paginate "repos/{owner}/{repo}/pulls/$pr/reviews" --jq '.[].body'
```

Também contam: commits `bugfix` ou `hotfix` da milestone, tarefas reabertas, pedidos de correção do usuário na conversa e, se o usuário indicar, as transcrições das sessões.

## 2. Contar os usos

O teste de arquitetura do repositório central prova que a ligação entre as skills e os agentes está escrita; a contagem mostra se ela é seguida. Dentro do clone:

```sh
git fetch --tags --force
usos-contar --versao "${milestone%% *}"   # milestone ainda aberta: sem --versao, da última versão até agora
```

O comando lê as conversas guardadas na máquina e só aproveita os nomes. Com a saída 3 (nenhum registro do período) ou com o aviso de contagem incompleta, dizer isso ao usuário e não concluir nada dos zeros. Aviso de pastas que não existem mais: se alguma era este clone antes de ser renomeado, repetir com `--pasta` e o caminho dela. O loop autônomo e as sessões de outra máquina ou da nuvem não entram.

Comparar a contagem com o que a milestone teve:

| Se a milestone teve | Devia ter entrado |
| --- | --- |
| PR sem a dispensa da revisão | agente `revisor-de-codigo`, pelo menos uma vez por PR |
| PR que muda comportamento (definição na skill), sem a dispensa do plano | `github-planejar-qa` |
| tarefa `bugfix` ou `hotfix` | `codigo-diagnosticar-erro` |
| linha nova no glossário | `documentacao-manter-glossario` |
| diagrama novo ou redesenhado | `documentacao-criar-diagramas` |
| spec nova | `alinhamento-entrevistar-mudanca` e `github-criar-spec` |

Antes de acusar, achar o PR ou a tarefa em que a skill ou o agente devia ter entrado: zero sem um caso desses não é falha. Também não é quando o resultado existe e só a chamada faltou (o plano de QA está escrito e executado no PR) ou quando o trabalho veio do loop ou de outra máquina. Cada falta confirmada vai para "Achar a causa de cada uma", como as correções.

## 3. Achar a causa de cada uma

Para cada correção, uma linha com a causa:

| Causa | Exemplo | O que propor |
| --- | --- | --- |
| Regra faltando | o padrão nunca disse "sem comentário que narra a mudança" | linha nova no `PADROES.md` e, se der, um teste ou checagem no CI que a confira |
| Documento enganoso | o README ou o código antigo ensina o contrário | correção do documento, ou tarefa para limpar o código antigo |
| Termo confuso | duas palavras para a mesma ideia | entrada no glossário (skill `documentacao-manter-glossario`) |
| Lacuna de skill | a skill pulou um passo | mudança na skill; se a skill for do plugin `base`, a tarefa vai para o repositório central |
| Ligação ignorada | a skill manda usar outra, e a contagem deu zero num caso em que ela cabia | pôr a chamada num passo numerado, ou uma conferência que barre quem o pula |
| Caso isolado | erro de digitação, sem padrão | nada |

Uma checagem nova que o código antigo ainda não cumpre entra como aviso para o antigo e como erro para o novo, e aperta com o tempo.

### Confirmar a causa nos dados

Uma causa só vai para a lista depois de **confirmar a causa** nos dados, e não pela memória de quem a contou: corpo do PR, `closingIssuesReferences`, log do CI, histórico da tarefa, a própria linha do código. A causa que ainda não foi conferida vai marcada como **hipótese** e não vira tarefa até ser conferida.

Exemplo: uma tarefa foi fechada e reaberta duas vezes, e a explicação contada era "os PRs diziam `Closes #28`". Conferindo, os PRs diziam `Refs #28`; quem fechou a tarefa foi a branch ligada pelo `gh issue develop`, que aparecia em `closingIssuesReferences`:

```sh
gh pr view "$pr" --json body,closingIssuesReferences --jq '{body, fecha: [.closingIssuesReferences[].number]}'
```

A tarefa criada com a causa errada teve de ser reescrita.

## 4. Propor e criar

Mostrar ao usuário a lista (correção, causa, **como a causa foi confirmada**, proposta), com a hipótese marcada como tal, e esperar a confirmação. Cada proposta aceita vira uma tarefa pela skill `github-criar-tarefa`, no repositório certo, na próxima milestone. Mudança pequena só no `PADROES.md` ou no glossário pode ir numa tarefa só.

## Regras

- Não mudar os PRs já revisados nem reabrir tarefas: a retrospectiva muda o que vem depois.
- Toda proposta aponta a correção ou a falta de uso que a motivou (PR, comentário ou contagem).
- Hipótese não vira tarefa: confirmar a causa nos dados primeiro, ou dizer ao usuário que ficou sem confirmação.
- Tudo em português.
