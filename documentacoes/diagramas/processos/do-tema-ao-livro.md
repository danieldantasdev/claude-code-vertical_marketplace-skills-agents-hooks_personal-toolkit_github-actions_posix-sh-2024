# Do tema ao livro

- **Pergunta que responde:** que passos levam o tema de um volume até o livro publicado, e onde o Daniel decide?
- **Tipo:** processo
- **Assunto:** produção de livros
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/modelos/livro/quarto/`
- **Última conferência:** 2026-12-23

As peças e o lugar de cada uma estão em [produção de livros por dentro](../conteineres/producao-de-livros.md). O ciclo de cada tarefa (branch, commit, PR e merge) está em [da tarefa ao release](da-tarefa-ao-release.md) e aqui aparece resumido.

```mermaid
flowchart TD
    subgraph saga["Sessão da saga"]
        escolhe{{"Daniel escolhe o volume<br/>sessao-organizar-saga (prevista, #239)"}}
        escolhe --> repo["Repositório do volume<br/>github-criar-repositorio"]
        repo --> abre["Abre a sessão do volume"]
    end

    subgraph planejar["Sessão do volume: planejar com livro-planejar-volume (prevista, #244)"]
        entrevista["Entrevista<br/>público, recorte e fronteiras"]
        entrevista --> pesquisa["Fontes de cada capítulo<br/>pesquisador-de-fontes (previsto, #241)"]
        pesquisa --> spec["Spec do livro<br/>modelo (previsto, #240)"]
        spec --> aprova{{"Daniel aprova a spec?"}}
        aprova -->|não| entrevista
        aprova -->|sim| tarefas["Spec entra por PR e vira<br/>uma tarefa por capítulo<br/>github-criar-spec"]
    end

    subgraph escrever["Sessão do volume: escrever, um capítulo por vez"]
        texto["Escrita do capítulo"]
        texto --> forma["Testes de livro<br/>forma, citações e siglas"]
        forma --> fatos["Fatos contra as fontes<br/>verificador-de-fatos (previsto, #242)"]
        fatos --> clareza["Clareza e português<br/>revisor-de-texto"]
        clareza --> pendente{"Algo a corrigir?"}
        pendente -->|sim| texto
        pendente -->|não| merge{{"Daniel pede o merge do PR"}}
        merge --> ultimo{"Último capítulo?"}
        ultimo -->|não| texto
    end

    abre --> entrevista
    tarefas --> texto
    ultimo -->|sim| final{{"Daniel lê e aprova a versão final<br/>última tarefa da milestone"}}
    final --> publica["Release com EPUB e PDF<br/>e envio à KDP pelo Daniel"]
    publica --> retro["Retrospectiva<br/>correção vira tarefa no central"]
    retro -.->|andamento do volume| escolhe

    classDef humano stroke-dasharray: 5 5
    class escolhe,aprova,merge,final humano
```

**Legenda:** hexágono tracejado é o ponto em que só o Daniel decide; losango é decisão da sessão. As molduras dizem em que sessão o passo acontece. "Prevista" ou "previsto", com o número da tarefa, marca a peça que ainda não existe; a tarefa que a cria tira a marca. O pesquisador trabalha antes da escrita e o verificador, depois, em contexto novo: quem levanta a fonte não confere o texto. A fonte que nenhum dos dois consegue abrir (livro impresso, artigo pago) aparece na spec como não lida e fica com o Daniel. A leitura final é uma tarefa própria, a última da milestone, porque é o merge dela que fecha a versão e dispara o release. As tarefas de capítulo levam `execução: com humano`, e por isso o loop autônomo não as pega.
