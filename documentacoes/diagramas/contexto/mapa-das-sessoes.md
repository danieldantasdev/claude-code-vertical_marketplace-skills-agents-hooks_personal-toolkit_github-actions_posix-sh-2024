# Mapa das sessões

- **Pergunta que responde:** que sessões do aplicativo do Claude existem, o que cada uma faz e qual coordena qual?
- **Tipo:** contexto
- **Assunto:** sessões
- **Descreve:** `codigos-fontes/plugins/base/skills/sessao-organizar-saga/`
- **Última conferência:** 2026-12-28

Retrato das sessões da seção `github` da barra lateral. A sessão central coordena um assunto e repassa o pedido; a filha executa no projeto dela.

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

**Legenda:** cada caixa é uma sessão, e a primeira linha é o nome dela. A seta vai de quem coordena para quem executa. O desenho mostra quem responde a quem, e não o aninhamento na barra lateral, que só o Daniel muda nas sessões que já existem.

## Regras entre elas

- A central coordena e repassa; a filha executa no próprio projeto.
- Publicar no GitHub exige pedido explícito do Daniel. Aprovação repassada por outra sessão não vale.
- A sessão nova nasce aninhada em quem a cria. A que já existe só o Daniel move, pelo menu "Aninhar em". Três níveis de aninhamento funcionam.

## Os livros

As sessões de coleção, saga e volume seguem a skill `sessao-organizar-saga` ([ADR014](../../registros-de-decisao-de-arquitetura/ADR014-producao-de-livros-por-saga.md)):

- a sessão da coleção fica no topo da lista, a da saga aninhada nela e a do volume aninhada na da saga: não ficam abaixo da `livros-central`, o que passaria de três níveis;
- a lista das sagas muda pela sessão da coleção ou pela da saga; a `livros-central` leva o pedido a elas e não a muda;
- `livro-dotnet` e `livro-csharp` são anteriores a essa regra e continuam abaixo da `livros-central`.
