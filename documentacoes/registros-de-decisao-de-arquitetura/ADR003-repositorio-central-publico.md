# ADR003: repositório central público

- **Situação:** Aceito; a licença MIT foi substituída pelo ADR004 e depois pelo ADR005
- **Data:** 2026-12-12
- **Tarefa:** #30

## Contexto

O repositório central é privado numa conta GitHub Free. Por isso a `main` só é protegida por hooks locais (ADR001), o Actions tem cota de minutos e os workflows reutilizáveis só ficam acessíveis a outros repositórios depois de liberar o acesso nas configurações. O conteúdo é um kit de ferramentas (skills, hooks, workflows e as regras globais do Claude), sem segredos.

## Opções consideradas

1. **Manter privado:** nada fica exposto, mas a proteção da `main` continua só local e o Actions continua com cota.
2. **Tornar público com licença MIT:** o ruleset "Proteção da main" passa a valer no plano Free, o Actions fica sem cota, os workflows reutilizáveis ficam acessíveis a qualquer repositório e o kit serve de portfólio. Em troca, as regras globais, a configuração da conta e o histórico ficam visíveis para qualquer pessoa.
3. **Assinar o GitHub Pro:** protege a `main` sem abrir o repositório, mas tem custo e não resolve a cota do Actions.

## Decisão

Tornar o repositório público, com licença MIT, depois de auditar o histórico atrás de segredos e dados pessoais.

## Consequências

- O ruleset é aplicado com `aplicar-protecao.sh` logo depois da mudança de visibilidade, e os hooks locais (ADR001) continuam como segunda camada.
- Nada que seja segredo ou dado pessoal pode entrar no repositório; os hooks de token e o pre-push continuam valendo.
- Os commits trazem o e-mail profissional do autor, que pode ficar público; o histórico não é reescrito.
- Os outros repositórios do Daniel continuam com a licença que a skill `github-criar-repositorio` escolher.
