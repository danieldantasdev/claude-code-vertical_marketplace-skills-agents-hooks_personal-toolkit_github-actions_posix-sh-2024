# Adoção de um repositório existente

- **Pergunta que responde:** como um repositório que já existe recebe o padrão sem perder o que tem?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/github-adotar-repositorio/`, `codigos-fontes/plugins/base/skills/github-criar-repositorio/montar-kit.sh`, `codigos-fontes/plugins/base/agents/diagnosticador-de-repositorio.md`
- **Última conferência:** 2026-12-26

O caminho do repositório novo está em [do repositório vazio à primeira tarefa](do-repositorio-vazio-a-primeira-tarefa.md).

```mermaid
flowchart TD
    pedido{{"Daniel pede a adoção"}} --> tipo{{"Daniel confirma o tipo"}}
    tipo --> plano[["Plano, só leitura:<br/>pasta do projeto, arquivos,<br/>GitHub e risco de release"]]
    plano --> confirma{{"Daniel confirma o plano"}}
    confirma --> difere{{"Arquivo que difere:<br/>manter, juntar ou substituir"}}
    difere --> tarefa["Tarefa, milestone e branch"]
    tarefa --> copia["Cria o que falta e<br/>preenche o que dá para conferir"]
    copia --> pr["Pull request<br/>github-criar-pr"]
    pr -.->|skill oferece| diag["Agente diagnosticador-de-repositorio<br/>propõe tarefas de refatoração"]
    confirma --> github["Configurações do GitHub<br/>um sim para o conjunto"]
    pr -->|"depois do merge:<br/>checagens que passaram"| aparte
    github --> aparte{{"À parte: proteção da main<br/>e rótulos fora do padrão"}}

    classDef humano stroke-dasharray: 5 5
    class pedido,tipo,confirma,difere,aparte humano
```

**Legenda:** hexágono tracejado é o que o Daniel pede ou decide; barras laterais, o que os scripts leem sem mudar nada; seta pontilhada, o que só acontece se o Daniel aceitar. Os arquivos entram por PR; as configurações do GitHub valem na hora. A proteção da `main` pode ser ligada antes, mas só exige as checagens do CI depois do merge do PR em que elas passaram. Quando o merge com o `publicar.yml` criaria um release de uma versão já escrita no CHANGELOG, o workflow fica de fora, salvo pedido.
