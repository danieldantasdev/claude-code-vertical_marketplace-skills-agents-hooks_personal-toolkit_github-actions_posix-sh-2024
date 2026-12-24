# Do tema às tarefas do livro

- **Pergunta que responde:** que passos levam o tema de um volume até as tarefas dos capítulos, e onde o Daniel decide?
- **Tipo:** processo
- **Assunto:** produção de livros
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/modelos/livro/quarto/`
- **Última conferência:** 2026-12-24

É a primeira metade do caminho; a segunda está em [do capítulo ao livro publicado](do-capitulo-ao-livro.md). As peças e o lugar de cada uma estão em [produção de livros por dentro](../conteineres/producao-de-livros.md).

```mermaid
flowchart TD
    subgraph saga["Sessão da saga: sessao-organizar-saga"]
        escolhe{{"Daniel escolhe o volume"}}
        escolhe --> repo{{"Daniel confirma o repositório<br/>github-criar-repositorio"}}
        repo --> sagas["Põe o volume e as fronteiras<br/>na lista das sagas, por PR"]
        sagas --> mesclar{{"Daniel pede o merge da lista"}}
        mesclar --> abre["Abre a sessão do volume"]
    end

    subgraph planejar["Sessão do volume: livro-planejar-volume (prevista, #244)"]
        entrevista["Entrevista<br/>público, recorte, fronteiras<br/>e nível de matemática"]
        entrevista --> pesquisa["Fontes de cada capítulo<br/>pesquisador-de-fontes (previsto, #241)"]
        pesquisa --> spec["Spec do livro<br/>modelo de especificação (previsto, #240)"]
        spec --> aprova{{"Daniel aprova a spec?"}}
        aprova -->|não| entrevista
        aprova -->|sim| arquivo["Issue-mãe e PR com o arquivo da spec<br/>github-criar-spec (ajuste previsto, #243)"]
        arquivo --> merge{{"Daniel pede o merge da spec"}}
        merge --> lista{{"Daniel confirma a lista de tarefas"}}
        lista --> tarefas["Uma tarefa por capítulo<br/>e a tarefa de leitura final"]
    end

    abre --> entrevista
    tarefas --> fim(["Do capítulo ao livro publicado"])

    classDef humano stroke-dasharray: 5 5
    class escolhe,repo,mesclar,aprova,merge,lista humano
```

**Legenda:** com 2 volumes abertos, a sessão da saga para antes da escolha. Hexágono tracejado é o ponto em que só o Daniel decide. As molduras dizem em que sessão o passo acontece e que skill a conduz. "Prevista" ou "previsto", com o número da tarefa, marca a peça ou o ajuste que ainda não existe; a tarefa que o faz tira a marca. A fonte que o pesquisador não consegue abrir (livro impresso, artigo pago) aparece na spec como não lida e fica com o Daniel. A entrevista pergunta o nível de matemática (previsto, #244), a spec diz que capítulos têm (previsto, #240), e a tarefa deles manda usar a skill `livro-escrever-matematica` (previsto, #243 e #251).
