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

## Consequências

- O script tem uma versão só, validada e testada; o livro do C# ganha a leitura segura do `dados.env` e o teste sem escrevê-los.
- O central ganha uma tarefa de porte (script, teste e regra) e, depois dela, uma tarefa em cada livro para trocar a cópia.
- Livro fora da saga não é afetado: o script é opcional e o modelo não o impõe.
- A exportação em si (o `qlmanage` e o `sips` de verdade) não passa pelo CI; só o teste com os falsos.
