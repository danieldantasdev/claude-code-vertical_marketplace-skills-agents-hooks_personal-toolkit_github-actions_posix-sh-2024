# Ciclo de uma tarefa, com hooks e agentes

- **Pergunta que responde:** quem fala com quem, e em que ordem, do pedido do Daniel ao merge de uma tarefa, e onde os hooks interrompem?
- **Tipo:** sequência
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/hooks/hooks.json`, `codigos-fontes/plugins/base/agents/`
- **Última conferência:** 2027-01-02

```mermaid
sequenceDiagram
    actor D as Daniel
    participant C as Claude Code
    participant S as Skills
    participant H as Hooks
    participant A as Agentes
    participant G as gh e GitHub

    C->>H: início da sessão, SessionStart
    H-->>C: ativa o .githooks, se ainda não estiver ligado
    D->>C: pede a mudança
    C->>S: alinhamento-entrevistar-mudanca e github-criar-spec
    S-->>D: uma pergunta por vez, com a resposta recomendada
    C->>S: github-criar-tarefa e git-criar-branch
    S->>G: issue, campos, Project e gh issue develop
    G-->>C: modelo e esforço de raciocínio sugeridos na tarefa
    opt a tarefa deixa uma decisão para o Daniel
        S-->>D: uma pergunta só dela, com as opções e a recomendada
        D->>C: a escolha, antes de gravar o que depende dela
        C->>G: escreve a escolha no item da tarefa
    end
    C->>C: põe a sessão no modelo e no esforço sugeridos, antes de editar
    C->>S: git-criar-commit
    S-->>D: mensagem e trechos principais, antes e depois, para confirmar
    C->>H: git commit, PreToolUse
    H-->>C: bloqueia co-autoria, rodapé, verificações puladas e token, e avisa se faltou a skill
    C->>S: github-criar-pr
    C->>C: confere cada item da tarefa contra o diff
    opt o PR muda comportamento
        C->>S: github-planejar-qa
        S-->>C: plano de QA, escrito antes do ensaio
    end
    opt mudança que não é mínima
        C->>A: revisor-de-codigo, com tudo em commit
        A-->>C: achados, sem alterar arquivos
        C->>C: corrige ou justifica no PR
    end
    S-->>D: título, descrição com o plano de QA, milestone e trechos principais para confirmar
    C->>H: git push e gh pr create, PreToolUse
    H-->>C: bloqueia push na main e rodapé de atribuição, e avisa se faltou a skill
    S->>G: PR com Closes, milestone e Status Em revisão
    C->>C: executa o plano de QA e escreve no PR o que ele mostrou
    D->>C: pede o merge
    C->>S: github-mesclar-pr
    C->>H: merge pelo gh, PreToolUse
    H-->>C: barra se faltou a skill
    S->>G: CI, checklists, versão fechada com a porta sem volta marcada, merge e limpeza da branch
    G-->>D: tarefa e PR Concluído, versão publicada se for a última
```

**Legenda:** setas cheias são chamadas e tracejadas são respostas. O participante `Hooks` aparece onde ele pode interromper; na prática, o `PreToolUse` roda antes de **cada** comando `Bash` do agente, e o desenho marca só os momentos em que algum hook age (o detalhe, hook por hook, está em [hooks por momento](../processos/hooks-por-momento.md)). O primeiro bloco "opt" é a decisão que muda o jeito de o Daniel trabalhar ou usar o resultado: a aprovação de outra coisa não vale como resposta, e o detalhe técnico o Claude Code escolhe e conta. Decisão que ainda estiver sem resposta na conferência dos itens é perguntada ali, antes do PR. O segundo é o plano de QA; no PR que não muda comportamento, "Como testar" diz por que ele não se aplica. O terceiro é a revisão, que a `github-criar-pr` exige; só a mudança mínima, que apenas acerta a escrita, passa sem ela, com a dispensa escrita no PR. O Daniel confirma a mensagem de commit, o conteúdo do PR e o pedido de merge, e nos dois primeiros vê na conversa os trechos principais, com o antes e o depois, e a imagem do diagrama que mudou; nada disso acontece sozinho. No terminal, a sessão não troca o próprio modelo de linguagem: o Claude Code diz ao Daniel o que escolher em `/model` e `/effort`. Ficaram de fora o CI do GitHub e o `publicar`, que estão em [publicar e mover a tag v2](publicar-e-mover-a-tag-v2.md), e o loop autônomo, em [agentes e retrospectiva no fluxo](../processos/agentes-e-retrospectiva-no-fluxo.md).
