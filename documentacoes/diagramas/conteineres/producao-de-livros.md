# Produção de livros por dentro

- **Pergunta que responde:** que peças produzem um livro, e em que lugar cada uma vive?
- **Tipo:** contêineres
- **Assunto:** produção de livros
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/modelos/livro/quarto/`, `codigos-fontes/testes-de-livro/`, `documentacoes/sagas/`
- **Última conferência:** 2026-12-24

A ordem dos passos está em [do tema às tarefas do livro](../processos/do-tema-as-tarefas-do-livro.md) e [do capítulo ao livro publicado](../processos/do-capitulo-ao-livro.md); a decisão, no [ADR014](../../registros-de-decisao-de-arquitetura/ADR014-producao-de-livros-por-saga.md).

```mermaid
flowchart TB
    daniel(["Daniel"])

    subgraph central["Repositório central: regras e ferramentas"]
        direction LR
        skills["Skills<br/>sessao-organizar-saga<br/>livro-planejar-volume (prevista, #244)<br/>livro-escrever-matematica (prevista, #251)<br/>github-criar-spec (ajuste previsto, #243)<br/>e as demais"]
        agentes["Agentes<br/>pesquisador-de-fontes (previsto, #241)<br/>verificador-de-fatos (previsto, #242)<br/>verificador-de-matematica (previsto, #252)<br/>revisor-de-texto<br/>revisor-do-livro-inteiro (previsto, #254)"]
        modelo["Modelo de repositório livro/quarto<br/>com as regras dos livros já feitos (previstas, #253),<br/>o modelo de especificação (previsto, #240)<br/>e o formato e as regras de matemática (previstos, #250)"]
        lista["Lista das sagas<br/>volumes, fronteiras e termos<br/>documentacoes/sagas/"]
        testes["Testes de livro<br/>estrutura, termos e citações<br/>fórmulas (previsto, #250)"]
    end

    subgraph sessoes["Sessões do Claude Code"]
        direction LR
        saga["Sessão da saga<br/>uma por saga, coordena"]
        volume["Sessão do volume<br/>uma por livro, escreve"]
    end

    subgraph livro["Repositório do volume"]
        direction LR
        spec["Spec do livro"]
        capitulos["Capítulos, figuras e fontes"]
        release["Release com EPUB e PDF"]
    end

    daniel -->|escolhe o volume| saga
    daniel -->|responde, aprova e pede o merge| volume
    saga -->|cria o repositório e abre a sessão| volume
    volume -.->|devolve andamento e pendências| saga
    saga -->|atualiza por PR| lista
    lista -->|lida antes de planejar| volume
    skills -->|instruem| sessoes
    volume -->|chama| agentes
    modelo -->|dá origem| livro
    volume -->|escreve por PR| spec
    spec -->|guia| capitulos
    testes -->|conferem no CI| capitulos
    capitulos --> release
```

**Legenda:** cada moldura é um lugar: o repositório central guarda o que vale para todos os livros, a sessão é uma conversa do Claude Code e o repositório do volume guarda um livro só. Seta cheia é ação; a pontilhada é a volta de informação para a sessão da saga. "Prevista" ou "previsto", com o número da tarefa, marca a peça que ainda não existe; a tarefa que a cria tira a marca. Os agentes não ficam abertos: a sessão do volume os chama, eles devolvem um relatório e terminam. Os testes de livro também conferem siglas, capa e outros pontos, que cada livro liga no `livro.yml`. O que falha num livro por causa de uma ferramenta vira tarefa no repositório central: a correção de skill e de agente chega aos outros livros pela atualização do plugin; a de teste e de workflow, pela tag principal; e a do modelo de repositório vale só para os livros criados depois.
