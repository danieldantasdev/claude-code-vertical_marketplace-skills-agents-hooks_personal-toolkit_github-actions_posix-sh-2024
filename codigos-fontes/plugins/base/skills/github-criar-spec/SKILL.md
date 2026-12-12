---
name: github-criar-spec
description: Transforma uma conversa já decidida (em geral, depois da skill alinhamento-entrevistar-mudanca) numa spec, publicada como issue-mãe, e a corta em tarefas verticais, cada uma marcada como autônoma ou com humano e ligada às que a bloqueiam. Use quando uma mudança for grande demais para uma tarefa ou quando o usuário pedir uma spec ou para quebrar o trabalho em tarefas.
---

# Spec e tarefas verticais

A spec descreve o destino, não o caminho: como tudo fica quando a mudança termina. Ela vira a issue-mãe, que qualquer conversa futura pode ler sem precisar da conversa de hoje. As tarefas saem dela em fatias verticais pequenas, para que cada uma caiba numa conversa nova.

## 1. Escrever a spec

Sem entrevistar de novo: usar o que já foi decidido. Se faltar decisão, voltar para a skill `alinhamento-entrevistar-mudanca`. Seções, nesta ordem:

- `## Problema`: o que dói e para quem.
- `## Solução`: o estado final, em poucas frases.
- `## Histórias de uso`: numeradas, uma por comportamento ("Como ..., quero ... para ...").
- `## Decisões`: módulos, formatos, nomes (do glossário) e o que foi descartado.
- `## Testes`: como cada comportamento é provado.
- `## Fora do escopo`
- `## Perguntas abertas`
- `## Portas sem volta`: o que um revert não desfaz, se houver.
- `## O que fazer`: preenchida no passo 3, com um `- [ ] #N` por tarefa.
- `## Critério de pronto`: todas as sub-issues fechadas e o critério de pronto da solução.

A issue-mãe segue a skill `github-criar-tarefa` em tudo (responsável, tipo de issue, campos, milestone, Status), menos nas seções do corpo, que são estas. O título segue a mesma regra das tarefas, por exemplo `feature: exporta o livro em EPUB`. Mostrar ao usuário e esperar a confirmação antes de criar.

## 2. Propor as tarefas

Cada tarefa é uma **tarefa vertical**: um comportamento atravessando todas as camadas, que dá para demonstrar sozinho. Nunca cortar por camada ("primeiro o esquema, depois a API, depois a tela"). A primeira tarefa é a mais fina que passa por tudo, e o trabalho arriscado (arquitetura, integração, o que ninguém sabe ainda) vem antes do acabamento.

Para cada tarefa, propor:

| Item | Conteúdo |
| --- | --- |
| Título | `{tipo}: resumo no presente, 3ª pessoa` |
| Execução | `execução: autônoma` (um agente termina sem perguntar) ou `execução: com humano` (precisa de decisão ou conferência no meio) |
| Corpo | Objetivo; histórias da spec que cobre; decisões já tomadas; fora do escopo; "O que fazer" em `- [ ]`; critério de pronto com o teste que prova; bloqueada por |

Mostrar a lista inteira ao usuário, com a ordem e os bloqueios, e esperar a confirmação.

## 3. Criar as tarefas

Na ordem das dependências, para que cada bloqueio já exista. Os comandos usam o repositório e os números assim:

```sh
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
mae=<número da issue-mãe>; numero=<número da tarefa>; bloqueadora=<número da tarefa que a bloqueia>
```


1. Criar cada tarefa pela skill `github-criar-tarefa`, com o rótulo de execução, a mesma milestone da spec e Status "A fazer".
2. Ligar à issue-mãe como sub-issue:
   ```sh
   id=$(gh api "repos/$repo/issues/$numero" --jq .id)
   gh api -X POST "repos/$repo/issues/$mae/sub_issues" -F sub_issue_id="$id" >/dev/null
   ```
3. Registrar cada bloqueio ("bloqueada por"):
   ```sh
   id_bloqueadora=$(gh api "repos/$repo/issues/$bloqueadora" --jq .id)
   gh api -X POST "repos/$repo/issues/$numero/dependencies/blocked_by" -F issue_id="$id_bloqueadora" >/dev/null
   ```

4. Pôr na seção `## O que fazer` da issue-mãe um `- [ ] #N` por tarefa (`gh issue edit "$mae" --body-file ...`).

Devolver a lista com número, título, execução e bloqueios. As tarefas sem bloqueio são as que podem começar já.

## Num livro

A spec é o capítulo (ou o livro): problema do leitor, objetivos de aprendizagem, sumário das seções, exemplos, exercícios e o que fica para outro capítulo. A tarefa vertical é uma seção completa (texto, exemplo testado em `codigo/`, figura e exercício), não "todo o texto primeiro, todos os exemplos depois".

## Regras

- Nenhuma tarefa sem a spec confirmada, e nenhuma criada sem a lista confirmada.
- Tarefa grande demais para uma conversa vira duas.
- A issue-mãe fecha pelo PR da última sub-issue aberta, que leva também `Closes #<mãe>` (skill `github-criar-pr`). Sem isso, a milestone não fecha.
- Spec concluída não vira documento no repositório, para não enganar conversas futuras.
- Tarefa `execução: autônoma` pode ser feita pelo loop autônomo (comando `tarefas-executar`, ADR007); por isso precisa de critério de pronto com teste e nenhuma decisão aberta.
- Bloqueio entre tarefas usa a ligação "bloqueada por"; o rótulo `situação: bloqueada` fica para dependência de algo de fora do repositório.
- Tudo em português.
