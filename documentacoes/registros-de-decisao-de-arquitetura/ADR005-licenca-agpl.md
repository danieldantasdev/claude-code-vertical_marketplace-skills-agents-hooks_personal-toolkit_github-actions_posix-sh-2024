# ADR005: AGPL-3.0 nos repositórios públicos de código

- **Situação:** Aceito
- **Data:** 2026-12-12
- **Tarefa:** #36

## Contexto

O ADR004 adotou a PolyForm Noncommercial e a CC BY-NC-SA, que proíbem o uso comercial por terceiros. O GitHub, porém, não reconhece essas licenças: a página do repositório mostra "Other". O Daniel quer uma licença da lista do GitHub. Todas as licenças dessa lista são de código aberto e, por isso, permitem o uso comercial; o que muda entre elas é o que exigem de quem usa.

## Opções consideradas

1. **Manter a PolyForm Noncommercial:** proíbe o uso comercial, mas o GitHub não a reconhece.
2. **MIT, Apache-2.0 ou BSD:** reconhecidas, mas deixam qualquer pessoa fechar e vender um derivado.
3. **AGPL-3.0:** reconhecida e a mais restritiva da lista. Quem distribui um derivado, ou o oferece como serviço pela rede, tem que entregar o código-fonte sob a mesma licença. Isso tira o interesse de quem quer lucrar com o código fechado.

## Decisão

Usar a AGPL-3.0, com o texto oficial sem modificações, no repositório central e no padrão dos repositórios públicos de código. Livros (`livro-quarto`), mesmo em repositório público, e repositórios privados ficam com "todos os direitos reservados". Este ADR substitui o ADR004.

## Consequências

- O GitHub mostra a licença AGPL-3.0 na página do repositório.
- Terceiros podem usar o código comercialmente, desde que abram o código dos derivados. O Daniel, como autor, continua livre para vender o que é dele, inclusive sob outra licença.
- As versões publicadas antes (v1.8.0 e v1.9.0 sob MIT, v1.10.0 sob PolyForm Noncommercial) continuam com a licença que tinham para quem já as obteve.
- As licenças PolyForm Noncommercial e CC BY-NC-SA saem da skill `github-criar-repositorio`.
