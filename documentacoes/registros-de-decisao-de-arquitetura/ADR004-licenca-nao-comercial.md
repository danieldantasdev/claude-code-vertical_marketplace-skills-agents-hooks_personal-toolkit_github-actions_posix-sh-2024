# ADR004: licença não comercial nos repositórios públicos

- **Situação:** Substituído por ADR005
- **Data:** 2026-12-12
- **Tarefa:** #34

## Contexto

O repositório central ficou público com a licença MIT (ADR003), que permite a qualquer pessoa usar, modificar e vender o conteúdo, inclusive dentro de produtos fechados. O Daniel não quer permitir uso comercial por terceiros, nem no repositório central nem nos repositórios públicos que a skill `github-criar-repositorio` cria. Os repositórios guardam dois tipos de trabalho: código (skills, scripts, cursos) e conteúdo (livros).

## Opções consideradas

1. **Manter a MIT:** simples e conhecida, mas libera o uso comercial.
2. **PolyForm Noncommercial 1.0.0 para código e CC BY-NC-SA 4.0 para conteúdo:** ambas permitem estudar, usar e adaptar sem fins comerciais. A PolyForm foi escrita para software; a Creative Commons, para textos e figuras, e ainda exige que as adaptações sigam a mesma licença.
3. **Todos os direitos reservados também nos públicos:** fecha tudo, mas impede até o uso pessoal e educacional de quem lê o repositório.

## Decisão

Usar a PolyForm Noncommercial 1.0.0 no repositório central e no padrão dos repositórios públicos de código, e a CC BY-NC-SA 4.0 no padrão dos repositórios públicos de livro (`livro-quarto`). Os privados continuam com "todos os direitos reservados", e a MIT fica disponível com `--licenca mit`.

## Consequências

- Terceiros não podem usar o conteúdo para fins comerciais sem autorização do Daniel; o próprio Daniel continua livre para vender o que é dele.
- Licenças não comerciais não são "open source" pela definição da OSI; o repositório passa a ser de código disponível.
- As versões publicadas sob a MIT (v1.8.0 e v1.9.0) continuam MIT para quem já as obteve, porque uma licença concedida não pode ser revogada; a troca vale da v1.10.0 em diante.
- Contribuições de terceiros entram sob a mesma licença do repositório.
