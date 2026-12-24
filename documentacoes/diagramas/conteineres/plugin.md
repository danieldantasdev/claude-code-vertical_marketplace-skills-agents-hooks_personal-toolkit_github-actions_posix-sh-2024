# Plugin base por dentro

- **Pergunta que responde:** que peças formam o plugin `base` e como o Claude Code as usa?
- **Tipo:** contêineres
- **Assunto:** plugin
- **Descreve:** `codigos-fontes/plugins/base/skills/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/plugins/base/hooks/`, `codigos-fontes/plugins/base/bin/`, `codigos-fontes/plugins/base/loop/`
- **Última conferência:** 2026-12-24

```mermaid
---
config:
  c4:
    c4ShapeMargin: 100
    diagramMarginX: 40
    wrap: true
---
C4Container
    title Plugin base por dentro

    Container_Boundary(plugin, "Plugin base") {
        System_Ext(claude, "Claude Code", "Carrega o plugin e segue o que ele manda")
        Container(hooks, "Hooks", "sh", "Bloqueiam co-autoria, rodapé de IA, no-verify, token e push na main; ativam os githooks")
        Container(skills, "Skills", "SKILL.md", "Instruções por tipo de trabalho: tarefa, branch, commit, PR, merge, spec, diagramas")
        Container(agentes, "Agentes", "agents/*.md", "implementador, diagnosticador-de-repositorio e os dois revisores; previstos: pesquisador-de-fontes, verificador-de-fatos, verificador-de-matematica e revisor-do-livro-inteiro")
        Container(comandos, "Comandos", "sh em bin/", "Campos de issue, Project, versão, changelog, atualização do plugin na máquina, contagem de usos e o loop; falam com o GitHub pelo gh (o plugin-atualizar, com o claude)")
        Container(loop, "Loop autônomo", "Docker e sh", "Faz uma tarefa autônoma por volta, num container, e entrega um PR em rascunho")
    }

    Rel_R(claude, hooks, "Roda antes de cada comando")
    Rel_D(claude, skills, "Segue")
    Rel_R(skills, agentes, "Oferecem agentes")
    Rel_D(skills, comandos, "Chamam")
    Rel_R(comandos, loop, "tarefas-executar")

    UpdateLayoutConfig($c4ShapeInRow="2", $c4BoundaryInRow="1")
```

**Legenda:** padrão do C4 nível 2: o retângulo é uma parte do plugin e o cinza é o Claude Code, de fora. Toda seta é horizontal ou vertical, porque o Mermaid curva as diagonais; por isso ficam só as relações principais. Cada agente tem contexto próprio. "Previstos" são os agentes que ainda não existem (tarefas #241, #242, #252 e #254); as skills previstas, `sessao-organizar-saga` (#239), `livro-planejar-volume` (#244) e `livro-escrever-matematica` (#251), estão em [produção de livros por dentro](producao-de-livros.md). Fora do desenho: os modelos de repositório (`modelos/`), que são dados e não executam, e o diagrama dos testes dos livros, em `testes-de-livro.md`.
