# Roadmap

O planejamento vivo fica no GitHub Project deste repositório (visualizações Tabela, Quadro e Linha do tempo) e nas milestones. Este arquivo resume a direção geral.

## Agora

- v2.1.0 · Publicação automática: depois do merge, o workflow `publicar` cria a tag, o release e fecha a milestone, aqui e em todo repositório gerado; no livro, anexa o EPUB e o PDF (ADR010).
- v2.0.0 · Modelos separados: os modelos de repositório ficam em `codigos-fontes/plugins/base/modelos/`, por categoria e tecnologia (`backend/dotnet`, `frontend/node`, `livro/quarto`), e os workflows reutilizáveis ganham o prefixo `modelo-` e a tag `v2` (ADR009).

## Próximo

- Usar o kit no primeiro repositório de livro (modelo `livro/quarto`) e ajustar o que faltar.
- Repositórios `backend/*` e `frontend/*` gerados já com um CI que chame o `modelo-ci-*.yml`, e rótulos de área próprios para os repositórios de livro (sem `área: código` e `área: ci`).

## Depois


## Fora do escopo

- Publicar o plugin no diretório de plugins do claude.ai: o kit é pessoal, mesmo com o repositório público.
