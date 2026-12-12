---
name: github-fazer-retrospectiva
description: Faz a retrospectiva de uma milestone ou de um PR, lendo os comentários de revisão e as correções, e propõe a regra, o documento ou a skill que evitaria cada correção da próxima vez. Use ao fechar uma milestone ou quando o usuário pedir uma retro.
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

## 2. Achar a causa de cada uma

Para cada correção, uma linha com a causa:

| Causa | Exemplo | O que propor |
| --- | --- | --- |
| Regra faltando | o padrão nunca disse "sem comentário que narra a mudança" | linha nova no `PADROES.md` e, se der, um teste ou checagem no CI que a confira |
| Documento enganoso | o README ou o código antigo ensina o contrário | correção do documento, ou tarefa para limpar o código antigo |
| Termo confuso | duas palavras para a mesma ideia | entrada no glossário (skill `documentacao-manter-glossario`) |
| Lacuna de skill | a skill pulou um passo | mudança na skill; se a skill for do plugin `base`, a tarefa vai para o repositório central |
| Caso isolado | erro de digitação, sem padrão | nada |

Uma checagem nova que o código antigo ainda não cumpre entra como aviso para o antigo e como erro para o novo, e aperta com o tempo.

## 3. Propor e criar

Mostrar ao usuário a lista (correção, causa, proposta) e esperar a confirmação. Cada proposta aceita vira uma tarefa pela skill `github-criar-tarefa`, no repositório certo, na próxima milestone. Mudança pequena só no `PADROES.md` ou no glossário pode ir numa tarefa só.

## Regras

- Não mudar os PRs já revisados nem reabrir tarefas: a retrospectiva muda o que vem depois.
- Toda proposta aponta a correção que a motivou (PR e comentário).
- Tudo em português.
