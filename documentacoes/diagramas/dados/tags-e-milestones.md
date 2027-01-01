# Tags, milestones e versões

- **Pergunta que responde:** como a milestone, a seção do CHANGELOG, a tag `vX.Y.Z`, o release e a tag `v2` se relacionam?
- **Tipo:** dados
- **Assunto:** publicação
- **Descreve:** `CHANGELOG.md`, `codigos-fontes/plugins/base/bin/versao-publicar`, `codigos-fontes/plugins/base/bin/changelog-versao`, `codigos-fontes/workflows/conferir-versao-do-plugin.sh`
- **Última conferência:** 2027-01-01

```mermaid
erDiagram
    MILESTONE ||--o{ TAREFA : agrupa
    MILESTONE ||--|| VERSAO : "vira"
    VERSAO ||--|| TAG : "recebe"
    TAG ||--|| RELEASE : "gera"
    TAG_PRINCIPAL }o--|| TAG : "aponta para a última"

    MILESTONE {
        string titulo "vX.Y.Z · Tema"
        date entrega
    }
    VERSAO {
        string secao "no CHANGELOG, fechada com a data"
        string plugin "o mesmo número, no plugin.json e no marketplace.json"
    }
    TAG {
        string nome "vX.Y.Z, anotada e imutável"
    }
    TAG_PRINCIPAL {
        string nome "v2, movida a cada versão 2.x"
    }
    RELEASE {
        string notas "da seção da versão"
    }
```

**Legenda:** uma milestone `vX.Y.Z · Tema` agrupa as tarefas e, quando a última fecha, vira a seção fechada do CHANGELOG, que recebe a tag e gera o release; no fim, o `versao-publicar` fecha a milestone. A milestone de uma coleção de livros que espera a vez, `Coleção N · Nome`, só ganha o número da versão quando a coleção começa. No repositório que publica um plugin, o número dele é o da última versão fechada; no central, o CI confere. A tag principal (`v2`) é a que os livros chamam e a única que se move. Nos livros, o release também leva o EPUB e o PDF. Fica de fora o repositório de cada livro, que tem as próprias milestones e tags, sem tag principal.
