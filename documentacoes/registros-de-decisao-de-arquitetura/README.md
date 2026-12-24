# Registros de decisão de arquitetura (ADRs)

Um ADR registra uma decisão que vale por muito tempo: por que foi tomada, que opções havia e o que muda por causa dela. Decisão nova não apaga a antiga: o ADR antigo passa a "Substituído por ADRnnn".

## Como criar

1. Copie o [modelo](modelo.md) para `ADRnnn-titulo-curto.md`, com o próximo número livre.
2. Preencha e abra um PR com a tarefa ligada.
3. Inclua a linha na tabela abaixo.

## Índice

| Número | Título | Situação |
| --- | --- | --- |
| [ADR001](ADR001-protecao-da-main-por-hooks-locais.md) | Proteção da main por hooks locais | Aceito |
| [ADR002](ADR002-organizacao-das-pastas.md) | Organização das pastas | Aceito |
| [ADR003](ADR003-repositorio-central-publico.md) | Repositório central público | Aceito |
| [ADR004](ADR004-licenca-nao-comercial.md) | Licença não comercial nos repositórios públicos | Substituído por ADR005 |
| [ADR005](ADR005-licenca-agpl.md) | AGPL-3.0 nos repositórios públicos de código | Aceito |
| [ADR006](ADR006-metodo-de-alinhamento-e-retro.md) | Alinhar antes de executar e aprender depois do merge | Aceito |
| [ADR007](ADR007-loop-autonomo-em-container.md) | Loop autônomo em container, com entrega só por PR | Aceito |
| [ADR008](ADR008-workflows-chamam-o-repositorio-central.md) | Workflows dos repositórios chamam o repositório central | Aceito |
| [ADR009](ADR009-modelos-separados-do-repositorio-central.md) | Modelos separados do que é do repositório central | Aceito |
| [ADR010](ADR010-publicacao-automatica.md) | Publicação automática depois do merge | Aceito |
| [ADR011](ADR011-testes-dos-livros-no-repositorio-central.md) | Testes dos livros vêm do repositório central | Aceito |
| [ADR012](ADR012-diagramas-de-arquitetura-em-mermaid.md) | Diagramas de arquitetura em Mermaid, por tipo, em `documentacoes/diagramas` | Aceito |
| [ADR013](ADR013-gerar-capa-no-repositorio-central.md) | O `gerar-capa.sh` tem a fonte única no repositório central | Aceito |
| [ADR014](ADR014-producao-de-livros-por-saga.md) | Produção de livros por saga, com spec aprovada e verificação separada da escrita | Aceito |
| [ADR015](ADR015-specs-versionadas-no-repositorio.md) | Specs versionadas no repositório | Aceito |
| [ADR016](ADR016-formula-como-texto-nos-livros.md) | Fórmula como texto (MathML) nos livros, com duas leituras | Aceito |
