# Governança

## Modelo

claude-code-vertical (repositório central do Claude Code) segue o modelo de **mantenedor único**: as decisões finais são do mantenedor listado em [MAINTAINERS.md](MAINTAINERS.md).

## Como as decisões são tomadas

- **Dia a dia:** cada mudança nasce de uma issue e entra por PR revisado. O merge é feito pelo mantenedor.
- **Decisões duradouras** (arquitetura, ferramentas, formato, convenções): são registradas como ADR em [documentacoes/registros-de-decisao-de-arquitetura](documentacoes/registros-de-decisao-de-arquitetura/README.md), com contexto, opções consideradas e consequências.
- **Prioridades:** ficam no GitHub Project do repositório (campo Prioridade) e no [ROADMAP.md](ROADMAP.md).
- **Versões:** cada milestone `vX.Y.Z · Tema` vira uma versão, com tag, release e entrada no [CHANGELOG.md](CHANGELOG.md), seguindo o versionamento semântico.

## Mudanças nesta governança

Mudanças neste documento seguem o mesmo fluxo: issue, PR e registro no CHANGELOG.
