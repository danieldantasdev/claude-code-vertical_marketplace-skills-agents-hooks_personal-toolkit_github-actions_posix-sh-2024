# Quem chama cada skill e cada agente

- **Pergunta que responde:** que skill ou regra chama cada skill e cada agente do plugin, e qual deles ninguém chama?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/claude-md/CLAUDE.md`
- **Última conferência:** 2026-12-24

O caminho da mudança está no [fluxo de ponta a ponta](fluxo-de-ponta-a-ponta.md); este documento mostra só as chamadas. O primeiro desenho vai do pedido até começar a mudança:

```mermaid
flowchart TD
    pedido{{"Pedido do Daniel"}} -->|regra do CLAUDE.md global| tarefa["github-criar-tarefa"]
    tarefa -->|"pedido vago ou grande (previsto, #249)"| entrevista["alinhamento-entrevistar-mudanca"]
    entrevista -.->|"só vendo se decide (previsto, #249)"| prototipo["alinhamento-criar-prototipo"]
    entrevista -->|termo fixado| glossario["documentacao-manter-glossario"]
    prototipo -->|termo novo| glossario
    entrevista -->|maior que uma tarefa| spec["github-criar-spec"]
    entrevista -->|cabe numa tarefa| tarefa
    spec -->|cada tarefa da spec| tarefa
    spec -->|falta decisão| entrevista
    spec -->|"termo novo (previsto, #249)"| glossario
    tarefa -.->|Daniel pede| branch["git-criar-branch"]
    spec -->|"branch, commit e PR do arquivo da spec"| branch
    tarefa -->|"bugfix ou hotfix (previsto, #249)"| erro["codigo-diagnosticar-erro"]
    branch -->|"bugfix ou hotfix (previsto, #249)"| erro
    branch -.->|"execução: autônoma (previsto, #249)"| impl["Agente implementador"]

    classDef humano stroke-dasharray: 5 5
    class pedido humano
```

O segundo vai da mudança pronta até a retrospectiva:

```mermaid
flowchart TD
    mudanca{{"Mudança pronta"}} -.->|Daniel pede| commit["git-criar-commit"]
    commit -.->|Daniel pede| pr["github-criar-pr"]
    pr -->|"o diff toca um diagrama"| diagramas["documentacao-criar-diagramas"]
    pr -->|"termo novo ou trocado (previsto, #249)"| glossario["documentacao-manter-glossario"]
    pr -->|"1º, texto do livro mudou (previsto, #243)"| fatos["Agente verificador-de-fatos<br/>(previsto, #242)"]
    pr -->|"2º, matemática mudou (previsto, #243)"| contas["Agente verificador-de-matematica<br/>(previsto, #252)"]
    pr -->|"3º, texto do livro mudou (previsto, #243)"| texto["Agente revisor-de-texto"]
    pr -->|"por último, salvo mudança mínima"| revisor["Agente revisor-de-codigo"]
    pr -->|muda comportamento| qa["github-planejar-qa"]
    pr -.->|Daniel pede| mesclar["github-mesclar-pr"]
    mesclar -.->|"oferece se falta o plano<br/>(obrigatório previsto, #249)"| qa
    mesclar -->|"falta a revisão no PR"| revisor
    mesclar -.->|sugere ao fechar a milestone| retro["github-fazer-retrospectiva"]
    retro -->|correção aceita| tarefa["github-criar-tarefa"]
    retro -->|termo confuso| glossario

    classDef humano stroke-dasharray: 5 5
    class mudanca humano
```

A lista completa, com o que falta ligar:

| Skill ou agente | Quem chama hoje | Como | O que falta |
| --- | --- | --- | --- |
| `github-criar-repositorio` | `CLAUDE.md` global | regra | |
| `github-adotar-repositorio` | agente `diagnosticador-de-repositorio` | recomenda, sem `PADROES.md` | |
| Agente `diagnosticador-de-repositorio` | `github-adotar-repositorio` | oferece no fim | |
| `alinhamento-entrevistar-mudanca` | `github-criar-spec` | se faltar decisão | `github-criar-tarefa`, em pedido vago ou grande (#249) |
| `alinhamento-criar-prototipo` | **ninguém** | | `alinhamento-entrevistar-mudanca` oferece (#249) |
| `documentacao-manter-glossario` | `alinhamento-entrevistar-mudanca`, `alinhamento-criar-prototipo`, `github-fazer-retrospectiva` | se houver termo | `github-criar-spec` e `github-criar-pr` (#249) |
| `github-criar-spec` | `alinhamento-entrevistar-mudanca`, `github-criar-tarefa`, `git-criar-branch` | se não couber numa tarefa ou num PR | |
| `codigo-diagnosticar-erro` | **ninguém** | | `github-criar-tarefa` e `git-criar-branch`, em `bugfix` e `hotfix` (#249) |
| `github-criar-tarefa` | `CLAUDE.md` global e as skills que geram trabalho | regra | |
| `git-criar-branch` | `CLAUDE.md` global, `github-adotar-repositorio` e `github-criar-spec` | regra | |
| Agente `implementador` | **ninguém** | | `git-criar-branch` oferece em tarefa `execução: autônoma` (#249) |
| `sessao-criar-passagem` | **ninguém** | | `CLAUDE.md` global manda oferecer (#249) |
| `git-criar-commit` | `CLAUDE.md` global, `github-adotar-repositorio` e `github-criar-spec` | regra | |
| `documentacao-criar-diagramas` | `github-criar-pr` | se houver `documentacoes/diagramas/` | |
| Agente `revisor-de-texto` | **ninguém** | | `github-criar-pr`, em PR que muda texto do livro (#243) |
| Agente `revisor-de-codigo` | `github-criar-pr`, `github-mesclar-pr` | obrigatório, salvo mudança mínima; no merge, se faltar | |
| `github-criar-pr` | `CLAUDE.md` global, `github-adotar-repositorio` e `github-criar-spec` | regra | |
| `github-planejar-qa` | `github-criar-pr`, `github-mesclar-pr` | se muda comportamento | `github-mesclar-pr`, que hoje avisa e oferece, não segue sem o plano ou a dispensa (#249) |
| `github-mesclar-pr` | `CLAUDE.md` global | regra, com pedido do Daniel | |
| `github-fazer-retrospectiva` | `github-mesclar-pr` | sugere ao fechar a milestone | |
| `sessao-organizar-saga` (prevista, #239) | | | `CLAUDE.md` global, quando o Daniel escolhe o volume (#239) |
| `livro-planejar-volume` (prevista, #244) | | | `sessao-organizar-saga`, no texto que abre a sessão do volume (#239) |
| `livro-escrever-matematica` (prevista, #251) | | | a tarefa do capítulo com matemática, criada pela `github-criar-spec` (#243) |
| Agente `pesquisador-de-fontes` (previsto, #241) | | | `livro-planejar-volume` (#244) |
| Agente `verificador-de-fatos` (previsto, #242) | | | `github-criar-pr`, em PR que muda texto do livro (#243) |
| Agente `verificador-de-matematica` (previsto, #252) | | | `github-criar-pr`, em PR que muda matemática no texto do livro (#243) |
| Agente `revisor-do-livro-inteiro` (previsto, #254) | | | a tarefa de leitura final, criada pela `github-criar-spec` (#254) |

**Legenda:** Seta cheia: o texto da skill ou da regra manda usar. Seta pontilhada: só oferece ou sugere, ou é o Daniel que pede (o rótulo diz qual). Branch, commit, PR e merge têm as duas coisas: o `CLAUDE.md` global diz que skill usar, e o Daniel dá a partida. O hexágono tracejado é o ponto de partida. "Previsto", com o número da tarefa, marca a skill, o agente ou a ligação que ainda não existe. "Ninguém" quer dizer que nenhuma skill, agente ou regra manda usar a skill ou o agente: hoje só entra se o Daniel pedir ou se o Claude Code escolher pela descrição. Tudo na lista também pode ser pedido diretamente. Estão só na tabela, e não nos desenhos: criar e adotar repositório, o diagnóstico, a passagem de contexto, o planejamento de livro, a escrita de matemática, a revisão do livro inteiro e a `github-criar-spec` chamada para dividir uma tarefa ou uma branch grande demais. Citação que não manda usar (como a da `github-mesclar-pr`, que aponta a `git-criar-branch` para desligar uma branch) não entra em lugar nenhum. Os comandos de `bin/` e os hooks também ficaram de fora: os hooks estão em [hooks por momento](hooks-por-momento.md).
