# {{NOME}}

{{DESCRICAO}}

GitHub Project: {{PROJETO}} (Project próprio deste repositório; os comandos do plugin o encontram sozinhos pelo vínculo com o repositório)

As convenções de tarefa, branch, commit e PR vêm do plugin `base@{{MARKETPLACE_NOME}}` (skills `github-criar-tarefa`, `git-criar-branch`, `git-criar-commit` e `github-criar-pr`). Este arquivo guarda só o que é específico deste repositório.

As regras de texto ficam no [PADROES.md](PADROES.md) e os termos do projeto no [glossário](documentacoes/glossario.md). Ler os dois antes de mudar algo.

## Especificação do livro

[documentacoes/especificacoes/especificacao-do-livro.md](documentacoes/especificacoes/especificacao-do-livro.md) diz o que o livro é: público, o que o leitor aprende, capítulos, fontes e nível de matemática. O autor a aprova antes do primeiro capítulo, e toda conversa nova a lê antes de escrever. O livro que já existia quando adotou o padrão não a recebe.

## Planejamento

| Arquivo | O que decide |
| --- | --- |
| [documentacoes/sumario.md](documentacoes/sumario.md) | As milestones, já com a divisão padrão das entregas por confirmar, o que cada uma entrega e até quando; os capítulos ficam na especificação, quando há |
| [documentacoes/plano-das-figuras.md](documentacoes/plano-das-figuras.md) | As figuras de cada capítulo, antes do desenho |
| [documentacoes/plano-de-lancamento.md](documentacoes/plano-de-lancamento.md) | O que fazer antes, no dia e depois da publicação |

## Comandos

Dentro de `codigos-fontes/`, com o Quarto instalado (e, para o PDF, uma instalação de LaTeX, como `quarto install tinytex`):

```sh
quarto render --to epub    # EPUB em _book/
quarto render --to pdf     # PDF em _book/
quarto preview             # pré-visualiza com recarga automática
```

## Onde cada coisa roda

- **Build em cada PR:** `.github/workflows/livro.yml`, job `construir` (chama o `modelo-livro-quarto.yml` do central; as opções estão no cabeçalho dele).
- **Testes em cada PR:** `.github/workflows/livro.yml`, job `testes` (chama o `modelo-testes-livro.yml`; as regras 01 a 10 estão em `codigos-fontes/testes-de-livro/` do repositório central).
- **Página da coleção:** `codigos-fontes/colecao.qmd`, depois do prefácio, mostra a coleção, a saga, o volume e as sagas da coleção, com os números da capa. Os dados vêm da seção "Coleção, saga e volume" da especificação e da lista das sagas; livro fora das sagas não tem a página.
- **Números na página da coleção:** "**Coleção N:** nome" e "**Saga N:** nome", este o da coluna "Na capa" da lista das sagas. O volume é "**Volume:** título: subtítulo" e, com o número confirmado pelo autor, "**Volume N:** título: subtítulo (este livro)".
- **Partes:** no `codigos-fontes/_quarto.yml`, o título de cada uma é "Parte I · Nome", com o número romano na ordem do livro e sem outro "·" no nome, que viraria quebra de linha na abertura. A regra 3 reprova a parte sem o número ou fora da ordem; os limites estão no cabeçalho do script.
- **Número da parte no PDF:** o índice e a abertura da parte mostram só o que está no título: sem o "Parte I ·", a parte sai sem número.
- **Agradecimentos e "Sobre o autor":** `codigos-fontes/agradecimentos.qmd` e `codigos-fontes/sobre-o-autor.qmd`, antes do primeiro capítulo. O texto do "Sobre o autor" é o mesmo em todos os livros, e o CI avisa se difere; só a saga muda, sem o número do volume; nos agradecimentos, só muda o que nasce marcado para preencher.
- **Capa:** em volume de saga, segue a seção "Capa" do `documentacoes/livros/README.md` do repositório central: fundo na cor da coleção, um desenho próprio do livro no centro e o selo com o número do volume, quando ele for confirmado. Lá estão as sete peças, da capa digital à capa aberta do livro impresso.
- **Gerar a capa:** `sh codigos-fontes/capa/gerar-capa.sh volume-N` (só no macOS), com o N da pasta `codigos-fontes/capa/volume-N/` trocado pelo número do volume, o `dados.env` dela preenchido e o `desenho.svg` ao lado. Sem o `PAGINAS`, saem só a capa e a contracapa digitais.
- **Script, modelos e fonte da capa:** vêm prontos em `codigos-fontes/capa/`. O `gerar-capa.sh` não se edita aqui: a fonte única é o repositório central, e a regra 9 reprova a cópia diferente.
- **Capa no PDF e contracapa:** o PDF abre com a capa, e o PDF e o EPUB terminam na contracapa. No `codigos-fontes/_quarto.yml`, trocar o caminho da capa, os dois da contracapa (`contracapa`, do EPUB, e `\arquivocontracapa`, do PDF) e a cor `fundocapa`, a da capa, sem o `#`. Caminho errado não dá aviso: abrir os dois e conferir a primeira e a última página.
- **Tons da coleção:** as figuras, os títulos, os links e as tabelas usam os tons da tabela "Tons do livro" do [PADROES.md](PADROES.md). O livro nasce com os da coleção 4; no texto, a cor fica em `codigos-fontes/_quarto.yml` (`tomrotulo` e `tomdesenho`, sem o `#`) e em `codigos-fontes/templates/epub.css`.
- **Fórmulas:** saem como texto (MathML) no EPUB e pelo LaTeX no PDF; as regras estão na seção "Matemática" do [PADROES.md](PADROES.md). O CI reprova a fórmula quebrada; na máquina: `sh <clone-do-central>/codigos-fontes/testes-de-livro/conferir-formulas-do-epub.sh codigos-fontes/_book/<livro>.epub`.
- **Conferências de texto em cada PR:** `.github/workflows/livro.yml`, entrada `conferencias` do job `testes` (os `conferir-*.sh` do central). Nascem ligadas `termos`, `aspas`, `siglas`, `versoes`, `fontes`, `referencias` e `avisos` (só avisa); quando ligar cada uma das outras quatro está na seção "Conferências de texto" do [PADROES.md](PADROES.md).
- **Conferências de texto na máquina:** `sh <clone-do-central>/codigos-fontes/testes-de-livro/executar-conferencias.sh . termos aspas siglas versoes fontes referencias avisos`, na raiz do livro.
- **PNG das figuras:** `sh <clone-do-central>/codigos-fontes/testes-de-livro/gerar-figura.sh codigos-fontes/figuras <nome>` (só no macOS; pede a fonte Inter em `codigos-fontes/capa/fontes/Inter.ttf`, como diz a seção "Estilo das figuras" do [PADROES.md](PADROES.md)).
- **Listas das conferências:** em `codigos-fontes/scripts/`: `capitulos-com-aviso.txt`, `termos-ignorados.txt`, `siglas-dispensadas.txt` e `nomes-dispensados.txt` nascem vazias, e `glossario-so-do-projeto.txt` já traz os termos de diagrama, de figura e o "Duas leituras", que ficam fora do glossário para o leitor.
- **Publicação depois do merge:** `.github/workflows/publicar.yml` (tag, release e os dois arquivos, EPUB e PDF).
- **Links do `referencias.bib`:** `.github/workflows/verificar-links.yml`, toda segunda-feira (`verificar-links.sh` do central).
- **EPUB com a capa dentro, só para ler:** entrada `capa-do-epub` do `modelo-livro-quarto.yml` (`gerar-epub-com-capa.sh` do central), comentada no `livro.yml` e no `publicar.yml` até haver capa. O EPUB que vai à KDP é o que não tem a capa.
- **Ajuste do EPUB depois do render:** `codigos-fontes/templates/ajustar-epub.sh`, ligado por `post-render` no `_quarto.yml` (cópia do `ajustar-epub.sh` do central; a regra 28 confere que são iguais). Ele agrupa no índice do EPUB os capítulos por parte (`part:`), que o Quarto só monta no PDF.
- **Começo da leitura no EPUB:** o mesmo ajuste o marca no primeiro capítulo de `capitulos/`, que precisa de um título `#` no próprio arquivo, e não no `title:` do YAML. O ajuste usa o `jq`.
- **Publicação na KDP:** `documentacoes/publicacao-kdp.md` guarda as decisões e a regra do que nunca se escreve num repositório público (nota do painel, ASIN, royalties).
- **Diagramas:** `documentacoes/diagramas/` (índice no README da pasta; a regra 8 do central confere o índice e a data). O modelo já traz quatro: da fonte ao livro, da tarefa ao release, publicar depois do merge e do EPUB ao painel.
