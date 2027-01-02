# Agentes e retrospectiva no fluxo

- **Pergunta que responde:** em que ponto do fluxo cada agente entra, e onde a retrospectiva muda o sistema?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/bin/tarefas-executar`, `codigos-fontes/plugins/base/loop/`, `codigos-fontes/plugins/base/skills/github-criar-pr/SKILL.md`, `codigos-fontes/plugins/base/skills/github-mesclar-pr/SKILL.md`, `codigos-fontes/plugins/base/skills/github-fazer-retrospectiva/`
- **Última conferência:** 2027-01-02

```mermaid
flowchart TD
    antigo["Repositório antigo"] -.->|Daniel pede| diag["Agente diagnosticador-de-repositorio<br/>propõe tarefas"]
    diag -.->|Daniel escolhe| criar["Skill github-criar-tarefa"]
    volume["Livro novo"] -->|"livro-planejar-volume, um por capítulo"| fontes["Agente pesquisador-de-fontes<br/>diz o que cada fonte sustenta"]
    fontes -->|spec aprovada pelo Daniel| criar
    criar --> tarefa
    tarefa{"Rótulo da tarefa"} -->|"execução: autônoma"| loop["tarefas-executar<br/>container Docker, uma volta por tarefa<br/>claude -p com loop/instrucoes.md<br/>e o modelo sugerido na tarefa"]
    tarefa -->|"execução: com humano"| sessao["Sessão do Daniel com o Claude Code<br/>no modelo sugerido na tarefa<br/>agente implementador, se ele aceitar"]
    tarefa -.->|"autônoma, com o Daniel presente<br/>(a git-criar-branch oferece o implementador)"| sessao
    loop --> rascunho["Branch e PR em rascunho"]
    sessao -->|"salvo mudança mínima"| plano["Skill github-planejar-qa<br/>plano escrito antes do ensaio,<br/>ou o motivo de não se aplicar"]
    plano -->|"muda texto, figura ou referência do livro"| capitulo["Agentes verificador-de-fatos,<br/>verificador-de-matematica, se houver<br/>e revisor-de-texto"]
    capitulo --> revisor
    plano -->|"outra mudança, já em commit"| revisor["Agente revisor-de-codigo<br/>para, se algo está fora de commit"]
    revisor --> pr["PR aberto pela skill github-criar-pr"]
    rascunho --> merge
    merge -.->|"PR ainda sem revisão (loop, Dependabot, de fora)"| revisor
    sessao -->|"mudança mínima, com a dispensa da revisão<br/>e o motivo de não ter plano"| pr
    pr --> qa["Plano de QA executado, se houver,<br/>e resultado escrito no PR"]
    qa --> merge{{"Daniel pede o merge"}}
    merge --> fecha{"Milestone fechada?"}
    fecha -->|sim| retro["Skill github-fazer-retrospectiva<br/>sugerida depois do merge<br/>lê as correções e conta os usos"]
    fecha -->|não| tarefa
    retro --> sistema["PADROES.md, glossário,<br/>skills e documentos"]
    sistema --> tarefa

    classDef humano stroke-dasharray: 5 5
    class sessao,merge humano
```

**Legenda:** os nós tracejados são os pontos em que o Daniel decide ou está presente. O loop autônomo não usa os agentes do plugin: ele roda o Claude Code sem interface, com as `instrucoes.md` da volta e o modelo de linguagem e o esforço de raciocínio que a tarefa sugere, faz commit na branch do loop e termina num PR em rascunho, sem nunca enviar nada para a `main`. O `implementador` (contexto novo, só a tarefa) é o agente que faz, na sessão, uma tarefa já especificada: a `git-criar-branch` o oferece em tarefa `execução: autônoma`, e o Daniel aceita ou não. A revisão é obrigatória antes de abrir o PR (passo "Revisão de código" da `github-criar-pr`); a mudança mínima, que só acerta a escrita, vai direto ao PR com a dispensa da revisão e o motivo de não ter plano. O plano de QA vem antes do ensaio e da revisão, e a skill só é chamada se o PR muda comportamento, como ela o define; nos outros, o PR diz por que o plano não se aplica. Antes da revisão, em texto que alguém segue, a sessão aplica a regra nova a casos reais, e um agente do próprio Claude Code (`general-purpose`), fora do desenho, escreve a lista de mudanças tentadas. O PR em rascunho do loop nasce sem revisão: depois que o Daniel pede o merge, a `github-mesclar-pr` roda o `revisor-de-codigo`, tira o PR do rascunho e só então mescla (seta pontilhada). O `diagnosticador-de-repositorio` vem antes da tarefa: compara o repositório com o que está escrito nele e só propõe. O `revisor-de-texto` revisa os arquivos `.qmd` dos livros. O `pesquisador-de-fontes` trabalha antes da escrita, chamado pela `livro-planejar-volume`; o `verificador-de-fatos` e o `verificador-de-matematica` trabalham depois, em [do capítulo ao livro publicado](do-capitulo-ao-livro.md). No PR que muda texto do livro (`.qmd`), esses agentes vêm antes do `revisor-de-codigo`. O `revisor-do-livro-inteiro` não aparece no desenho: entra uma vez por livro, na tarefa de leitura final. As tarefas de capítulo são `execução: com humano`, e quem escreve é a sessão do volume, não o `implementador`. A retrospectiva é uma sugestão depois de fechar a milestone; ela lê as correções e conta quantas vezes cada skill e cada agente foi chamado (`usos-contar`), e cada proposta que o Daniel aceita muda o sistema e vale para as tarefas seguintes. Ficaram de fora a entrevista e a spec, que estão em [da tarefa ao release](da-tarefa-ao-release.md).
