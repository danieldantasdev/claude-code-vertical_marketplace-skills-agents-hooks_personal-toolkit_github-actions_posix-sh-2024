# Como contribuir

Obrigado pelo interesse em claude-code-vertical (repositório central do Claude Code). Este guia mostra o caminho de uma mudança, da ideia ao merge.

## Antes de começar

- Leia o [Código de Conduta](CODE_OF_CONDUCT.md).
- Procure nas [issues](../../issues) se o assunto já existe. Se não existir, abra uma usando um dos modelos (funcionalidade, erro ou tarefa).
- Para dúvidas de uso, veja o [SUPPORT.md](SUPPORT.md). Para falhas de segurança, siga o [SECURITY.md](SECURITY.md) e não abra issue pública.

## Fluxo de trabalho

1. **Tarefa:** toda mudança começa por uma issue, com objetivo, checklist "O que fazer" e critério de pronto. Ela entra no GitHub Project do repositório.
2. **Branch:** criada a partir da `main`, no formato `{tipo}/{resumo}/{número-da-issue}`. Exemplo: `feature/exportar-epub/12`.
3. **Commits:** no formato `{tipo}({escopo}): mensagem no presente, 3ª pessoa`, com o corpo em lista quando precisar explicar.
4. **Pull Request:** aponta para a `main`, usa o modelo de PR e leva `Closes #N`. Antes de abrir, confira cada item da tarefa contra o diff e diga na seção "Tarefa" o que foi resolvido sem mudar arquivo e o que só se confere com o PR aberto. Todo PR passa por uma revisão de código, registrada na seção "Revisão"; quem contribui de fora escreve ali "ainda não feita", e o mantenedor a faz antes do merge. O CI precisa passar e as conversas de revisão precisam estar resolvidas.
5. **Merge:** feito pelo mantenedor. A branch é apagada depois do merge e, ao fim de cada milestone, sai uma versão com tag e release.

Tipos aceitos em tarefa, branch e commit: `feature`, `bugfix`, `hotfix`, `docs`, `chore`, `refactor` e `test`.

## Organização das pastas

Na raiz ficam só três pastas, além dos arquivos `.md`, da licença, do `.github` e dos arquivos de configuração:

| Pasta | O que guarda |
| --- | --- |
| `codigos-fontes/` | Todo o código e o conteúdo do projeto (no livro, o projeto Quarto; no curso, a solução .NET) |
| `documentacoes/` | Documentação técnica, como os registros de decisão de arquitetura |
| `testes/unitarios/` | Testes de uma parte isolada |
| `testes/integracoes/` | Testes de partes trabalhando juntas |
| `testes/arquiteturas/` | Testes das regras de organização e de dependência |

## Antes de abrir o PR

Rode os testes (`for t in testes/*/*.sh; do sh "$t" || exit 1; done`) e instale o ShellCheck e o actionlint, que o CI também roda: `brew install shellcheck actionlint`. O teste de arquitetura roda os dois quando estão instalados e só avisa quando não estão; para rodar um deles à mão: `sh codigos-fontes/workflows/rodar-linters.sh shellcheck` (ou `actionlint`). O CI usa as versões do ShellCheck e do actionlint fixadas nesse script, e ele avisa quando a instalada é outra.

## Regras

- A `main` é protegida: nada é enviado direto para ela.
- Não pule as verificações do git (`--no-verify`).
- Não coloque senhas, tokens ou chaves em arquivos ou commits.
- Escreva em português do Brasil, na norma culta.
- Toda mudança que quem usa percebe entra no [CHANGELOG.md](CHANGELOG.md), na seção "Não lançado", no mesmo PR. O CI recusa PR sem mudança no CHANGELOG, salvo com o rótulo `sem changelog` (mudança só interna). No último PR de cada milestone, "Não lançado" vira a seção da versão, que também serve de notas do release.
- README, CLAUDE.md, ROADMAP e os demais documentos afetados são atualizados no mesmo PR da mudança, nunca depois.
- Decisões de arquitetura ou de ferramenta que valem por muito tempo viram um ADR em [documentacoes/registros-de-decisao-de-arquitetura](documentacoes/registros-de-decisao-de-arquitetura/README.md).

## Licença

Ao contribuir, você concorda que a sua contribuição segue a [licença](LICENSE) do repositório.
