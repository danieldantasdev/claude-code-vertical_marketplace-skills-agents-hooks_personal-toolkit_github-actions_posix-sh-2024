# ADR007: Loop autônomo em container, com entrega só por PR

- **Situação:** Aceito
- **Data:** 2026-12-12
- **Tarefa:** #49

## Contexto

O ADR006 deixou para depois a camada de execução sem ninguém olhando do método "Skills for Real Engineers": um laço que roda o agente várias vezes, cada vez numa tarefa, até a fila acabar. O Daniel pediu para implementar, com duas regras: nada de credencial no container além do token do Claude, e nunca push direto na `main`. O risco de um agente sem supervisão está no que ele alcança: credenciais, a máquina do usuário e a `main`.

## Opções consideradas

1. **Rodar o Claude Code direto na máquina, em laço:** simples, mas o agente sem pedir permissão alcança tudo o que o usuário alcança, inclusive o login do `gh` e a `main`.
2. **Biblioteca de orquestração de terceiros (como o Sandcastle, em TypeScript):** paralelismo e vários papéis, mas traz Node e uma dependência externa para um kit que é todo em POSIX `sh`.
3. **Um comando em POSIX `sh` que roda cada volta num container Docker:** o container recebe só uma cópia da branch base e o token do Claude; tudo o que fala com o GitHub fica fora, no comando.

## Decisão

Opção 3, no comando `tarefas-executar` do plugin `base`.

**Fila.** Tarefas abertas com `execução: autônoma`, sem bloqueio aberto, sem `situação: bloqueada` nem `situação: precisa de decisão` e sem branch no remoto ou na máquina, com o corpo da issue-mãe, que aponta para o arquivo da spec ([ADR015](ADR015-specs-versionadas-no-repositorio.md)). Consulta que falha deixa a tarefa de fora: sem ninguém olhando, o loop falha fechado. O comando escolhe uma tarefa por volta, a de maior Prioridade e, no empate, a de menor número, e abre o Claude Code com o modelo de linguagem e o esforço de raciocínio que ela sugere (#257). Antes, o próprio agente escolhia, já dentro do container, tarde demais para definir o modelo.

**Isolamento.**

- Cada volta copia só a branch base, atualizada, para um repositório novo numa pasta temporária: sem hardlinks para os objetos da máquina e sem as outras branches.
- No container entram essa cópia, os arquivos de contexto e o token do Claude (`CLAUDE_CODE_OAUTH_TOKEN`, passado só pelo nome). Nenhuma pasta de credenciais é montada.
- O container roda com o uid de quem chamou, sem capacidades extras (`--cap-drop ALL`, `no-new-privileges`), com limite de processos, de memória e de tempo (`--minutos`).
- O agente roda sem pedir permissão. A branch dele sai num git bundle. A máquina nunca roda git dentro da pasta que o agente alterou, porque a configuração do git dali (como `gpg.program`) poderia executar comandos fora do container.

**Conferência e entrega, na máquina.**

- O bundle é lido com `transfer.fsckObjects`. A branch precisa partir da base e ter pelo menos um commit, sem atribuição e sem o token do Claude nas mensagens nem no diff.
- Só então o comando envia `{tipo}/loop-autonomo/{número}` e abre um PR em rascunho. Nunca envia para a `main`.
- Erro ou tempo esgotado no container descarta a volta.
- Pergunta do agente vira comentário na tarefa, com o rótulo `situação: precisa de decisão`, se não tiver o token.

**Limites e calibração.**

- Limite de voltas (`--voltas`, padrão 5) e parada quando a fila esvazia.
- Progresso em `.git/tarefas-executar/progresso.md`, com os registros das últimas 20 voltas.
- Modo com humano (`--uma-vez`): uma volta, com a branch só na máquina, para calibrar as instruções antes de deixar rodando.
- A imagem tem a tag pelo conteúdo do `Dockerfile` e fixa a versão do Claude Code.

**Fora do fluxo de branch, de propósito.** O nome `{tipo}/loop-autonomo/{número}` não tira o resumo do título nem usa `gh issue develop`. Assim o nome é previsível e o comando acha a branch de cada tarefa sem consultar o GitHub. A ligação com a tarefa vem do `Closes #N` do PR.

## Consequências

- O loop só serve para repositório com testes e padrões escritos: sem eles, nada confere o que o agente fez. Tarefas autônomas devem vir da skill `github-criar-spec`.
- Cada PR do loop passa pela revisão normal e só é mesclado com pedido do Daniel. O loop não marca portas sem volta: isso fica para a revisão.
- O token do Claude está ao alcance do agente dentro do container. O comando não publica nada que o contenha, mas o repositório copiado não deve ter segredos.
- Não há paralelismo nem integrador: uma tarefa por volta, uma volta por vez. Fica para quando houver fila que justifique.
- Precisa de Docker na máquina e gasta uso do plano do Claude a cada volta.
