# Do tema às tarefas do livro

- **Pergunta que responde:** que passos levam o tema de um volume até as tarefas dos capítulos, e onde o Daniel decide?
- **Tipo:** processo
- **Assunto:** produção de livros
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/modelos/livro/quarto/`
- **Última conferência:** 2027-01-02

É a primeira metade do caminho; a segunda está em [do capítulo ao livro publicado](do-capitulo-ao-livro.md). As peças e o lugar de cada uma estão em [produção de livros por dentro](../conteineres/producao-de-livros.md).

```mermaid
flowchart TD
    subgraph colecao["Sessão da coleção: sessao-organizar-saga"]
        anos{"Coleção com os<br/>anos conferidos?"}
        anos -->|"não: mostra ou propõe<br/>a tarefa que os confere"| espera(["Nenhum volume novo se abre"])
        anos -->|sim| qual{{"Daniel escolhe a saga"}}
    end

    subgraph saga["Sessão da saga: sessao-organizar-saga"]
        escolhe{{"Daniel escolhe o volume"}}
        escolhe --> repo{{"Daniel confirma o repositório<br/>github-criar-repositorio"}}
        repo --> pede["Pede a mudança da lista das sagas<br/>o volume e as fronteiras, numa tarefa"]
        abre["Abre a sessão do volume"]
    end

    subgraph plugin["plugin-central: sessao-organizar-saga"]
        grava["Grava a mudança<br/>na lista das sagas, por PR"]
        grava --> mesclar{{"Daniel aprova o PR<br/>e pede o merge da lista"}}
    end

    subgraph planejar["Sessão do volume: livro-planejar-volume"]
        entrevista["Entrevista<br/>público, recorte, fronteiras<br/>e nível de matemática"]
        entrevista --> pesquisa["Fontes de cada capítulo<br/>pesquisador-de-fontes"]
        pesquisa --> spec["Spec do livro<br/>modelo de especificação"]
        spec --> aprova{{"Daniel aprova a spec?"}}
        aprova -->|"não: volta ao ponto que muda"| entrevista
        aprova -->|sim| arquivo["Issue-mãe e PR com o arquivo da spec<br/>github-criar-spec"]
        arquivo --> merge{{"Daniel pede o merge da spec"}}
        merge --> lista{{"Daniel confirma a lista de tarefas"}}
        lista --> tarefas["Tarefas: páginas iniciais, capa,<br/>uma por capítulo, apêndices, leitura final,<br/>rascunho na KDP e publicação"]
    end

    qual -->|abre a sessão da saga| escolhe
    pede --> grava
    mesclar -->|avisa a sessão da saga| abre
    abre --> entrevista
    arquivo -.->|"devolve: spec aprovada"| saga
    tarefas --> fim(["Do capítulo ao livro publicado"])

    classDef humano stroke-dasharray: 5 5
    class qual,escolhe,repo,mesclar,aprova,merge,lista humano
```

**Legenda:** com 2 volumes abertos, a sessão da saga para antes da escolha, e a da coleção não abre outra saga, salvo a que está sem sessão e já tem volume aberto ou "Escrito" com tarefa do rascunho na KDP ou da publicação aberta. A coleção de uma saga só segue os mesmos passos, com as duas sessões. Com ano a conferir, só se abre a sessão da saga que já tem volume aberto, escrito ou publicado, para cuidar dele. A sessão da saga confere os anos de novo antes de abrir um volume. A coleção tem os anos conferidos quando nenhum volume dela, em nenhuma saga, está "a conferir". Losango é decisão, e o hexágono tracejado é o ponto em que só o Daniel decide. As molduras dizem em que sessão o passo acontece e que skill a conduz; a `plugin-central` é a sessão do repositório central, a única que grava na lista das sagas. Seta pontilhada é a informação que volta à sessão da saga, que confere as fronteiras antes do merge. A fonte que o pesquisador não consegue abrir (livro impresso, artigo pago) aparece na spec como "não li" e fica com o Daniel. A entrevista pergunta o nível de matemática, a spec diz que capítulos têm, e a tarefa deles manda usar a skill `livro-escrever-matematica`.
