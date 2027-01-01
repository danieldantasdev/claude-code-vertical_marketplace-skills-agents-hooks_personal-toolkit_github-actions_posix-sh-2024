# Testes dos livros no repositório central

- **Pergunta que responde:** como o CI de um livro roda os três tipos de teste que vivem no repositório central?
- **Tipo:** contêineres
- **Assunto:** testes
- **Descreve:** `.github/workflows/modelo-testes-livro.yml`, `codigos-fontes/testes-de-livro/`
- **Última conferência:** 2027-01-01

```mermaid
---
config:
  c4:
    c4ShapeMargin: 100
    diagramMarginX: 40
    wrap: true
---
C4Container
    title Testes dos livros

    Container_Boundary(testes, "Testes dos livros") {
        Container(modelo, "Modelo de testes", "modelo-testes-livro.yml", "Três jobs: unitários, integração e arquitetura, e dois opcionais, de conferências de texto e de diagramas; baixa o central na tag v2")
        Container(livro, "Livro", "livro.yml", "O CI do livro chama o modelo")
        Container(executores, "Executores", "sh", "executar-unitarios, executar-integracoes, executar-arquitetura, executar-todos e executar-conferencias")
        Container(regras, "Regras de arquitetura", "sh", "regra-01 a regra-10: raiz, chaves, capítulos e partes, exemplos, independência, figuras, marcas de processo, diagramas, cópia do gerar-capa e página do autor")
        Container(conferencias, "Conferências de texto", "sh", "conferir/conferir-*.sh e executar-conferencias.sh: termos, aspas, versões, glossário, fontes, citações, siglas, apêndices, referências cruzadas, status e avisos ao leitor (só avisa); só com a entrada conferencias preenchida")
        Container(testeslivro, "Testes do livro", "xUnit e sh", "Os testar*.sh de testes/unitarios e os projetos de testes/integracoes do próprio livro")
    }

    Rel_L(livro, modelo, "Chama na tag v2")
    Rel_D(modelo, executores, "Roda")
    Rel_R(executores, regras, "Arquitetura roda todo regra-*.sh")
    Rel_D(executores, testeslivro, "Unitários e integração")
    Rel_R(executores, conferencias, "Roda todo conferir-*.sh na raiz do livro")

    UpdateLayoutConfig($c4ShapeInRow="2", $c4BoundaryInRow="1")
```

**Legenda:** padrão do C4 nível 2. Toda seta é horizontal ou vertical, porque o Mermaid curva as diagonais. A regra 7 só roda com `REGRAS_OPCIONAIS=1` e a regra 9, com a entrada `regra-capa` (`REGRA_CAPA=1`); a regra 10 roda sempre, mas só avisa. As conferências de texto e a dos diagramas (entrada `diagramas`, que renderiza os blocos Mermaid do livro com o `mmdc`) não são um quarto tipo de teste: o `executar-conferencias.sh` só roda com a entrada `conferencias` preenchida e, diferente dos três tipos, não avisa e passa, porque o livro sem os arquivos que elas leem reprova. Na máquina local, o `executar-todos.sh` faz o mesmo caminho do CI. Fica de fora a ordem das chamadas, que está em `sequencias/livro-chama-o-modelo-de-testes.md` (tarefa seguinte da spec).
