# Agentes e retrospectiva no fluxo

- **Pergunta que responde:** em que ponto do fluxo cada agente entra, e onde a retrospectiva muda o sistema?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/bin/tarefas-executar`, `codigos-fontes/plugins/base/loop/`, `codigos-fontes/plugins/base/skills/github-criar-pr/SKILL.md`, `codigos-fontes/plugins/base/skills/github-fazer-retrospectiva/`
- **Última conferência:** 2026-12-23

```mermaid
flowchart TD
    antigo["Repositório antigo"] -.->|Daniel pede| diag["Agente diagnosticador-de-repositorio<br/>propõe tarefas"]
    diag -.->|Daniel escolhe| criar["Skill github-criar-tarefa"]
    volume["Livro novo"] -->|"livro-planejar-volume (prevista, #244)"| fontes["Agente pesquisador-de-fontes<br/>(previsto, #241)"]
    fontes -->|spec aprovada pelo Daniel| criar
    criar --> tarefa
    tarefa{"Rótulo da tarefa"} -->|"execução: autônoma"| loop["tarefas-executar<br/>container Docker, uma volta por tarefa<br/>claude -p com loop/instrucoes.md"]
    tarefa -->|"execução: com humano"| sessao["Sessão do Daniel com o Claude Code<br/>agente implementador, se ele pedir"]
    tarefa -.->|"autônoma, com o Daniel presente<br/>(oferta do implementador prevista, #249)"| sessao
    loop --> rascunho["Branch e PR em rascunho"]
    sessao -->|"muda texto do livro (.qmd)"| capitulo["Agentes verificador-de-fatos (previsto, #242),<br/>verificador-de-matematica, se houver (previsto, #252)<br/>e revisor-de-texto (obrigatório previsto, #243)"]
    capitulo --> revisor
    sessao -->|outra mudança| revisor["Agente revisor-de-codigo<br/>(obrigatório previsto, #248)"]
    revisor --> pr["PR aberto pela skill github-criar-pr"]
    rascunho --> merge
    pr --> qa["Skill github-planejar-qa"]
    qa --> merge{{"Daniel pede o merge"}}
    merge --> fecha{"Milestone fechada?"}
    fecha -->|sim| retro["Skill github-fazer-retrospectiva<br/>sugerida depois do merge"]
    fecha -->|não| tarefa
    retro --> sistema["PADROES.md, glossário,<br/>skills e documentos"]
    sistema --> tarefa

    classDef humano stroke-dasharray: 5 5
    class sessao,merge humano
```

**Legenda:** os nós tracejados são os pontos em que o Daniel decide ou está presente. O loop autônomo não usa os agentes do plugin: ele roda o Claude Code sem interface, com as `instrucoes.md` da volta, faz commit na branch do loop e termina num PR em rascunho, sem nunca enviar nada para a `main`. O `implementador` (contexto novo, só a tarefa) é o agente que o Daniel chama na sessão para uma tarefa já especificada; hoje nenhuma skill o oferece, e a tarefa #249 faz a `git-criar-branch` oferecê-lo em tarefa `execução: autônoma`. Hoje a revisão é só oferecida antes de abrir o PR (passo "Revisão opcional" da `github-criar-pr`), e o Daniel pode recusar; a tarefa #248 a torna obrigatória, salvo em mudança mínima. O PR em rascunho do loop segue direto para o pedido de merge, depois de conferido pelo Daniel. O `diagnosticador-de-repositorio` vem antes da tarefa: compara o repositório com o que está escrito nele e só propõe. O `revisor-de-texto` revisa os arquivos `.qmd` dos livros. "Previsto", com o número da tarefa, marca o agente que ainda não existe: o `pesquisador-de-fontes` trabalha antes da escrita, e o `verificador-de-fatos` e o `verificador-de-matematica`, depois, em [do capítulo ao livro publicado](do-capitulo-ao-livro.md). No PR que muda texto do livro (`.qmd`), esses agentes vêm antes do `revisor-de-codigo`. O `revisor-do-livro-inteiro` (previsto, #254) não aparece no desenho: entra uma vez por livro, na tarefa de leitura final. Hoje o `revisor-de-texto` só entra quando o Daniel pede. As tarefas de capítulo são `execução: com humano`, e quem escreve é a sessão do volume, não o `implementador`. A retrospectiva é uma sugestão depois de fechar a milestone; cada correção que o Daniel aceita muda o sistema e vale para as tarefas seguintes. Ficaram de fora a entrevista e a spec, que estão em [da tarefa ao release](da-tarefa-ao-release.md).
