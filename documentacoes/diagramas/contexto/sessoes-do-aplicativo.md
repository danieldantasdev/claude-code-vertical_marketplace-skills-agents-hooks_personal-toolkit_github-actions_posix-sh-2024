# Sessões do aplicativo

- **Pergunta que responde:** que sessões do aplicativo do Claude existem, o que cada uma faz e qual coordena qual?
- **Tipo:** contexto
- **Assunto:** sessões
- **Descreve:** `documentacoes/livros/`, `codigos-fontes/plugins/base/skills/sessao-organizar-saga/`, `codigos-fontes/plugins/base/skills/sessao-criar-passagem/`, `documentacoes/registros-de-decisao-de-arquitetura/ADR014-producao-de-livros-por-saga.md`
- **Última conferência:** 2026-12-30

Retrato das sessões da seção `github` da barra lateral. A sessão central coordena um assunto e repassa o pedido à sessão que o executa, no projeto dela. Nenhuma conferência percebe uma sessão aberta, renomeada ou arquivada: quem muda as sessões atualiza este arquivo. O primeiro desenho mostra as três centrais do topo; os dois seguintes continuam a `open-source-central` e a `projetos-central`, e o último continua a `livros-central`.

## As centrais

```mermaid
flowchart TD
    daniel(["Daniel"])
    conta["conta-central<br/>perfil, conquistas, patrocínio<br/>e regras gerais do GitHub"]
    abertos["open-source-central<br/>contribuições de código aberto"]
    projetos["projetos-central<br/>visão geral dos projetos dele"]
    conquistas["conquistas"]
    patrocinio["patrocínio"]
    patreon["patreon"]

    daniel --> conta
    daniel --> abertos
    daniel --> projetos
    conta --> conquistas
    conta --> patrocinio
    conta --> patreon
```

## Código aberto

```mermaid
flowchart TD
    abertos["open-source-central<br/>prioridades, inventário e acompanhamento"]
    dotnet["dotnet-central<br/>alvos e discussões do .NET,<br/>CommunityToolkit e Microsoft"]
    dapperlib["dapper-lib-central<br/>organização DapperLib"]
    sdk["dotnet-sdk"]
    docs["dotnet-docs"]
    mqtt["dotnet-mqttnet"]
    dapper["dapper<br/>DapperLib/Dapper"]

    abertos --> dotnet
    abertos --> dapperlib
    dotnet --> sdk
    dotnet --> docs
    dotnet --> mqtt
    dapperlib --> dapper
```

## Projetos

```mermaid
flowchart TD
    projetos["projetos-central"]
    ferramentas["ferramentas-central<br/>ferramentas, como o plugin"]
    widgets["widgets-central<br/>widgets"]
    jogos["jogos-central<br/>jogos"]
    livros["livros-central<br/>pedidos sobre os livros"]
    plugin["plugin-central<br/>repositório central"]
    github["meu-github"]

    projetos --> ferramentas
    projetos --> widgets
    projetos --> jogos
    projetos --> livros
    ferramentas --> plugin
    widgets --> github
```

**Legenda:** a caixa `Daniel` é uma pessoa, e as demais são sessões, com o nome na primeira linha. A seta vai de quem coordena a quem responde a ela. O desenho não mostra o aninhamento na barra lateral.

## O que cada uma faz

| Sessão | O que faz | Responde a |
| --- | --- | --- |
| `conta-central` | Perfil, conquistas, patrocínio e regras gerais do GitHub | Daniel |
| `conquistas` | Conquistas do perfil no GitHub | `conta-central` |
| `patrocínio` | Patrocínio pelo GitHub | `conta-central` |
| `patreon` | Página no Patreon | `conta-central` |
| `open-source-central` | Prioridades, inventário e acompanhamento das contribuições de código aberto | Daniel |
| `dotnet-central` | Alvos e discussões do .NET, do CommunityToolkit e da Microsoft | `open-source-central` |
| `dotnet-sdk` | Contribuições ao repositório do SDK do .NET | `dotnet-central` |
| `dotnet-docs` | Contribuições ao repositório da documentação do .NET | `dotnet-central` |
| `dotnet-mqttnet` | Contribuições ao MQTTnet | `dotnet-central` |
| `dapper-lib-central` | A organização DapperLib | `open-source-central` |
| `dapper` | Contribuições ao repositório DapperLib/Dapper | `dapper-lib-central` |
| `projetos-central` | Visão geral dos projetos do Daniel | Daniel |
| `ferramentas-central` | Ferramentas, como o plugin | `projetos-central` |
| `plugin-central` | O repositório central e o plugin `base` | `ferramentas-central` |
| `widgets-central` | Os projetos de widgets | `projetos-central` |
| `meu-github` | O widget `meu-github` | `widgets-central` |
| `jogos-central` | Os projetos de jogos | `projetos-central` |
| `livros-central` | Recebe os pedidos sobre os livros e os leva a quem os executa | `projetos-central` |
| `colecao-a-origem` | A coleção 1: anos, ordem das sagas e fronteiras entre elas | Daniel |
| `colecao-o-sistema-e-as-linguagens` | A coleção 4: anos, ordem das sagas e fronteiras entre elas | Daniel |
| `saga-historias-da-computacao` | Os volumes da saga da computação | `colecao-a-origem` |
| `saga-historias-das-linguagens-de-programacao` | Os volumes da saga das linguagens | `colecao-o-sistema-e-as-linguagens` |
| `saga-historias-dos-ambientes-de-execucao` | Os volumes da saga dos ambientes de execução | `colecao-o-sistema-e-as-linguagens` |
| `livro-historia-da-contagem-e-sistemas-de-numeracao` | O livro da contagem e dos sistemas de numeração | `saga-historias-da-computacao` |
| `livro-historia-do-csharp` | O livro do C# | `saga-historias-das-linguagens-de-programacao` |
| `livro-historia-do-dotnet` | O livro do .NET | `saga-historias-dos-ambientes-de-execucao` |

## Regras entre elas

- A central coordena e repassa; quem executa é a sessão do projeto.
- Publicar no GitHub, abrir sessão e abrir volume exigem pedido explícito do Daniel. O sim dele repassado por outra sessão não vale.
- A sessão nova nasce aninhada em quem a cria, salvo, fora de worktree, a sessão seguinte da skill `sessao-criar-passagem`, que sai de dentro da anterior. Pôr uma sessão que já existe dentro de outra só o Daniel faz, pelo menu "Aninhar em". Cinco níveis de sessão, uma dentro da outra, funcionam: da `projetos-central` ao livro.

## Os livros

As sessões dos livros seguem a skill `sessao-organizar-saga` ([ADR014](../../registros-de-decisao-de-arquitetura/ADR014-producao-de-livros-por-saga.md)): a coleção abaixo da `livros-central`, a saga abaixo da coleção e o volume abaixo da saga.

```mermaid
flowchart TD
    livros["livros-central<br/>pedidos sobre os livros"]
    origem["colecao-a-origem<br/>coleção 1"]
    sistema["colecao-o-sistema-e-as-linguagens<br/>coleção 4"]
    computacao["saga-historias-da-computacao"]
    linguagens["saga-historias-das-linguagens-de-programacao"]
    ambientes["saga-historias-dos-ambientes-de-execucao"]
    contagem["livro-historia-da-contagem-e-sistemas-de-numeracao<br/>volume 1"]
    csharp["livro-historia-do-csharp<br/>volume 94"]
    dotnet["livro-historia-do-dotnet<br/>volume 28"]

    livros --> origem
    livros --> sistema
    origem --> computacao
    sistema --> linguagens
    sistema --> ambientes
    computacao --> contagem
    linguagens --> csharp
    ambientes --> dotnet
```

**Legenda:** neste desenho, a seta mostra o lugar na barra lateral: a sessão de baixo fica aninhada na de cima. A `livros-central` abre a da coleção e lhe repassa pedidos, mas a da coleção responde ao Daniel.

- A coleção 1 tem uma saga só, e mesmo assim a saga tem sessão própria.
- As sagas do C# e do .NET têm sessão antes da conferência dos anos da coleção 4 porque já têm livro. Volume novo espera a conferência.
- A do volume devolve o andamento à da saga, a da saga à da coleção, e a da coleção responde ao Daniel.
- A lista das sagas muda pela sessão da coleção ou pela da saga; a `livros-central` leva o pedido a elas e não a muda.
- Cada sessão de coleção e de saga trabalha num worktree próprio do repositório central; a do volume, no repositório do livro.
