# Quem chama cada skill e cada agente

- **Pergunta que responde:** que skill ou regra chama cada skill e cada agente do plugin, e qual deles ninguém chama?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/claude-md/CLAUDE.md`
- **Última conferência:** 2027-01-02

O caminho da mudança está no [fluxo de ponta a ponta](fluxo-de-ponta-a-ponta.md); este documento mostra só as chamadas. O primeiro desenho vai do pedido até começar a mudança:

```mermaid
flowchart TD
    pedido{{"Pedido do Daniel"}} -->|regra do CLAUDE.md global| tarefa["github-criar-tarefa"]
    tarefa -->|"pedido vago ou grande"| entrevista["alinhamento-entrevistar-mudanca"]
    entrevista -.->|"oferece, se só vendo se decide"| prototipo["alinhamento-criar-prototipo"]
    entrevista -->|termo fixado| glossario["documentacao-manter-glossario"]
    prototipo -->|termo novo| glossario
    entrevista -->|maior que uma tarefa| spec["github-criar-spec"]
    entrevista -->|cabe numa tarefa| tarefa
    spec -->|cada tarefa da spec| tarefa
    spec -->|falta decisão| entrevista
    spec -->|"termo novo"| glossario
    tarefa -.->|Daniel pede| branch["git-criar-branch"]
    spec -->|"branch, commit e PR do arquivo da spec"| branch
    tarefa -->|"bugfix ou hotfix: a reprodução"| erro["codigo-diagnosticar-erro"]
    branch -->|"bugfix ou hotfix: o resto"| erro
    branch -.->|"oferece em execução: autônoma"| impl["Agente implementador"]

    classDef humano stroke-dasharray: 5 5
    class pedido humano
```

O segundo vai da mudança pronta até a retrospectiva:

```mermaid
flowchart TD
    mudanca{{"Mudança pronta"}} -.->|Daniel pede| commit["git-criar-commit"]
    commit -.->|Daniel pede| pr["github-criar-pr"]
    pr -->|"o diff toca um diagrama ou o que ele descreve,<br/>salvo só conteúdo de livro"| diagramas["documentacao-criar-diagramas"]
    pr -->|"termo novo ou trocado,<br/>ou glossário mudado"| glossario["documentacao-manter-glossario"]
    pr -->|"1º, texto, figura ou referência mudou"| fatos["Agente verificador-de-fatos"]
    pr -->|"2º, matemática mudou"| contas["Agente verificador-de-matematica"]
    pr -->|"3º, texto, figura ou referência mudou"| texto["Agente revisor-de-texto"]
    pr -->|"por último, salvo mudança mínima"| revisor["Agente revisor-de-codigo"]
    pr -->|"muda comportamento,<br/>antes do ensaio"| qa["github-planejar-qa"]
    pr -.->|Daniel pede| mesclar["github-mesclar-pr"]
    mesclar -->|"muda comportamento e falta o plano"| qa
    mesclar -->|"falta a revisão no PR"| revisor
    mesclar -->|"livro: falta a verificação"| texto
    mesclar -->|"livro: falta a verificação"| fatos
    mesclar -->|"livro: matemática sem verificação"| contas
    mesclar -.->|sugere ao fechar a milestone| retro["github-fazer-retrospectiva"]
    retro -->|correção aceita| tarefa["github-criar-tarefa"]
    retro -->|termo confuso| glossario

    classDef humano stroke-dasharray: 5 5
    class mudanca humano
```

A lista completa, com o que falta ligar. A regra 45 de arquitetura (`conferir-chamadas.sh`) a confere contra as skills e os agentes: reprova o que não está nela, o que não se alcança a partir do `CLAUDE.md` global, quem não cita o que ela diz que chama e a linha sem ninguém e sem a tarefa que liga. Quantas vezes cada um foi chamado de fato, o comando `usos-contar` diz na retrospectiva.

| Skill ou agente | Quem chama hoje | Como | O que falta |
| --- | --- | --- | --- |
| `github-criar-repositorio` | `CLAUDE.md` global, `sessao-organizar-saga` | regra; para o volume novo | |
| `github-adotar-repositorio` | `github-criar-repositorio`, agente `diagnosticador-de-repositorio` | se o repositório já existe; recomenda, sem `PADROES.md` | |
| Agente `diagnosticador-de-repositorio` | `github-adotar-repositorio` | oferece no fim | |
| `alinhamento-entrevistar-mudanca` | `github-criar-tarefa`, `github-criar-spec`, `livro-planejar-volume` | em pedido vago ou grande; se faltar decisão; as regras da entrevista | |
| `alinhamento-criar-prototipo` | `alinhamento-entrevistar-mudanca` | oferece, se só vendo se decide | |
| `documentacao-manter-glossario` | `alinhamento-entrevistar-mudanca`, `alinhamento-criar-prototipo`, `github-criar-spec`, `github-criar-pr`, `github-fazer-retrospectiva`, `livro-planejar-volume` | se houver termo novo, trocado ou confuso; antes do PR, sempre que o diff muda o glossário | |
| `github-criar-spec` | `alinhamento-entrevistar-mudanca`, `github-criar-tarefa`, `git-criar-branch`, `livro-planejar-volume` | se não couber numa tarefa ou num PR; com a spec do livro aprovada | |
| `codigo-diagnosticar-erro` | `github-criar-tarefa`, `git-criar-branch` | em `bugfix` e `hotfix`: a reprodução antes da tarefa, o resto na branch | |
| `github-criar-tarefa` | `CLAUDE.md` global, `alinhamento-entrevistar-mudanca`, `codigo-diagnosticar-erro`, `documentacao-manter-glossario`, `git-criar-branch`, `github-adotar-repositorio`, `github-criar-pr`, `github-criar-spec`, `github-fazer-retrospectiva`, `github-mesclar-pr`, `github-planejar-qa`, `sessao-organizar-saga` | regra; nas skills, quando geram trabalho; para pedir a mudança da lista das sagas | |
| `git-criar-branch` | `CLAUDE.md` global, `github-adotar-repositorio` e `github-criar-spec` | regra | |
| Agente `implementador` | `git-criar-branch` | oferece em tarefa `execução: autônoma` | |
| `sessao-criar-passagem` | `CLAUDE.md` global, `sessao-organizar-saga` | oferece ao terminar a tarefa em conversa já resumida, ou na troca de sessão | |
| `git-criar-commit` | `CLAUDE.md` global, `github-adotar-repositorio` e `github-criar-spec` | regra | |
| `documentacao-criar-diagramas` | `github-criar-pr` | se houver `documentacoes/diagramas/` e o diff toca um diagrama ou o que ele descreve; no PR só de conteúdo de livro, se o desenho muda ou há dúvida | |
| Agente `revisor-de-texto` | `github-criar-pr`, `github-mesclar-pr` | em PR que muda texto, figura ou referência do livro, salvo mudança mínima; no merge, se faltar | |
| Agente `revisor-de-codigo` | `github-criar-pr`, `github-mesclar-pr` | obrigatório, salvo mudança mínima; no merge, se faltar | |
| `github-criar-pr` | `CLAUDE.md` global, `github-adotar-repositorio` e `github-criar-spec` | regra | |
| `github-planejar-qa` | `github-criar-pr`, `github-mesclar-pr` | se muda comportamento, antes do ensaio; o merge não segue sem o plano, a dispensa ou o motivo de não se aplicar | |
| `github-mesclar-pr` | `CLAUDE.md` global | regra, com pedido do Daniel | |
| `github-fazer-retrospectiva` | `github-mesclar-pr` | sugere ao fechar a milestone | |
| `sessao-organizar-saga` | `CLAUDE.md` global | regra, em volume novo, sessão de coleção ou de saga, andamento delas e mudança da lista das sagas | |
| `livro-planejar-volume` | `sessao-organizar-saga`, `alinhamento-entrevistar-mudanca` | no texto que abre a sessão do volume; para um livro inteiro | |
| `livro-escrever-matematica` | `github-criar-spec` | no corpo da tarefa do capítulo com matemática | |
| Agente `pesquisador-de-fontes` | `livro-planejar-volume` | um por capítulo, depois da entrevista | |
| Agente `verificador-de-fatos` | `github-criar-pr`, `github-mesclar-pr` | em PR que muda texto, figura ou referência do livro, salvo mudança mínima; no merge, se faltar | |
| Agente `verificador-de-matematica` | `github-criar-pr`, `github-mesclar-pr` | em PR de livro que muda matemática; no merge, se faltar | |
| Agente `revisor-do-livro-inteiro` | `github-criar-spec` | no corpo da tarefa de leitura final | |

**Legenda:** Seta cheia: o texto da skill ou da regra manda usar. Seta pontilhada: só oferece ou sugere, ou é o Daniel que pede (o rótulo diz qual). Branch, commit, PR e merge têm as duas coisas: o `CLAUDE.md` global diz que skill usar, e o Daniel dá a partida. O hexágono tracejado é o ponto de partida. Tudo na lista também pode ser pedido diretamente. Estão só na tabela, e não nos desenhos: criar e adotar repositório, o diagnóstico, a passagem de contexto, a organização das sagas, o planejamento de livro, a escrita de matemática, a revisão do livro inteiro e a `github-criar-spec` chamada para dividir uma tarefa ou uma branch grande demais. Citação que não manda usar (como a da `github-mesclar-pr`, que aponta a `git-criar-branch` para desligar uma branch) não entra em lugar nenhum. O agente `general-purpose`, que a `github-criar-pr` chama para escrever a lista de mudanças tentadas em texto, é do Claude Code, e não do plugin, e por isso também não entra. Os comandos de `bin/` e os hooks também ficaram de fora: os hooks estão em [hooks por momento](hooks-por-momento.md).
