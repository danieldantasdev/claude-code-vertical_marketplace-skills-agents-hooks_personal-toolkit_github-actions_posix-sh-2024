# ADR001: adota o kit do repositório central

- **Situação:** Aceito
- **Data:** {{DATA}}
- **Tarefa:** a tarefa inicial do repositório

## Contexto

Este repositório nasceu da skill `github-criar-repositorio`, do plugin `base`, que traz regras, modelos de repositório e workflows que não foram decididos aqui. Sem este registro, quem lê o projeto não sabe de onde vêm essas decisões.

## Opções consideradas

1. **Copiar as regras e os workflows para cada projeto:** o projeto fica independente, mas cada cópia envelhece sozinha.
2. **Adotar o kit e apontar para as decisões dele:** o projeto herda as correções do repositório central e só registra o que for próprio dele.

## Decisão

Adotar o kit do [repositório central](https://github.com/{{MARKETPLACE_REPO}}) e as decisões abaixo, que valem até um ADR deste projeto dizer o contrário.

| ADR do repositório central | O que vale aqui |
| --- | --- |
| [ADR005](https://github.com/{{MARKETPLACE_REPO}}/blob/main/documentacoes/registros-de-decisao-de-arquitetura/ADR005-licenca-agpl.md) | Licença: AGPL-3.0 em código público; "todos os direitos reservados" em livro e em repositório privado |
| [ADR008](https://github.com/{{MARKETPLACE_REPO}}/blob/main/documentacoes/registros-de-decisao-de-arquitetura/ADR008-workflows-chamam-o-repositorio-central.md) | Os workflows só chamam os do repositório central pela tag `v2`, sem `runs-on` nem `steps` copiados |
| [ADR010](https://github.com/{{MARKETPLACE_REPO}}/blob/main/documentacoes/registros-de-decisao-de-arquitetura/ADR010-publicacao-automatica.md) | Depois do merge, o workflow `publicar` cria a tag e o release a partir do `CHANGELOG.md` |
| [ADR012](https://github.com/{{MARKETPLACE_REPO}}/blob/main/documentacoes/registros-de-decisao-de-arquitetura/ADR012-diagramas-de-arquitetura-em-mermaid.md) | Diagramas em Mermaid, em `documentacoes/diagramas/`, com a data da última conferência |

## Consequências

- Os workflows e as regras seguem o repositório central sem cópia.
- Mudar uma dessas decisões aqui exige um ADR novo deste projeto, que substitui só a linha da tabela acima; este continua como o registro de onde vêm as decisões herdadas.
- **Este ADR é o registro do kit.** Os ADRs do projeto (a stack, o formato, o que o projeto decide por conta própria) são escritos a partir do ADR002.
