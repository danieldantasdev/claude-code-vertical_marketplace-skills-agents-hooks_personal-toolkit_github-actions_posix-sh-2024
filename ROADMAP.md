# Roadmap

O planejamento vivo fica no GitHub Project deste repositório (visualizações Tabela, Quadro e Linha do tempo) e nas milestones. Este arquivo resume a direção geral.

## Agora

- Nenhuma versão em andamento: a v2.35.2 · Regras da retrospectiva da v2.35.1 passou a exigir o ensaio antes do merge de skill que muda repositório, depois da v2.35.1 · Adoção sem proteção falsa fez a adoção apontar o CI para o código e não afirmar o que não aplicou, depois da v2.35.0 · Diagnóstico de repositório antigo criou o agente `diagnosticador-de-repositorio`, depois da v2.34.1 · Teste do ajuste do EPUB independente da pasta, que corrigiu o teste que dependia da pasta atual, depois da v2.34.0 · Adoção de repositório existente, que criou a skill `github-adotar-repositorio`, depois da v2.33.0 · Fluxo de ponta a ponta nos diagramas, que desenhou os caminhos do plugin, em repositório novo e existente, depois da v2.32.0 · Partes no índice do EPUB, que fez o `ajustar-epub.sh` agrupar os capítulos por parte, depois da v2.31.0 · Regras da retrospectiva da v2.30.0, que pede, na conferência ou no filtro novo, o caso que não pode pegar, depois da v2.30.0 · Referências sem palavra repetida, que fez o `conferir-citacoes.sh` acusar a palavra repetida antes de referência cruzada, depois da v2.29.0 · Diagramas conferidos nos livros, que deu ao modelo de testes de livro a entrada `diagramas`, que renderiza com o `mmdc` os diagramas do livro, depois da v2.28.0 · Diagramas conferidos no CI, que fez o CI do central renderizá-los, e da v2.27.0 · Regras da retrospectiva da v2.26.0, que mandou provar o teste de correção contra o código antigo e numerar a milestone nova a partir da última tag, depois da v2.26.0 · Regra da capa no CI dos livros, que deu ao `modelo-testes-livro.yml` a entrada `regra-capa`, depois da v2.25.1 · Capa de dentro da pasta, que corrigiu o `gerar-capa.sh` rodado de dentro da pasta da capa, depois da v2.25.0 · Busca do termo antigo nos textos, que mandou, na skill `github-criar-pr` e no `PADROES.md`, buscar o termo antigo nos textos quando um nome, um gatilho, uma regra ou uma lista muda, depois da v2.24.0 · Capa gerada no central, que deu ao `gerar-capa.sh` a fonte única no central e fez o script de estrutura acusar o `(definir` esquecido no ROADMAP, depois da v2.23.0 · Regras da retrospectiva da v2.22.0, que pôs na skill `github-criar-pr`, no `PADROES.md` e na regra 32 a lista de workflows do modelo e a promessa de tarefa futura, depois da v2.22.0 · CI do projeto novo, que pôs no projeto novo o workflow `estrutura`, que avisa o `(preencher` esquecido, a raiz fora do padrão e o índice de diagramas sem data, depois da v2.21.0 · Modelo do livro pronto de fábrica, que fez o modelo `livro/quarto` nascer com as conferências de texto, a capa do EPUB comentada, o `ajustar-epub`, o `publicacao-kdp.md` e quatro diagramas, e registrou no ADR013 que o `gerar-capa.sh` terá a fonte única no central, depois da v2.20.1 · Regras de teste, termos e ajustes de skills, que pôs no `PADROES.md` as regras da retrospectiva da v2.20.0, a nota da `v2` no ADR008 e o passo "Testes em dia" na `github-criar-pr`, depois da v2.20.0 · Modelo com diagramas, lista do que mudar e ajustes do widget.

## Próximo

- Os livros da saga adotarem o modelo de testes dos livros (tarefas dos volumes 1 e 2).
- Os dois livros desenharem os próprios diagramas (milestones v1.2.0 · Diagramas, depois da v1.1.0 · Publicação).
- Os dois livros adotarem o verificador de links (uma tarefa em cada, depois da v1.1.0 · Publicação).
- Usar o kit no primeiro repositório de livro (modelo `livro/quarto`) e ajustar o que faltar.
- Os dois livros trocarem a cópia do `gerar-capa.sh` pela do central (ADR013) e ligarem a regra 9 (`regra-capa: true`, entrada do `modelo-testes-livro.yml`, que só chega aos livros quando a `v2` for movida para a versão que a traz).

## Depois


## Fora do escopo

- Publicar o plugin no diretório de plugins do claude.ai: o kit é pessoal, mesmo com o repositório público.
