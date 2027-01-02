---
name: documentacao-criar-diagramas
description: Cria, atualiza e confere os diagramas de arquitetura do repositório (Mermaid, em documentacoes/diagramas/, por tipo), com o índice e a data da última conferência. Use quando o usuário pedir um diagrama do projeto (contexto, contêineres, processo, sequência, estados, dados ou linha do tempo), quando uma mudança alterar a arquitetura ou o processo que um diagrama mostra, ou antes de abrir um PR para conferir quais diagramas o diff toca, salvo no PR só de conteúdo de livro, em que a skill github-criar-pr os confere sem esta.
---

# Criar diagramas de arquitetura

Os diagramas documentam o **projeto** (CI, testes, publicação, o papel de cada repositório), em Mermaid, dentro de `documentacoes/diagramas/`. As figuras do miolo de um livro não são diagramas de arquitetura: seguem a seção "Estilo das figuras" do `PADROES.md` do livro (ou o registro de decisão dele, nos livros mais antigos) e ficam fora desta skill. A decisão está no ADR012 do repositório central.

## Antes de desenhar

1. Ler a seção "Diagramas" do `PADROES.md`, o `documentacoes/glossario.md` (os rótulos usam os termos dele) e o `documentacoes/diagramas/README.md` (o diagrama pode já existir; atualizar vale mais do que duplicar).
2. Dizer a **pergunta que o diagrama responde**, em uma frase ("como o livro vira release?"). Sem pergunta clara, o diagrama não vale um arquivo.
3. Escolher o tipo e a pasta:

| Pergunta | Tipo | Pasta | Mermaid |
| --- | --- | --- | --- |
| Quem está ao redor? | Diagrama de contexto | `contexto/` | `C4Context` |
| O que tem por dentro? | Diagrama de contêineres | `conteineres/` | `C4Container` ou `flowchart` com `subgraph` |
| Quais são os passos e quem decide? | Diagrama de processo | `processos/` | `flowchart` (raias com `subgraph`) |
| Quem fala com quem, em que ordem? | Diagrama de sequência | `sequencias/` | `sequenceDiagram` |
| Que estados uma coisa percorre? | Diagrama de estados | `estados/` | `stateDiagram-v2` |
| Como os dados andam ou se relacionam? | Diagrama de dados | `dados/` | `flowchart` ou `erDiagram` |
| O que vem quando? | Linha do tempo | `linhas-do-tempo/` | `timeline` ou `gantt` |

Tipo fora da tabela (ArchiMate, BPMN, níveis 3 e 4 do C4): não criar; avisar o usuário e propor um registro de decisão.

## Criar o diagrama

1. **Nome do arquivo:** em português, minúsculas, sem acento, com hífen, dentro da pasta do tipo (`conteineres/da-fonte-ao-livro.md`). A pasta só nasce com o primeiro diagrama.
2. **Copiar o `modelo-de-diagrama.md`** desta skill e preencher: título, pergunta, tipo, assunto, o que ele descreve (os caminhos do repositório), a data de hoje em "Última conferência", o bloco Mermaid e a legenda.
3. **Desenhar:**
   - rótulos em português, com os termos do glossário; uma palavra para cada ideia;
   - no máximo uns 12 elementos por diagrama; passou disso, dividir em dois, com prosa ligando um ao outro;
   - sem cor decorativa: usar cor só para separar o que é de dentro do que é de fora, e dizer isso na legenda;
   - o C4 do Mermaid posiciona os blocos de forma limitada; se o `C4Context` ou o `C4Container` sair torto, desenhar como `flowchart` com `subgraph`, mantendo a convenção (pessoa, sistema, contêiner) na legenda.
4. **Registrar no índice** (`documentacoes/diagramas/README.md`): uma linha na tabela, com assunto, tipo, link, a pergunta e a data.
5. **Conferir a sintaxe.** O Mermaid recusa o que não entende, e o GitHub mostra o erro na página. Erros comuns: parênteses ou dois-pontos num rótulo sem aspas; `end` em minúsculas como nome de nó; seta ligando a um nó que não existe; `title` fora do bloco. No repositório central, o CI renderiza todo bloco com a CLI do Mermaid (`mmdc`, pelo `codigos-fontes/workflows/conferir-diagramas.sh`) e reprova o PR que traz um diagrama que ela não aceita; em outro projeto, rodar o `mmdc` sobre o bloco, se estiver instalado.
6. **Mostrar o desenho ao usuário, em imagem (skill `git-criar-commit`, "Imagem do diagrama"), e esperar a conferência.** A data de "Última conferência" é a de quando o usuário (ou um agente) releu o desenho contra o código e o achou certo, não a de quando o arquivo foi escrito.

## Atualizar e conferir

- **Antes de abrir um PR:** rodar `diagramas-listar --base "origin/<base>"`, comando do plugin que lista os diagramas que o diff muda e os que citam, na linha "Descreve:", um arquivo mudado ou uma pasta que o contém. Para cada um da lista, dizer se o desenho continua certo. Os que seguem certos ganham só a data nova, no arquivo e no índice; os que mudaram são redesenhados. O diagrama que o diff deixa errado e a lista não mostra entra nela, e a linha "Descreve:" dele ganha o caminho que faltou. O resultado vai para o item "Diagramas conferidos" do PR, com o nome de cada um. No PR só de conteúdo de livro, a skill `github-criar-pr` confere os da lista sem esta, que só entra para o desenho que muda ou deixa dúvida.
- **Conferir tudo:** reler cada diagrama contra o código e listar os que divergem. Não alterar sem pedido.
- Diagrama que deixou de fazer sentido: remover o arquivo e a linha do índice, no mesmo PR.

## Num livro

Os livros usam as mesmas pastas e o mesmo modelo, em `documentacoes/diagramas/`. O diagrama `processos/da-tarefa-ao-release.md` do livro aponta para o do repositório central, para o processo não ficar duplicado. As figuras do miolo continuam em `codigos-fontes/figuras/`.

## Regras

- Só Mermaid, em arquivo `.md`; nada de imagem sem o texto-fonte ao lado.
- Todo diagrama tem a pergunta que responde, a legenda e a "Última conferência"; todo diagrama está no índice (a regra 8 de arquitetura confere).
- Nunca enviar o texto de um diagrama a um serviço externo de renderização.
- Tudo em português.
