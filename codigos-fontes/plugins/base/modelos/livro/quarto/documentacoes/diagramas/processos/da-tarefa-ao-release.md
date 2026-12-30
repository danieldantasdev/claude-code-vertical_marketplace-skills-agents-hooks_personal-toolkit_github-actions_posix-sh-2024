# Da tarefa ao release do livro

- **Pergunta que responde:** o que o livro acrescenta ao processo do repositório central, do PR ao release com o EPUB e o PDF?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `.github/workflows/livro.yml`, `.github/workflows/changelog.yml`, `.github/workflows/estrutura.yml`, `.github/workflows/publicar.yml`
- **Última conferência:** 2026-12-29

Os passos da ideia até o commit são os do [diagrama do repositório central](https://github.com/{{MARKETPLACE_REPO}}/blob/main/documentacoes/diagramas/processos/da-tarefa-ao-release.md); o planejamento do livro, da spec às tarefas de capítulo, está em [do tema às tarefas do livro](https://github.com/{{MARKETPLACE_REPO}}/blob/main/documentacoes/diagramas/processos/do-tema-as-tarefas-do-livro.md). Este desenho começa no pull request e mostra só o que o livro acrescenta: o CI do livro e a publicação do EPUB e do PDF.

```mermaid
flowchart TD
    inicio(["Branch com a mudança<br/>passos do repositório central"]) --> pr["Pull request com Closes<br/>github-criar-pr"]
    pr --> ci["CI do livro, em paralelo<br/>construir, testes, changelog e estrutura"]
    ci --> passa{"CI passa?"}
    passa -->|não| corrige["Corrige na branch"]
    corrige --> ci
    passa -->|sim| conferencia{{"Daniel confere e pede o merge"}}
    conferencia --> ultima{"Última tarefa<br/>da milestone?"}
    ultima -->|sim| versao["Versão fechada no CHANGELOG<br/>na branch, antes do merge"]
    versao --> merge["Merge e limpeza<br/>github-mesclar-pr"]
    ultima -->|não| merge
    merge --> publicar{"Job publicar:<br/>há versão fechada sem tag?"}
    publicar -->|não| fim(["Tarefa concluída"])
    publicar -->|sim| release["Tag, release e milestone fechada"]
    release --> construir["Job construir:<br/>gera o EPUB e o PDF"]
    construir --> anexa["EPUB e PDF anexados ao release"]
    anexa --> fim

    classDef humano stroke-dasharray: 5 5
    class conferencia humano
```

**Legenda:** losango é decisão e o hexágono tracejado é o ponto em que só o Daniel decide: nenhum merge acontece sem o pedido dele. O "CI do livro" são os três workflows que rodam em todo PR: o `livro.yml`, com os jobs `construir` e `testes`, o `changelog.yml` e o `estrutura.yml`, que por padrão só avisa. O `verificar-links.yml` fica de fora porque roda toda segunda-feira e nunca em PR. O que acontece depois do merge está em [publicar depois do merge](../sequencias/publicar-depois-do-merge.md).
