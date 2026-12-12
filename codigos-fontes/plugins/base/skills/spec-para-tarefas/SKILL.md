---
name: spec-para-tarefas
description: Transforma uma conversa já decidida (em geral, depois da skill entrevistar) numa spec, publicada como issue-mãe, e a corta em tarefas verticais, cada uma marcada como autônoma ou com humano e ligada às que a bloqueiam. Use quando uma mudança for grande demais para uma tarefa ou quando o usuário pedir uma spec ou para quebrar o trabalho em tarefas.
---

# Spec e tarefas verticais

A spec descreve o destino, não o caminho: como tudo fica quando a mudança termina. Ela vira a issue-mãe, que qualquer conversa futura pode ler sem precisar da conversa de hoje. As tarefas saem dela em fatias verticais pequenas, para que cada uma caiba numa conversa nova.

## 1. Escrever a spec

Sem entrevistar de novo: usar o que já foi decidido. Se faltar decisão, voltar para a skill `entrevistar`. Seções, nesta ordem:

- `## Problema`: o que dói e para quem.
- `## Solução`: o estado final, em poucas frases.
- `## Histórias de uso`: numeradas, uma por comportamento ("Como ..., quero ... para ...").
- `## Decisões`: módulos, formatos, nomes (do glossário) e o que foi descartado.
- `## Testes`: como cada comportamento é provado.
- `## Fora do escopo`
- `## Perguntas abertas`
- `## Portas sem volta`: o que um revert não desfaz, se houver.

Mostrar ao usuário e esperar a confirmação. Criar como tarefa pela skill `github-criar-tarefa`, com título `{tipo}: spec de <assunto>`, tipo de issue pela natureza da mudança e a milestone.

## 2. Propor as tarefas

Cada tarefa é uma **fatia vertical**: um comportamento atravessando todas as camadas, que dá para demonstrar sozinho. Nunca cortar por camada ("primeiro o esquema, depois a API, depois a tela"). A primeira fatia é a mais fina que passa por tudo, e o trabalho arriscado (arquitetura, integração, o que ninguém sabe ainda) vem antes do acabamento.

Para cada tarefa, propor:

| Item | Conteúdo |
| --- | --- |
| Título | `{tipo}: resumo no presente, 3ª pessoa` |
| Execução | `execução: autônoma` (um agente termina sem perguntar) ou `execução: com humano` (precisa de decisão ou conferência no meio) |
| Corpo | Objetivo; histórias da spec que cobre; decisões já tomadas; fora do escopo; "O que fazer" em `- [ ]`; critério de pronto com o teste que prova; bloqueada por |

Mostrar a lista inteira ao usuário, com a ordem e os bloqueios, e esperar a confirmação.

## 3. Criar as tarefas

Na ordem das dependências, para que cada bloqueio já exista:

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

Devolver a lista com número, título, execução e bloqueios. As tarefas sem bloqueio são as que podem começar já.

## Num livro

A spec é o capítulo (ou o livro): problema do leitor, objetivos de aprendizagem, sumário das seções, exemplos, exercícios e o que fica para outro capítulo. A fatia vertical é uma seção completa (texto, exemplo testado em `codigo/`, figura e exercício), não "todo o texto primeiro, todos os exemplos depois".

## Regras

- Nenhuma tarefa sem a spec confirmada, e nenhuma criada sem a lista confirmada.
- Tarefa grande demais para uma conversa vira duas.
- Ao terminar a spec, a issue-mãe fecha com a última tarefa; spec concluída não fica como documento no repositório, para não enganar conversas futuras.
- Tudo em português.
