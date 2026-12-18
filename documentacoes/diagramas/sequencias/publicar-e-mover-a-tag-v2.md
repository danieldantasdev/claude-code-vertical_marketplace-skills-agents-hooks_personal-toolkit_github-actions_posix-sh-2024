# Publicar a versão e mover a tag v2

- **Pergunta que responde:** o que acontece depois do merge que fecha uma versão do central?
- **Tipo:** sequência
- **Assunto:** publicação
- **Descreve:** `.github/workflows/publicar.yml`, `.github/workflows/modelo-publicar.yml`, `codigos-fontes/plugins/base/bin/versao-publicar`
- **Última conferência:** 2026-12-18

```mermaid
sequenceDiagram
    actor D as Daniel
    participant G as GitHub
    participant W as Workflow publicar
    participant V as versao-publicar

    D->>G: Mescla o PR que fecha a versão
    G->>W: Push na main
    W->>W: Baixa o repositório com o histórico e o comando do próprio commit
    W->>V: Roda com mover a tag principal e fechar a milestone
    V->>V: Lê a última versão fechada no CHANGELOG
    alt a tag da versão já existe
        V-->>W: Nada a publicar
    else versão nova
        V->>G: Cria a tag anotada vX.Y.Z
        V->>G: Cria o release com as notas da versão
        V->>G: Move a tag v2 para a nova versão
        V->>G: Fecha a milestone da versão
        V-->>W: Publicou, com versão e tag
    end
```

**Legenda:** a tag `v2` é a única que muda depois de enviada; as tags `vX.Y.Z` nunca mudam. Os livros usam o mesmo `modelo-publicar.yml` sem mover a tag, e depois anexam o EPUB e o PDF ao release. Uma versão só é publicada quando o CHANGELOG tem uma seção fechada sem tag.
