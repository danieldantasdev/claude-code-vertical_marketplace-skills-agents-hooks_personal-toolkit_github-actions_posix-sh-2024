# ADR013: o gerar-capa.sh tem a fonte única no repositório central

- **Situação:** Aceito
- **Data:** 2026-12-21
- **Tarefa:** #185 (spec #151)

## Contexto

Os dois livros da saga têm o seu `codigos-fontes/capa/gerar-capa.sh`: 157 linhas no volume .NET (com teste unitário) e 111 no volume C# (sem teste). Os dois fazem o mesmo: montam o SVG a partir do `modelo.svg` e dos dados do volume (`dados.env` e `codigo.svg`), embutem as fontes e exportam um JPEG de 1600 x 2560 px com `qlmanage` e `sips`. O do .NET leu o `dados.env` com validação (recusa linha fora do formato, chave desconhecida, aspas duplas, barra invertida e `@@`), confere as marcas do `modelo.svg` e aceita a gravura da capa alternativa; o do C# ainda executa o `dados.env` como shell. As duas cópias já divergiram, e a saga terá mais volumes. A exportação só roda no macOS, mas o teste do .NET usa um `qlmanage` e um `sips` falsos e roda no Linux. O Daniel roda o script no Mac, dentro do repositório do livro, e não num workflow. O modelo `livro/quarto` traz só `capa/.gitkeep`.

## Opções consideradas

1. **Fica em cada livro:** o script anda junto do `modelo.svg`, das fontes e do `codigo.svg`. Custa manter cópias que já divergem, sem um lugar que as conserte.
2. **Fonte única no central, em `testes-de-livro/`, com a cópia em cada livro:** o script e o teste ficam num lugar só, a pasta da capa passa a ser argumento, e uma regra confere que a cópia do livro é igual à do central (como o `ajustar-epub.sh` no modelo do livro). O central mantém código que só exporta no macOS, mas o teste roda no Linux.
3. **Entra no modelo do livro, com um `modelo.svg` neutro:** o central teria de desenhar e manter uma capa genérica, e a capa do EPUB vai à parte, no painel da KDP (tarefa #158).

## Decisão

A opção 2. O `gerar-capa.sh` e o seu teste passam a ter a fonte única no repositório central, e o script recebe a pasta da capa como argumento. O que é da saga (`modelo.svg`, fontes, `dados.env`, `codigo.svg` e as alternativas) continua em cada livro, com uma cópia do script em `codigos-fontes/capa/`, que uma regra confere contra a do central. O modelo `livro/quarto` não traz o script nem o `modelo.svg`.

Desde 28/12/2026 (#336), o desenho da capa dos volumes novos também tem a fonte no central, em `testes-de-livro/modelo-da-capa.svg`: com 127 sagas, a capa precisa mostrar a coleção e a saga sempre no mesmo lugar. O livro o copia como `modelo.svg` e pode ajustá-lo (o tamanho da letra de um título longo, por exemplo), e por isso a regra 9 continua a conferir só o script. O script não mudou: a coleção usa a marca `LINHA_TOPO`, que já existia, para não reprovar a cópia dos dois livros prontos.

Desde 30/12/2026 (#425), o desenho é outro: a cor da coleção no alto, uma gravura no meio e o papel envelhecido embaixo. O `gerar-capa.sh` passa a aceitar uma imagem como arte e só exige os dados, a arte e as fontes que o `modelo.svg` do livro usa; por isso o mesmo script ainda gera as capas com código. O tamanho da letra do título e da saga fica no `dados.env`, e o livro não precisa mais mudar o modelo por causa dele. A gravura vem de um gerador de imagens, e o pedido, a semente e o gerador usados ficam versionados ao lado dela, no `gravura.md`, para a imagem poder ser refeita; o script não gera a capa sem esse registro.

Ainda em 30/12/2026 (#431), a gravura deu lugar a um desenho simples, em linhas claras, sobre o fundo na cor da coleção, com o número do volume num selo. A imagem gerada variava de um livro para outro e pedia um registro à parte; o desenho é SVG, fica versionado e a sessão do livro o faz no mesmo traço em todos. O `gerar-capa.sh` deixa de aceitar imagem e passa a tirar dos mesmos dados sete peças: a capa e a contracapa digitais e as do livro impresso, em A5 e papel creme, com a lombada calculada pelo número de páginas. A contracapa entra no EPUB pelo `ajustar-epub.sh`, que já mexe nele depois do Quarto, e no PDF pelo `_quarto.yml`, como a capa. O livro que guarda só o `modelo.svg` antigo, com o código, continua gerando a mesma capa.

Desde 31/12/2026 (#438), o modelo `livro/quarto` traz a pasta da capa completa: o `gerar-capa.sh`, os três modelos, a fonte Source Serif 4 com a licença e a pasta `volume-N/`, com o `dados.env` por preencher. O motivo que os deixava de fora era não haver uma capa que servisse a todo livro, e o desenho da #431 passou a ser essa capa. A fonte única do script e dos modelos continua em `testes-de-livro/`: a regra 33 de arquitetura daqui reprova a cópia diferente no modelo, e o livro novo nasce com a regra 9 ligada. Os modelos continuam fora da regra 9, porque o livro fora das sagas tira deles as linhas da coleção e da saga. A adoção não leva a pasta da capa a um livro que já existe, que pode ter a dele.

## Consequências

- O script tem uma versão só, validada e testada; o livro do C# ganha a leitura segura do `dados.env` e o teste sem escrevê-los.
- O central ganha uma tarefa de porte (script, teste e regra) e, depois dela, uma tarefa em cada livro para trocar a cópia.
- Mudança no script reprova, pela regra 9, o livro que liga a `regra-capa` e guarda a cópia antiga, até ele copiar a nova.
- Livro fora das sagas também recebe a pasta da capa e ajusta os três modelos.
- Mudança no script ou num modelo da capa pede a cópia no modelo de repositório `livro/quarto`, no mesmo PR.
- A exportação em si (o `qlmanage` e o `sips` de verdade) não passa pelo CI; só o teste com os falsos.
