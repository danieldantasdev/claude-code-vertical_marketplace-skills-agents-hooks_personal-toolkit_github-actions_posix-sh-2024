# Fluxo de ponta a ponta

- **Pergunta que responde:** por onde uma mudança entra, em repositório novo ou existente, e que caminho percorre até o release?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/hooks/`, `.github/workflows/publicar.yml`
- **Última conferência:** 2026-12-22

Este é o mapa. Cada parte tem o seu desenho de detalhe:

- repositório novo: [do repositório vazio à primeira tarefa](do-repositorio-vazio-a-primeira-tarefa.md);
- o que acontece antes de existir a tarefa: [caminhos até a tarefa](caminhos-ate-a-tarefa.md);
- da tarefa ao release, passo a passo: [da tarefa ao release](da-tarefa-ao-release.md) e [ciclo de uma tarefa](../sequencias/ciclo-de-uma-tarefa-com-hooks-e-agentes.md);
- as peças que entram no meio do caminho: [apoio durante a tarefa](apoio-durante-a-tarefa.md);
- agentes, loop e retrospectiva: [agentes e retrospectiva no fluxo](agentes-e-retrospectiva-no-fluxo.md).

```mermaid
flowchart TD
    novo{{"Repositório novo"}} -->|Daniel pede| criar["github-criar-repositorio<br/>kit, Project, milestone e tarefa 1"]
    existente{{"Repositório existente"}} -->|Daniel abre a sessão| hooks[["Hooks do plugin passam a valer"]]
    criar -->|a tarefa 1 já nasce pronta| tarefa["Tarefa no Project<br/>github-criar-tarefa"]
    hooks --> caminhos["Caminhos até a tarefa"]
    caminhos --> tarefa
    tarefa -.->|Daniel pede| branch["git-criar-branch"]
    branch -.->|Daniel pede| commit["Mudança e git-criar-commit"]
    commit -.->|Daniel pede| pr["github-criar-pr"]
    pr -.->|Daniel pede| merge["github-mesclar-pr"]
    merge --> publicar[["publicar: tag e release,<br/>se a versão fechou"]]
    publicar -.->|skill sugere| retro["github-fazer-retrospectiva"]
    retro -->|correção aceita| tarefa

    classDef humano stroke-dasharray: 5 5
    class novo,existente humano
```

**Legenda:** Seta cheia: o texto da skill manda seguir. Seta pontilhada: a skill só sugere, ou é o Daniel que pede (o rótulo diz qual). Borda tracejada: o Daniel decide ou pede. Barras laterais: automático, sem ninguém chamar. O hexágono é o ponto de partida. Não há skill que adote um repositório existente no padrão: nele, a `github-criar-tarefa` cria o Project e os rótulos se faltarem, e o resto do kit (padrões, glossário, workflows, `.githooks` e proteção da `main`) não é aplicado. Sem o workflow `publicar`, o release não sai sozinho.
