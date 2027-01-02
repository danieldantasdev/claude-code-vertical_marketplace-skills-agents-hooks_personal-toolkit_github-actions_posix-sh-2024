# Produção de livros por dentro

- **Pergunta que responde:** que peças produzem um livro, e em que lugar cada uma vive?
- **Tipo:** contêineres
- **Assunto:** produção de livros
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/modelos/livro/quarto/`, `codigos-fontes/testes-de-livro/`, `documentacoes/livros/`
- **Última conferência:** 2027-01-02

A ordem dos passos está em [do tema às tarefas do livro](../processos/do-tema-as-tarefas-do-livro.md) e [do capítulo ao livro publicado](../processos/do-capitulo-ao-livro.md); a decisão, no [ADR014](../../registros-de-decisao-de-arquitetura/ADR014-producao-de-livros-por-saga.md).

```mermaid
flowchart TB
    daniel(["Daniel"])

    subgraph central["Repositório central: regras e ferramentas"]
        direction LR
        skills["Skills<br/>sessao-organizar-saga<br/>livro-planejar-volume<br/>livro-escrever-matematica<br/>github-criar-spec<br/>e as demais"]
        agentes["Agentes<br/>pesquisador-de-fontes<br/>verificador-de-fatos<br/>verificador-de-matematica<br/>revisor-de-texto<br/>revisor-do-livro-inteiro"]
        modelo["Modelo de repositório livro/quarto<br/>com as regras gerais de texto, de figuras<br/>e de matemática, o formato da fórmula<br/>o modelo de especificação<br/>os planos de figuras e de lançamento<br/>e o que gera a capa, menos o desenho"]
        lista["Lista das sagas<br/>coleções e as cores delas, volumes,<br/>fronteiras, termos<br/>e assuntos sem volume próprio<br/>documentacoes/livros/"]
        testes["Testes de livro<br/>estrutura, termos e citações<br/>e fórmulas do EPUB"]
    end

    subgraph sessoes["Sessões do Claude Code"]
        direction LR
        colecao["Sessão da coleção<br/>uma por coleção, coordena as sagas"]
        saga["Sessão da saga<br/>uma por saga, coordena os volumes"]
        volume["Sessão do volume<br/>uma por livro, escreve"]
        plugin["plugin-central<br/>sessão do repositório central"]
    end

    subgraph livro["Repositório do volume"]
        direction LR
        spec["Spec do livro"]
        capitulos["Capítulos, figuras e fontes"]
        release["Release com EPUB e PDF"]
    end

    daniel -->|escolhe a saga| colecao
    daniel -->|escolhe o volume| saga
    daniel -->|responde, aprova e pede o merge| volume
    daniel -->|aprova a gravação na lista| plugin
    colecao -->|abre a sessão| saga
    saga -.->|devolve o andamento| colecao
    colecao -->|pede: anos e ordem| plugin
    saga -->|cria o repositório e abre a sessão| volume
    volume -.->|devolve andamento e pendências| saga
    saga -->|pede: volumes| plugin
    plugin -->|grava por PR| lista
    lista -->|lida antes de planejar| volume
    skills -->|instruem| sessoes
    volume -->|chama| agentes
    modelo -->|dá origem| livro
    volume -->|escreve por PR| spec
    spec -->|guia| capitulos
    testes -->|conferem no CI| capitulos
    capitulos --> release
```

**Legenda:** cada moldura é um lugar: o repositório central guarda o que vale para todos os livros, a sessão é uma conversa do Claude Code e o repositório do volume guarda um livro só. Seta cheia é ação; a pontilhada é a volta de informação, um nível por vez: do volume à saga e da saga à coleção. A coleção de uma saga só tem as mesmas sessões das outras. A sessão da coleção e a da saga decidem com o Daniel o que muda nos volumes, nas fronteiras e nos termos da lista das sagas, e só a `plugin-central` a grava, com a aprovação dele. Os agentes não ficam abertos: a sessão do volume os chama, eles devolvem um relatório e terminam. Os testes de livro também conferem siglas, capa e outros pontos, que cada livro liga no `livro.yml`. O que falha num livro por causa de uma ferramenta vira tarefa no repositório central: a correção de skill e de agente chega aos outros livros pela atualização do plugin; a de teste e de workflow, pela tag principal; e a do modelo de repositório vale só para os livros criados depois.
