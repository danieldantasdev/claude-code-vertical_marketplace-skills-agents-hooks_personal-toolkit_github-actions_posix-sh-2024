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

## Antes de montar

- **Pedido vago, ou maior que uma mudança pequena:** começar pela skill `alinhamento-entrevistar-mudanca`, que fecha as decisões e volta para cá ou segue para a `github-criar-spec`. Não repetir a entrevista quando o pedido já vem decidido (dela, de uma spec, de uma retrospectiva ou da própria conversa) nem quando o usuário a dispensar.
- **Erro (`bugfix` ou `hotfix`):** antes de criar a tarefa, fazer a parte "Reproduzir" da skill `codigo-diagnosticar-erro` e pôr a reprodução no corpo; o teste, a causa e a correção vêm depois, na branch. Não deu para reproduzir: a tarefa leva o relato, e o primeiro item de "O que fazer" é a reprodução. Erro só de escrita, sem nada para rodar, dispensa.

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
| Corpo | Seções `## Objetivo`, `## O que fazer` (lista de `- [ ]`), `## Critério de pronto` e, se houver, `## Referências`. A linha do modelo sugerido, acima delas, é o comando `issue-definir-campos` que escreve: não a pôr no arquivo do corpo |
| Responsável | Sempre o Daniel: `--assignee @me` |
| Tipo de issue | Pela tabela acima |
| Campos de issue | Prioridade (Urgente, Alta, Média, Baixa), Esforço (Alto, Médio, Baixo), Data de início, Data de entrega, Estimativa (horas), Modelo sugerido e Esforço de raciocínio (os dois pela tabela de "Modelo sugerido e esforço de raciocínio"). São campos da conta e aparecem em todos os repositórios |
| Rótulos | Pelo menos um de **área** (o que a tarefa toca; `gh label list --search "área:"` mostra os do repositório, por exemplo `área: capítulo` ou `área: hooks`). Quando se aplicar: `situação: bloqueada`, `situação: precisa de decisão`, `origem: leitor`, `origem: revisão-técnica`, `acessibilidade` e, em tarefa saída de uma spec, `execução: autônoma` ou `execução: com humano`. `situação: bloqueada` é para dependência de algo de fora do repositório; quando uma tarefa espera outra, usar a ligação "bloqueada por" (skill `github-criar-spec`). Nunca rótulo de tipo ou prioridade |
| Milestone | A milestone aberta a que a tarefa pertence (`gh api repos/{dono}/{repo}/milestones --jq '.[].title'`). Se não houver uma adequada, propor criar (título `vX.Y.Z · Tema`, descrição e data de entrega); o número da versão nova parte da última tag (`git tag --sort=-v:refname \| head -1`), nunca da memória, e bugfix sobe a CORREÇÃO dessa tag |
| Project | Status `A fazer`. Prioridade, Esforço, datas, estimativa, modelo sugerido e esforço de raciocínio aparecem no Project sozinhos, porque são campos de issue; o tipo de issue também |

## Modelo sugerido e esforço de raciocínio

Toda tarefa sugere com que modelo de linguagem e com que esforço de raciocínio executá-la, para que a sessão certa seja aberta sem depender da conversa de hoje. O GitHub não troca o modelo da sessão: quem aplica a sugestão é a skill `git-criar-branch`, ao começar a tarefa, e o loop autônomo, ao abrir o Claude Code. O usuário pode escolher outro. O campo guarda a família do modelo, sem a versão, para a tarefa antiga continuar certa.

| Trabalho | Modelo sugerido | Esforço de raciocínio |
| --- | --- | --- |
| Repetitivo e fácil de conferir: renomear, aplicar rótulo, atualizar uma lista | Haiku | Médio |
| Bem delimitado, com um exemplo a seguir: erro de causa conhecida, arquivo de modelo de repositório, documento curto | Sonnet | Médio |
| Várias partes que precisam combinar: script, skill ou regra que vale em outros repositórios | Opus | Médio |
| Escolha que custa caro trocar depois, peça nova sem exemplo, erro sem causa conhecida, conferência que não pode deixar passar | Opus | Alto |
| Muito material para ler e ligar de uma vez, ou trabalho de horas numa sessão só | Fable | Alto |

- Baixo é para pedido curto que não precisa de conferência. Extra e Máximo, só quando o Alto já foi tentado e ficou aquém; o motivo diz isso.
- Na dúvida entre dois modelos de linguagem ou dois níveis, o menor. Quando o erro custa caro ou passa despercebido, o maior.
- Na sessão, os níveis são `low` (Baixo), `medium` (Médio), `high` (Alto), `xhigh` (Extra) e `max` (Máximo).
- Os modelos de linguagem mudam: conferir a tabela com a [escolha do modelo](https://platform.claude.com/docs/en/about-claude/models/choosing-a-model) e com o [esforço](https://platform.claude.com/docs/en/build-with-claude/effort) na documentação da Anthropic quando sair uma família nova.
- O Esforço (Alto, Médio, Baixo) é outra coisa: mede o tamanho do trabalho. Tarefa longa e mecânica tem Esforço Alto e Esforço de raciocínio Médio.

## Passos

1. Montar tudo o que está na tabela de "O que montar". Perguntar o que não der para deduzir (prioridade, esforço, estimativa, datas, milestone). O modelo sugerido e o esforço de raciocínio não são perguntados: propor os dois, com o motivo em uma frase.
2. **Procurar a issue-mãe** aberta, com a milestone escolhida:
   ```sh
   repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
   numeros=$(gh api "repos/$repo/milestones?per_page=100" --jq '.[] | [.number, .title] | @tsv') &&
     numero_milestone=$(printf '%s\n' "$numeros" | awk -F '\t' -v t="$milestone" '$2 == t { print $1 }') &&
     candidatas=$(gh api --paginate "repos/$repo/issues?milestone=${numero_milestone:?milestone não encontrada}&state=all&per_page=100" --jq '
       .[] | select(has("pull_request") | not) |
       (select((.sub_issues_summary.total // 0) > 0) | .number),
       (.parent_issue_url // empty | select(contains("/repos/'"$repo"'/")) | split("/") | last)') &&
     maes=$(for n in $(printf '%s\n' "$candidatas" | sort -un); do
       gh api "repos/$repo/issues/$n" --jq 'select(.state == "open") | "#\(.number) \(.title)"' || exit 1
     done) && printf '%s\n' "${maes:-nenhuma issue-mãe aberta}" || echo "consulta falhou"
   ```
   A lista traz a issue-mãe da milestone e a de outra milestone que tem sub-issue nesta (num livro, ela fica na última). Havendo uma, perguntar se a tarefa nova é sub-issue dela, com a resposta recomendada: é, se a entrega da issue-mãe só está pronta com ela. A milestone igual não basta, e só o usuário responde. Havendo mais de uma, perguntar de qual. "consulta falhou" não vale como "nenhuma": repetir ou perguntar. Milestone que ainda vai ser criada não tem issue-mãe, e a issue-mãe e as tarefas criadas pela `github-criar-spec` pulam este passo, porque ela mesma as liga.
3. **Mostrar ao usuário** título, corpo, tipo, rótulos, milestone e campos, com o modelo sugerido, o esforço de raciocínio e o motivo, e esperar a confirmação. Com issue-mãe aberta, vai junto a resposta sobre a issue-mãe, ou a pergunta, se ainda não foi feita.
4. Se precisar de milestone nova:
   ```sh
   gh api "repos/$repo/milestones" -f title="$milestone" -f description="$descricao_milestone" -f due_on="${entrega}T23:59:59Z"
   ```
5. Criar a issue:
   ```sh
   url=$(gh issue create --title "$titulo" --body-file "$arquivo_corpo" \
     --assignee @me --milestone "$milestone")
   gh issue edit "$url" --add-label "$rotulos"   # área e, se houver, situação ou origem
   ```
6. Definir o tipo e os campos de issue (comando no `bin/` do plugin). O modelo sugerido, o esforço de raciocínio e o motivo vão sempre juntos: o comando os escreve também na primeira linha do descritivo, iguais aos campos. Motivo com crases ou `$` vai entre aspas simples. Com o aviso de que a conta não tem o campo, o resto foi gravado: avisar o usuário, porque falta rodar o `configurar-conta.sh`:
   ```sh
   issue-definir-campos --issue "$url" --tipo "$tipo_issue" --prioridade "$prioridade" \
     --esforco "$esforco" --inicio "$inicio" --entrega "$entrega" --estimativa "$horas" \
     --modelo-sugerido "$modelo" --raciocinio "$raciocinio" --motivo "$motivo"
   ```
7. Pôr no Project com Status "A fazer":
   ```sh
   projeto-atualizar-tarefa --issue "$url" --status "A fazer"
   ```
8. **Ligar à issue-mãe**, só com o sim do usuário no passo "Procurar a issue-mãe": a tarefa vira sub-issue e entra no fim do "O que fazer" da issue-mãe, a partir do corpo que está no GitHub.
   ```sh
   # mae=<número da issue-mãe>; numero=<número da tarefa nova>
   id=$(gh api "repos/$repo/issues/$numero" --jq .id) &&
     gh api -X POST "repos/$repo/issues/$mae/sub_issues" -F sub_issue_id="$id" >/dev/null
   corpo=$(mktemp); novo=$(mktemp)
   gh api "repos/$repo/issues/$mae" --jq '.body // "" | rtrimstr("\n")' >"$corpo" && tr -d '\r' <"$corpo" | awk -v n="$numero" '
     { linha[NR] = $0 }
     /^## / { dentro = /^## O que fazer/; if (dentro) fim = NR }
     dentro && /^[[:space:]]*- \[[ xX]\]/ { fim = NR }
     dentro && $0 ~ ("^[[:space:]]*- \\[[ xX]\\] #" n "([^0-9]|$)") { tem = 1 }
     END {
       for (i = 1; i <= NR; i++) { print linha[i]; if (i == fim && !tem) print "- [ ] #" n }
       if (!fim) print "\n## O que fazer\n- [ ] #" n
     }' >"$novo" && gh api -X PATCH "repos/$repo/issues/$mae" -F body=@"$novo" >/dev/null
   rm -f "$corpo" "$novo"
   gh api "repos/$repo/issues/$numero/parent" --jq .number   # tem de ser o número da issue-mãe
   ```
   PR aberto que já leva `Closes #<mãe>` fecharia a issue-mãe antes desta tarefa: avisar o usuário e tirar a linha dele.
9. Devolver o número e o link, com a issue-mãe, se houver. O número vai no final do nome da branch (skill `git-criar-branch`).

## Regras

- Nunca inventar número de tarefa. Se a issue não existe, criar antes.
- Nunca criar tarefa sem milestone: se não houver uma aberta adequada, propor criar a milestone antes. Tarefa que nasceu sem, anexar uma com `gh api -X PATCH "repos/{dono}/{repo}/issues/N" -F milestone=<número da milestone>`.
- Uma tarefa, um tipo. Trabalho de tipos diferentes vira tarefas diferentes; se forem partes de uma entrega maior, usar a skill `github-criar-spec`, que grava a spec em arquivo e cria a issue-mãe, as sub-issues e os bloqueios pela API REST.
- Mudou o modelo sugerido ou o esforço de raciocínio: rodar de novo o `issue-definir-campos` com os três valores, e não editar só o campo ou só o descritivo.
- Tudo em português: título, corpo, tipo, milestone, campos e rótulos.
- Os tipos e campos de issue da conta são criados e traduzidos por `codigos-fontes/conta/configurar-conta.sh` no repositório central.
- Não fechar issue manualmente: ela fecha no merge do PR, pelo `Closes #N` (skill `github-criar-pr`).
