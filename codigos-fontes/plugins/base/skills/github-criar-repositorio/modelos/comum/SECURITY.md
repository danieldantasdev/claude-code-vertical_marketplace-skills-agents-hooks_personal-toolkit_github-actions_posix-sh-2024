# Política de segurança

## Versões com suporte

Só a versão mais recente (a última tag `vX.Y.Z` e a `main`) recebe correções de segurança.

## Como relatar uma vulnerabilidade

**Não abra uma issue pública** para falhas de segurança.

- Se o repositório for público, use a aba **Security → Report a vulnerability** do GitHub, que abre um aviso privado para o mantenedor.
- Caso contrário, envie uma mensagem privada ao mantenedor indicado em [MAINTAINERS.md](MAINTAINERS.md).

Inclua no relato:

- o que foi encontrado e onde (arquivo, versão, comando);
- como reproduzir, passo a passo;
- o impacto que você imagina;
- se possível, uma sugestão de correção.

## O que esperar

- Confirmação do recebimento em até 7 dias.
- Uma avaliação inicial e um prazo de correção, conforme a gravidade.
- Crédito no CHANGELOG pela descoberta, se você quiser.

## Boas práticas deste repositório

- Nenhuma senha, token ou chave fica em arquivo ou commit; o login do `gh` é usado para tudo que acessa o GitHub.
- Um hook bloqueia commits que contenham tokens do GitHub.
- A `main` é protegida contra envio direto, envio forçado e exclusão.
