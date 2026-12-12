# ADR007: Loop autônomo em container, com entrega só por PR

- **Situação:** Aceito
- **Data:** 2026-12-12
- **Tarefa:** #49

## Contexto

O ADR006 deixou para depois a camada de execução sem ninguém olhando do método "Skills for Real Engineers": um laço que roda o agente várias vezes, cada vez numa tarefa, até o backlog acabar. O Daniel pediu para implementar. O risco de um agente sem supervisão está no que ele alcança: credenciais, a máquina do usuário e a `main`.

## Opções consideradas

1. **Rodar o Claude Code direto na máquina, em laço:** simples, mas o agente sem pedir permissão alcança tudo o que o usuário alcança, inclusive o login do `gh` e a `main`.
2. **Biblioteca de orquestração de terceiros (como o Sandcastle, em TypeScript):** paralelismo e vários papéis, mas traz Node e uma dependência externa para um kit que é todo em POSIX `sh`.
3. **Um comando em POSIX `sh` que roda cada volta num container Docker:** o container recebe só um clone do repositório e o token do Claude; tudo o que fala com o GitHub fica fora, no comando.

## Decisão

Opção 3, no comando `tarefas-executar` do plugin `base`:

- o backlog são as tarefas abertas com `execução: autônoma`, sem bloqueio aberto, sem `situação: bloqueada` nem `situação: precisa de decisão` e sem branch no remoto; o agente escolhe uma por volta;
- cada volta clona o repositório numa pasta temporária, a partir da `main` atualizada, e só essa pasta entra no container;
- dentro do container só entra o token do Claude (`CLAUDE_CODE_OAUTH_TOKEN`), e o agente roda sem pedir permissão, como usuário comum;
- fora do container, o comando confere os commits (pelo menos um, sem atribuição), envia a branch `{tipo}/loop-autonomo/{número}` e abre um PR em rascunho; nunca envia para a `main`;
- pergunta do agente vira comentário na tarefa, com o rótulo `situação: precisa de decisão`;
- limite de voltas (`--voltas`, padrão 5), parada quando o backlog esvazia e progresso anotado em `.git/tarefas-executar/progresso.md`;
- modo com humano (`--uma-vez`): uma volta, com a branch só local, para calibrar as instruções antes de deixar rodando.

## Consequências

- O loop só serve para repositório com testes e padrões escritos: sem eles, nada confere o que o agente fez. Tarefas autônomas devem vir da skill `github-criar-spec`.
- Cada PR do loop passa pela revisão normal e só é mesclado com pedido do Daniel.
- O token do Claude está ao alcance do agente dentro do container; o repositório clonado não deve ter segredos.
- Não há paralelismo nem integrador: uma tarefa por volta, uma volta por vez. Fica para quando houver backlog que justifique.
- Precisa de Docker na máquina e gasta uso do plano do Claude a cada volta.
