# O livro chama o modelo de testes

- **Pergunta que responde:** em que ordem o CI de um livro baixa o central e roda os três tipos de teste?
- **Tipo:** sequência
- **Assunto:** testes
- **Descreve:** `.github/workflows/modelo-testes-livro.yml`, `codigos-fontes/testes-de-livro/`
- **Última conferência:** 2027-01-01

```mermaid
sequenceDiagram
    participant L as livro.yml do livro
    participant M as modelo-testes-livro.yml
    participant C as Repositório central
    participant E as Executores

    L->>M: Chama o job testes na tag v2
    par job unitarios
        M->>L: Baixa o livro
        M->>C: Baixa o central na versão pedida
        M->>E: executar-unitarios.sh
    and job integracao
        M->>L: Baixa o livro
        M->>C: Baixa o central na versão pedida
        M->>E: Instala o SDK do .NET e roda executar-integracoes.sh
    and job arquitetura
        M->>L: Baixa o livro
        M->>C: Baixa o central na versão pedida
        M->>E: executar-arquitetura.sh com as regras 1 a 10
    and job conferencias, só com conferencias preenchida
        M->>L: Baixa o livro
        M->>C: Baixa o central na versão pedida
        M->>E: executar-conferencias.sh, cada conferir-*.sh na raiz do livro
    and job diagramas, só com diagramas ligado
        M->>L: Baixa o livro
        M->>C: Baixa o central na versão pedida
        M->>E: Instala o mmdc e roda conferir-diagramas.sh
    end
    E-->>M: Aprova ou reprova cada tipo
    M-->>L: Resultado do job testes
```

**Legenda:** o job de arquitetura roda a regra 7 só com a entrada `regras-opcionais` e a regra 9 só com a entrada `regra-capa`, e a regra 10 só avisa; os três jobs de teste rodam em paralelo, e dois opcionais entram com eles: `conferencias`, só com a entrada `conferencias` preenchida (o livro que o liga e não tem os arquivos que as conferências leem reprova, sem avisar e passar; a conferência `avisos` só avisa), e `diagramas`, só com a entrada `diagramas: true` (renderiza com o `mmdc` os diagramas Mermaid do livro e reprova o que o Mermaid não aceita); e cada um baixa o livro e o central de novo, porque um workflow reutilizável só enxerga o repositório que o chamou. Os executores vivem em `codigos-fontes/testes-de-livro/` do central; "versão pedida" é o `versao-do-central`, `v2` por padrão. A regra 7 só roda com as regras opcionais ligadas. Um livro sem testes próprios avisa e passa nos dois primeiros tipos.
