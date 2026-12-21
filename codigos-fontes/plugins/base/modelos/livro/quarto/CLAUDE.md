# {{NOME}}

{{DESCRICAO}}

GitHub Project: {{PROJETO}} (Project próprio deste repositório; os comandos do plugin o encontram sozinhos pelo vínculo com o repositório)

As convenções de tarefa, branch, commit e PR vêm do plugin `base@{{MARKETPLACE_NOME}}` (skills `github-criar-tarefa`, `git-criar-branch`, `git-criar-commit` e `github-criar-pr`). Este arquivo guarda só o que é específico deste repositório.

As regras de texto ficam no [PADROES.md](PADROES.md) e os termos do projeto no [glossário](documentacoes/glossario.md). Ler os dois antes de mudar algo.

## Comandos

Dentro de `codigos-fontes/`, com o Quarto instalado (e, para o PDF, uma instalação de LaTeX, como `quarto install tinytex`):

```sh
quarto render --to epub    # EPUB em _book/
quarto render --to pdf     # PDF em _book/
quarto preview             # pré-visualiza com recarga automática
```

## Onde cada coisa roda

- **Build em cada PR:** `.github/workflows/livro.yml`, job `construir` (chama o `modelo-livro-quarto.yml` do central; as opções estão no cabeçalho dele).
- **Testes em cada PR:** `.github/workflows/livro.yml`, job `testes` (chama o `modelo-testes-livro.yml`; as regras 01 a 08 estão em `codigos-fontes/testes-de-livro/` do repositório central).
- **Publicação depois do merge:** `.github/workflows/publicar.yml` (tag, release e os dois arquivos, EPUB e PDF).
- **Links do `referencias.bib`:** `.github/workflows/verificar-links.yml`, toda segunda-feira (`verificar-links.sh` do central).
- **EPUB com a capa dentro, só para ler:** entrada `capa-do-epub` do `modelo-livro-quarto.yml` (`gerar-epub-com-capa.sh` do central). O EPUB que vai à KDP é o que não tem a capa.
- **Diagramas:** `documentacoes/diagramas/` (índice no README da pasta; a regra 8 do central confere o índice e a data).
