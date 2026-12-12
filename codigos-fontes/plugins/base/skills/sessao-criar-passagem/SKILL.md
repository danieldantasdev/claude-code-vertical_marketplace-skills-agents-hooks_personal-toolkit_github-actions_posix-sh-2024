---
name: sessao-criar-passagem
description: Escreve uma passagem de contexto, um documento curto com o que outra conversa precisa para continuar o trabalho sem reler esta (objetivo, estado, decisões, próximos passos e onde está cada coisa), e a guarda na tarefa. Use quando a conversa estiver longa, antes de trocar de conversa ou de agente, ou quando o usuário pedir uma passagem ou um resumo para continuar depois.
---

# Passagem de contexto

Uma conversa longa raciocina pior e custa mais a cada mensagem. É melhor recomeçar limpa, com um documento que guarda o estado, do que depender do resumo automático, que perde detalhes. A passagem é esse documento.

## Onde guardar

- **Trabalho com tarefa:** num comentário da tarefa (`gh issue comment "$numero" --body-file "$arquivo"`), com o título `## Passagem de contexto`. Fica junto do trabalho e qualquer conversa acha.
- **Sem tarefa:** num arquivo temporário fora do repositório, com o caminho dito ao usuário. Passagem não é commitada: ela envelhece rápido e engana conversas futuras.

## O que escrever

Curto, para ser lido em um minuto, sem repetir o que já está na tarefa, na spec ou no código:

```markdown
## Passagem de contexto

**Objetivo:** uma frase, com o número da tarefa ou da spec.
**Estado:** o que está pronto, o que está pela metade e em que branch.
**Decisões tomadas aqui:** cada uma com o motivo, se ainda não estiver na tarefa, na spec ou num ADR.
**Tentado e descartado:** o que não funcionou e por quê, para ninguém tentar de novo.
**Próximos passos:** em ordem, o primeiro já pronto para começar.
**Perguntas abertas:** o que depende do Daniel.
**Onde está:** arquivos, comandos e links que a próxima conversa vai usar.
```

## Passos

1. Conferir o estado real antes de escrever: `git status`, `git log origin/main..HEAD`, testes. Escrever o que é, não o que se lembra.
2. Escrever a passagem e mostrar ao usuário.
3. Guardar no lugar certo e devolver o link ou o caminho, com a frase para abrir a próxima conversa (por exemplo: "Continue a tarefa #12 a partir da passagem de contexto no último comentário").

## Regras

- Decisão que vale além desta mudança vai para um ADR ou para o glossário, não só para a passagem.
- Nada de token, senha ou dado pessoal na passagem.
- Tudo em português.
