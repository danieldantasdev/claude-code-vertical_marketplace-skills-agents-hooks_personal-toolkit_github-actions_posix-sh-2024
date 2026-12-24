---
name: github-criar-tarefa
description: Cria uma tarefa (issue) completa no repositório atual e a coloca no GitHub Project do Daniel, com responsável, tipo de issue, campos de issue, milestone e Status preenchidos, tudo em português. Use quando o usuário pedir para criar uma tarefa, issue ou card, ou quando precisar do número de uma tarefa que ainda não existe (por exemplo, para criar uma branch).
---

# Criar tarefa no GitHub Projects

Toda branch nasce de uma tarefa. A tarefa é uma issue do repositório, sempre completa: responsável, tipo de issue, campos de issue, milestone, corpo detalhado e Status no Project. Tipo e prioridade não viram rótulo: já estão no tipo de issue e nos campos. Tudo em português.

## Pré-requisitos

- `gh` autenticado com o escopo `project`. Se `gh project` responder erro de escopo, pedir ao usuário para rodar `gh auth refresh -s project` e parar.
- Project: cada repositório tem o seu, ligado a ele; o número também está no `CLAUDE.md` (linha `GitHub Project: <número>`). O `projeto-atualizar-tarefa` encontra o Project pelo vínculo com o repositório, sem precisar de `--projeto`. Se o repositório não tiver Project (`gh repo view --json projectsV2`), criar um com `projeto-criar --repo <dono/repositorio>` e anotar o número no `CLAUDE.md`.
- Rótulos padrão no repositório. Se faltarem (`gh label list` sem os rótulos `situação: ...` e `área: ...`), aplicar com `sh "${CLAUDE_PLUGIN_ROOT}/skills/github-criar-repositorio/aplicar-rotulos.sh" <dono/repositorio> <conjunto>`, em que o conjunto é o modelo do repositório (`backend/dotnet`, `frontend/node`, `livro/quarto`, `sem-tipo` (repositório criado sem `--tipo`) ou `repositorio-central`).

## Tipos

O tipo define o prefixo do título, o tipo de issue e o primeiro trecho da branch:

| Tipo (título e branch) | Tipo de issue |
| --- | --- |
| `feature` | Funcionalidade |
| `bugfix` | Erro |
| `hotfix` | Erro, com Prioridade Urgente |
| `docs` | Documentação |
| `chore` | Manutenção |
| `refactor` | Refatoração |
| `test` | Testes |

O tipo de issue Tarefa fica para trabalho que não vira código nem documento, como estudo ou organização.

## O que montar

| Item | Regra |
| --- | --- |
| Título | `{tipo}: resumo no presente, 3ª pessoa`, por exemplo `docs: escreve o capítulo 3 sobre ponteiros` |
| Corpo | Seções `## Objetivo`, `## O que fazer` (lista de `- [ ]`), `## Critério de pronto` e, se houver, `## Referências` |
| Responsável | Sempre o Daniel: `--assignee @me` |
| Tipo de issue | Pela tabela acima |
| Campos de issue | Prioridade (Urgente, Alta, Média, Baixa), Esforço (Alto, Médio, Baixo), Data de início, Data de entrega e Estimativa (horas). São campos da conta e aparecem em todos os repositórios |
| Rótulos | Pelo menos um de **área** (o que a tarefa toca; `gh label list --search "área:"` mostra os do repositório, por exemplo `área: capítulo` ou `área: hooks`). Quando se aplicar: `situação: bloqueada`, `situação: precisa de decisão`, `origem: leitor`, `origem: revisão-técnica`, `acessibilidade` e, em tarefa saída de uma spec, `execução: autônoma` ou `execução: com humano`. `situação: bloqueada` é para dependência de algo de fora do repositório; quando uma tarefa espera outra, usar a ligação "bloqueada por" (skill `github-criar-spec`). Nunca rótulo de tipo ou prioridade |
| Milestone | A milestone aberta a que a tarefa pertence (`gh api repos/{dono}/{repo}/milestones --jq '.[].title'`). Se não houver uma adequada, propor criar (título `vX.Y.Z · Tema`, descrição e data de entrega); o número da versão nova parte da última tag (`git tag --sort=-v:refname \| head -1`), nunca da memória, e bugfix sobe a CORREÇÃO dessa tag |
| Project | Status `A fazer`. Prioridade, Esforço, datas e estimativa aparecem no Project sozinhos, porque são campos de issue; o tipo de issue também |

## Passos

1. Montar tudo o que está na tabela acima. Perguntar o que não der para deduzir (prioridade, esforço, estimativa, datas, milestone).
2. **Mostrar ao usuário** título, corpo, tipo, rótulos, milestone e campos, e esperar a confirmação.
3. Se precisar de milestone nova:
   ```sh
   gh api "repos/$repo/milestones" -f title="$milestone" -f description="$descricao_milestone" -f due_on="${entrega}T23:59:59Z"
   ```
4. Criar a issue:
   ```sh
   url=$(gh issue create --title "$titulo" --body-file "$arquivo_corpo" \
     --assignee @me --milestone "$milestone")
   gh issue edit "$url" --add-label "$rotulos"   # área e, se houver, situação ou origem
   ```
5. Definir o tipo e os campos de issue (comando no `bin/` do plugin):
   ```sh
   issue-definir-campos --issue "$url" --tipo "$tipo_issue" --prioridade "$prioridade" \
     --esforco "$esforco" --inicio "$inicio" --entrega "$entrega" --estimativa "$horas"
   ```
6. Pôr no Project com Status "A fazer":
   ```sh
   projeto-atualizar-tarefa --issue "$url" --status "A fazer"
   ```
7. Devolver o número e o link. O número vai no final do nome da branch (skill `git-criar-branch`).

## Regras

- Nunca inventar número de tarefa. Se a issue não existe, criar antes.
- Nunca criar tarefa sem milestone: se não houver uma aberta adequada, propor criar a milestone antes. Tarefa que nasceu sem, anexar uma com `gh api -X PATCH "repos/{dono}/{repo}/issues/N" -F milestone=<número da milestone>`.
- Uma tarefa, um tipo. Trabalho de tipos diferentes vira tarefas diferentes; se forem partes de uma entrega maior, usar a skill `github-criar-spec`, que grava a spec em arquivo e cria a issue-mãe, as sub-issues e os bloqueios pela API REST.
- Tudo em português: título, corpo, tipo, milestone, campos e rótulos.
- Os tipos e campos de issue da conta são criados e traduzidos por `codigos-fontes/conta/configurar-conta.sh` no repositório central.
- Não fechar issue manualmente: ela fecha no merge do PR, pelo `Closes #N` (skill `github-criar-pr`).
