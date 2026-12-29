# Sessões do aplicativo

- **Pergunta que responde:** que sessões do aplicativo do Claude existem, o que cada uma faz e qual coordena qual?
- **Tipo:** contexto
- **Assunto:** sessões
- **Descreve:** `codigos-fontes/plugins/base/skills/sessao-organizar-saga/`, `codigos-fontes/plugins/base/skills/sessao-criar-passagem/`, `documentacoes/registros-de-decisao-de-arquitetura/ADR014-producao-de-livros-por-saga.md`
- **Última conferência:** 2026-12-28

Retrato das sessões da seção `github` da barra lateral. A sessão central coordena um assunto e repassa o pedido à sessão que o executa, no projeto dela. Nenhuma conferência percebe uma sessão aberta, renomeada ou arquivada: quem muda as sessões atualiza este arquivo. O primeiro desenho mostra as três centrais do topo; os outros dois continuam a `open-source-central` e a `projetos-central`.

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
    dotnet["livro-dotnet"]
    csharp["livro-csharp"]

    projetos --> ferramentas
    projetos --> widgets
    projetos --> jogos
    projetos --> livros
    ferramentas --> plugin
    widgets --> github
    livros --> dotnet
    livros --> csharp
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
| `livro-dotnet` | O livro do .NET | `livros-central` |
| `livro-csharp` | O livro do C# | `livros-central` |

## Regras entre elas

- A central coordena e repassa; quem executa é a sessão do projeto.
- Publicar no GitHub, abrir sessão e abrir volume exigem pedido explícito do Daniel. O sim dele repassado por outra sessão não vale.
- A sessão nova nasce aninhada em quem a cria, salvo a da coleção, que vai para o topo da lista. Pôr uma sessão que já existe dentro de outra só o Daniel faz, pelo menu "Aninhar em". Três níveis de aninhamento funcionam.

## Os livros

As sessões de coleção, saga e volume seguem a skill `sessao-organizar-saga` ([ADR014](../../registros-de-decisao-de-arquitetura/ADR014-producao-de-livros-por-saga.md)):

- a sessão da coleção fica no topo da lista, a da saga aninhada nela e a do volume aninhada na da saga; na coleção de uma saga só, a do volume fica aninhada na da coleção;
- a do volume devolve o andamento à da saga, a da saga à da coleção, e a da coleção responde ao Daniel, e não à `livros-central`;
- a lista das sagas muda pela sessão da coleção ou pela da saga; a `livros-central` leva o pedido a elas e não a muda;
- `livro-dotnet` e `livro-csharp` são anteriores a essa regra e continuam abaixo da `livros-central`.
