---
name: alinhamento-entrevistar-mudanca
description: Entrevista o usuário sobre uma mudança antes de qualquer plano ou código, uma pergunta por vez e cada uma com a resposta recomendada, até não sobrar decisão aberta. Use quando o pedido for vago ou maior que uma mudança pequena, ou quando o usuário pedir para ser entrevistado.
---

# Entrevistar antes de planejar

Quem decide o que ninguém escreveu é quem implementa, e o agente decide mal sem contexto. Esta skill inverte a conversa: em vez de o usuário escrever um pedido e o agente devolver um plano, o agente pergunta até entender o porquê e fechar cada decisão. Nada de plano nem de código até o fim.

## Antes da primeira pergunta

1. **Medir o tamanho.** Mudança pequena e óbvia (um arquivo, sem decisão de projeto) não precisa de entrevista: dizer isso e seguir para a skill `github-criar-tarefa`. Mudança média ou grande segue aqui.
2. **Ler o que já está escrito:** `PADROES.md`, `documentacoes/glossario.md`, os ADRs, o README e o código ou os capítulos que a mudança toca. Pergunta que o repositório já responde não é feita.
3. **Pedir o porquê, se faltar:** qual problema, para quem e o que acontece se nada mudar. O "o quê" vem depois.

## Como perguntar

- Uma pergunta por mensagem, numerada, com a **resposta recomendada** e o motivo em uma frase. O usuário pode só dizer "sim".
- Seguir a árvore de decisões: uma resposta pode abrir perguntas novas; uma pergunta que deixou de importar sai.
- Casos de borda, o que fica fora e o que não tem volta (licença, visibilidade, migração, publicação) entram nas perguntas.
- Se a resposta depender de outra pessoa, de pesquisa ou de um protótipo, anotar como pergunta aberta e seguir com as outras.
- O usuário conduz: pode parar, pular ou pedir para ir direto ao código.

## Enquanto pergunta

- **Termo fixado** (uma palavra escolhida, ou uma trocada por outra): registrar na hora com a skill `documentacao-manter-glossario`.
- **Decisão difícil de reverter, surpreendente sem contexto e fruto de uma troca real:** propor um ADR em `documentacoes/registros-de-decisao-de-arquitetura/`, copiando o `modelo.md` da pasta.

## Ao terminar

Resumir em uma lista: o problema, as decisões tomadas, o que fica fora e as perguntas abertas. Depois:

- mudança que cabe numa tarefa: skill `github-criar-tarefa`, com esse resumo no corpo;
- mudança maior: skill `github-criar-spec`, que grava a spec em arquivo e a corta em tarefas verticais.

## Num livro

A mesma entrevista vale para um capítulo ou uma seção: público e pré-requisitos, objetivos de aprendizagem, o exemplo que vem antes da teoria, o que fica para outro capítulo, os termos (e a tradução de cada termo em inglês) e os pontos que precisam de verificação técnica.

## Regras

- Nenhum plano, código ou texto final antes de o usuário dizer que a entrevista acabou.
- Nunca inventar a resposta de uma pergunta aberta: ela fica aberta no resumo.
- Tudo em português.
