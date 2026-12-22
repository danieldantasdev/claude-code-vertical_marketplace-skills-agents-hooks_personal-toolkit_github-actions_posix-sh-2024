# Visão geral do repositório central

- **Pergunta que responde:** quem e o que fica ao redor do repositório central?
- **Tipo:** contexto
- **Assunto:** visão geral
- **Descreve:** `README.md`, `.claude-plugin/`, `codigos-fontes/plugins/base/`, `.github/workflows/`
- **Última conferência:** 2026-12-22

```mermaid
---
config:
  c4:
    c4ShapeMargin: 100
    diagramMarginX: 40
    wrap: true
---
C4Context
    title Repositório central no seu contexto

    Enterprise_Boundary(ambiente, "danieldantasdev") {
        Person(daniel, "Daniel", "Autor e mantenedor")
        System(claude, "Claude Code", "Instala o plugin base, lê as skills e roda os hooks")
        System(central, "Repositório central", "Plugin base, workflows modelo e testes de livro")
        System(filhos, "Repositórios filhos", "Livros da saga e outros projetos; rodam o CI no GitHub")
        System_Ext(github, "GitHub", "Guarda os repositórios, o CI, as tarefas e os releases")
    }

    Rel_R(daniel, claude, "Conversa e aprova")
    Rel_D(claude, filhos, "Muda e abre PR")
    Rel_L(filhos, central, "Chamam os workflows")
    Rel_D(central, github, "Publica tags")

    UpdateLayoutConfig($c4ShapeInRow="2", $c4BoundaryInRow="1")
```

**Legenda:** padrão do C4 nível 1: pessoa, sistema do projeto e sistema externo (o GitHub, em cinza). A fronteira pontilhada é a conta `danieldantasdev`. Toda seta é horizontal ou vertical, porque o Mermaid curva as diagonais. Por isso o desenho mostra só a relação principal de cada par: o Claude Code instala o plugin do central e os filhos rodam o CI no GitHub, mas essas duas ligações ficam nas descrições das caixas e não em setas. Fica de fora a Amazon KDP, que só os livros usam; o que há dentro do central está em `conteineres/`.
