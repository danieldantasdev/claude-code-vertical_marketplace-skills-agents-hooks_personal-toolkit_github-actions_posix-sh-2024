# ADR012: diagramas de arquitetura em Mermaid, por tipo, em documentacoes/diagramas

- **Situação:** Aceito
- **Data:** 2026-12-18
- **Tarefa:** #76 (spec #75)

## Contexto

Nenhum repositório da saga tem diagramas de arquitetura. O processo (CI, testes, publicação, o papel do repositório central) existe só em texto, e o Daniel quer vê-lo desenhado, em muitos diagramas, mantidos junto do código. Os livros já têm figuras no miolo, com estilo próprio (ADR002 do volume 2): SVG desenhado à mão, PNG, legenda com fonte e `fig-alt`. Elas vão para o EPUB e não se confundem com a documentação do projeto.

## Opções consideradas

1. **Mermaid em arquivos `.md`:** o GitHub renderiza sem nada instalado, o diff do PR mostra o que mudou e cobre fluxo, sequência, estados, entidade-relacionamento, linha do tempo e C4 (contexto e contêineres). O C4 do Mermaid é limitado no posicionamento dos blocos.
2. **PlantUML:** cobre UML inteira e tem a biblioteca C4 mais madura, mas o GitHub não o renderiza sozinho; exige um servidor ou um passo de build que guarda a imagem no repositório.
3. **draw.io ou Archi (ArchiMate):** cobrem qualquer tipo, inclusive os que o Mermaid não faz, mas os arquivos não são texto, não renderizam no GitHub e o diff do PR não mostra a mudança.
4. **Renderizador externo (Kroki) ou skill de terceiros:** um serviço público receberia o texto dos diagramas, e as skills não conhecem as regras e os termos do projeto.

## Decisão

Mermaid, em blocos `mermaid` dentro de arquivos `.md` em `documentacoes/diagramas/`, só para documentar o projeto; as figuras do miolo dos livros seguem o ADR002. Pasta por tipo (`contexto/`, `conteineres/`, `processos/`, `sequencias/`, `estados/`, `dados/`, `linhas-do-tempo/`), criada só quando há o primeiro diagrama, um arquivo por diagrama e um `README.md` de índice por assunto. Cada arquivo traz o título, a pergunta que o diagrama responde, o bloco Mermaid, a legenda e a linha "Última conferência: AAAA-MM-DD". A skill `documentacao-criar-diagramas`, do plugin `base`, cria e atualiza os diagramas.

A manutenção tem três camadas: o item "Diagramas conferidos" na lista "Documentação" do PR, que parte da lista do comando `diagramas-listar`, a data em cada arquivo e a regra 8 de arquitetura (`testes-de-livro/`), que confere que todo diagrama está no índice e tem a data. Nenhuma delas confere se o desenho está certo; isso continua sendo leitura humana.

## Consequências

- Os diagramas têm diff e revisão como código, e renderizam onde o Daniel já trabalha.
- O C4 sai mais simples do que no PlantUML; se ficar ruim, o diagrama é desenhado como `flowchart` com as convenções do C4.
- ArchiMate, BPMN e os níveis 3 e 4 do C4 ficam fora; um tipo novo entra criando a pasta e atualizando a skill e este registro.
- Nada garante que um bloco `mermaid` renderiza: o GitHub mostra o erro na página, mas o CI não o pega. Validar a sintaxe com a CLI do Mermaid ficou como pergunta aberta da spec; a tarefa #211 a respondeu: o CI do repositório central renderiza os diagramas com o `mmdc` (`conferir-diagramas.sh`).
- O modelo de livro, as skills `github-criar-pr` e `github-mesclar-pr` e o `PADROES.md` dos livros passam a levar a regra e o item do PR (tarefas da spec #75).
