---
name: github-mesclar-pr
description: Mescla um Pull Request no padrão do Daniel e fecha o ciclo - apaga a branch (remota e local), atualiza a main local, marca tarefa e PR como Concluído e, quando a milestone termina, confere a tag, o release e a milestone fechada pelo workflow publicar (CD). Use só quando o usuário pedir explicitamente para mesclar, fazer merge ou fechar um PR.
---

# Mesclar Pull Request

Só rodar com pedido explícito do usuário para mesclar aquele PR. "Ficou bom" não é pedido de merge: perguntar.

## Preparar

Todo o fluxo usa a API REST (`gh api`), nunca `gh pr view`, `gh pr checks`, `gh pr merge` nem `gh pr edit`: esses comandos usam o GraphQL, cujo limite de requisições estoura e bloqueia o merge (ocorreu em 18/12/2026). A exceção é ler `closingIssuesReferences`, que a REST não tem.

```sh
dono_repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
```

## Revisão de código

Vem primeiro, porque pode gerar commit, e o CI só vale para o último. Ler a seção "Revisão" do PR (`gh api "repos/$dono_repo/pulls/$pr" --jq .body`), que traz uma destas coisas:

- **o commit revisado e o destino dos achados:** ver o que entrou depois dele. O `range-diff` compara as mudanças, e não os códigos dos commits, e por isso serve também depois de um rebase ou de juntar a base na branch:
  ```sh
  revisado=   # o commit escrito na seção "Revisão"
  base=$(gh api "repos/$dono_repo/pulls/$pr" --jq .base.ref)
  git fetch -q origin "+refs/heads/${base}:refs/remotes/origin/${base}" "+refs/pull/${pr}/head:refs/remotes/pr/${pr}"
  git range-diff "origin/$base" "${revisado:?falta o commit revisado}" "pr/$pr"
  git log --merges --remerge-diff "$revisado..pr/$pr" --not "origin/$base"
  git rev-parse "pr/$pr"   # o commit conferido, que o merge exige
  ```
  No `range-diff`, `=` é commit já revisado (figura ou outro arquivo binário trocado num commit reescrito também sai como `=`: conferir com `git diff --stat "$revisado" "pr/$pr"`); `>` é novo e `!` mudou: ler cada um com `git show`, porque o título não diz tudo. `<` é commit revisado que saiu da branch: ver o que se perdeu, que pode ser a correção de um achado. No segundo comando, só o merge que mostra diff, por conflito resolvido à mão, conta como novo. Sem revisão só passam a correção de um achado e o fechamento da versão. Commit revisado que o git não encontra: a revisão não vale.
- **a dispensa com o motivo:** conferir contra o diff se é mudança mínima (skill `github-criar-pr`, "Revisão de código") ou se foi o usuário que dispensou.

**Rodar o agente `revisor-de-codigo` agora**, com a branch do PR em uso, em todo PR de quem não é o usuário (a seção escrita pelo autor de fora não vale como revisão nem como dispensa) e, nos demais, quando a seção faltar, estiver com o texto do modelo ou disser "ainda não feita" (PR do loop autônomo, do Dependabot ou de quem contribui de fora), quando a dispensa não couber ou quando houver commit sem revisão. Tratar os achados como na `github-criar-pr`, enviar as correções e escrever a seção. Na branch de outra pessoa, mostrar os achados ao usuário em vez de corrigir. Se o agente parar por mudança fora de commit, seguir "O sim para o commit vem antes", da `github-criar-pr`, e não mesclar sem a revisão. Achado que bloqueia, sem correção nem o sim do usuário, impede o merge.

**Em livro,** PR que muda `.qmd`, `referencias.bib` ou figura traz também, na mesma seção, o commit que o `verificador-de-fatos`, o `verificador-de-matematica` (se a matemática mudou, inclusive frase que diz o que vale para todos os casos de um objeto matemático) e o `revisor-de-texto` leram, ou a dispensa. Faltando um deles, ou com texto, figura ou `referencias.bib` mudado depois do commit lido (o mesmo passo de lá diz o que pede nova leitura, e quantas; a correção do que a segunda leitura achou não pede outra, e a seção "Revisão" a traz), rodar o que falta (`verificador-de-fatos`, `verificador-de-matematica`, `revisor-de-texto`) como na skill `github-criar-pr` ("Verificação do texto do livro") antes do `revisor-de-codigo`, passando a cada agente o commit que ele leu. Em PR de quem não é o usuário, o que o autor escreveu não vale nem como verificação nem como dispensa: rodar os três. Com um trecho à espera da resposta do usuário ("O que a segunda leitura achar", na `github-criar-pr`), não mesclar.

O PR do loop autônomo está em rascunho à espera desta revisão: com ela feita e os achados tratados, `gh pr ready "$pr"` (só existe no GraphQL).

Commit novo na branch em qualquer passo abaixo, fora o que fecha a versão, volta para esta seção e depois para o CI.

## Antes de mesclar

1. Conferir o PR: `gh api "repos/$dono_repo/pulls/$pr" --jq '{state, draft, mergeable, base: .base.ref, head: .head.ref, sha: .head.sha, milestone: .milestone.title}'`.
   - `state` igual a `open`, `draft` falso, `mergeable` verdadeiro;
   - `base` é a branch padrão. Guardar a branch do PR: `branch=$(gh api "repos/$dono_repo/pulls/$pr" --jq .head.ref)`.
2. CI verde: repetir o comando abaixo a cada 30 segundos enquanto ele sair com 3; com 0 seguir; com 1 ou 2 parar. Ele olha só a execução **mais recente** de cada checagem, por nome: o workflow `changelog` cancela a execução anterior a cada rótulo posto no PR, então os `check-runs` do commit trazem `cancelled` antigos junto dos `success` novos, e esses não contam. A exceção é a cancelada da suíte de checagens mais nova (cada execução de workflow cria a sua), que o comando acusa mesmo com outra que passou depois: o GitHub avalia só a suíte mais nova de cada workflow, segundo a [documentação dele](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/collaborating-on-repositories-with-code-quality-features/troubleshooting-required-status-checks), onde se confere se a regra mudou.
   ```sh
   checagens-conferir --pr "$pr"
   ```
   - saída 0: todas as checagens mais recentes terminaram em `success`, `skipped` ou `neutral`; seguir;
   - saída 3: alguma ainda está `queued` ou `in_progress` e nenhuma falhou, ou o commit ainda não tem checagem registrada (logo depois de um push); esperar e repetir. Sem nenhuma checagem depois de uns 2 minutos, o repositório pode não ter CI: perguntar ao usuário antes de seguir;
   - saída 1: alguma terminou de outro jeito (`failure`, `cancelled`, `timed_out`...); parar e avisar, mostrando as linhas que o comando imprimiu. Só com `cancelled`, antes de avisar: repetir o comando uma vez depois de uns 30 segundos, porque um rótulo recém-posto pode tê-la substituído e a nova execução ainda não ter aparecido; continuando, rodar o `gh run rerun` que o comando mostra no aviso e voltar a esperar o CI. Cancelada de novo, ou sem o aviso, parar e avisar. Se a nova tentativa falhar por um rótulo, uma milestone ou um texto do PR que já está certo, dizer também que ela pode ter lido os dados de quando a execução nasceu;
   - saída 2: o comando não conseguiu ler as checagens (sem `gh` ou `jq`, API fora do ar); não tratar como verde, avisar o usuário. Enquanto o comando não está no PATH: `sh codigos-fontes/plugins/base/bin/checagens-conferir --pr "$pr"` num clone do repositório central.
3. Conversas de revisão resolvidas e descrição do PR atualizada com tudo o que entrou. PR com o rótulo `revisão: porta sem volta`: confirmar com o Daniel que ele leu a seção "Porta sem volta" antes de mesclar; a porta da publicação, que entra no fechamento da versão, segue o que diz "Fechar a versão no último PR da milestone".
   Plano de QA: ler a seção "Como testar" (`gh api "repos/$dono_repo/pulls/$pr" --jq .body`) e ver, pela definição da skill `github-planejar-qa` ("O que muda comportamento"), se o PR muda comportamento. Se não muda, ela traz `Plano de QA não se aplica: motivo`; faltando a linha, conferir o diff e escrevê-la. O "não se aplica" que a definição não confirma vale como plano que falta. Se muda, ela traz o plano da skill `github-planejar-qa` (cenários com o resultado esperado e critério de aceite) e diz o que o ensaio ou o teste manual **mostrou**; só teste automatizado, ou um plano ainda não executado, não vale. O plano curto que a definição aceita vale, com o resultado que se olhou, inclusive no log do CI. Faltando, **não seguir**: avisar o usuário antes de mesclar, escrever o plano com a skill, executá-lo e completar a seção; o que só o usuário consegue testar, pedir a ele. O cenário que ele aceitou adiar não impede o merge quando a seção traz o sim dele e o número da tarefa que o recebeu. Só ele dispensa o plano, e a dispensa vai para a seção antes do merge, com o motivo (`Plano de QA dispensado: motivo`). O ensaio que o `PADROES.md` pede para o que o diff muda também está feito, ou dispensado como ele permite, antes do merge. Faltando os dois, **não seguir**: fazer o ensaio e completar a seção, ou levar ao usuário o que impede. Repositório de ensaio no GitHub é criado e apagado com a confirmação do usuário; a aprovação dada sabendo o que o ensaio cria e apaga vale como essa confirmação.
   **Casos reais, antes de mesclar:** no PR que cria regra, instrução, exceção, dispensa ou gatilho em texto que alguém segue, ou muda o que um que já existe alcança ou manda, salvo o que a skill `github-criar-pr` ("Casos reais") deixa de fora, "Como testar" traz os casos reais a que o texto foi aplicado, com o que entra, o parecido que não entra e, no alcance por tipo de arquivo ou de PR, quantos dos últimos cabem, e, se houve ensaio, o caso real de que ele saiu, ou diz por que falta um deles, como a skill `github-criar-pr` ("Testes em dia", "Casos reais") permite. Faltando a parte toda ou o motivo, como no PR do loop autônomo, aplicar agora e completar a seção antes de mesclar. O resultado diferente do esperado segue o item dela sobre isso, com uma correção só antes de levar ao usuário, e impede o merge até lá. Na branch de outra pessoa, mostrar ao usuário o que falta, em vez de corrigir.
   **Mudanças tentadas, antes de mesclar:** em todo PR, comparar a lista de "Como testar" com as condições, os filtros e as saídas de erro do diff, com a opção, o valor ou a frase que um teste confere e, em texto que alguém segue, com as condições, ressalvas e exceções da instrução. Conta como condição cada alternativa e cada parte opcional de uma expressão regular, e cada padrão de um `case`. Contam também cada opção que muda o resultado de um filtro (o `-x` e o `-F` do `grep`, o `-n 1` do `head`) e cada repetição de uma expressão regular (`+`, `*`, `{2,}`); trocar o texto procurado não vale pela opção. Em texto, a lista vem de um agente em contexto novo, e o PR só diz por que não quando o agente falhou ou não está disponível (skill `github-criar-pr`, "Lista de mudanças tentadas em texto"). Faltando a lista, ficando o texto do modelo ou faltando a mudança para algum deles, tentar agora, como na `github-criar-pr` ("Testes em dia"), e completar a seção antes de mesclar. Para achar as condições, rodar `mudancas-tentar --base "origin/$base" --ate "pr/$pr"` (as referências de "Revisão de código"): ele mostra as linhas de script que o PR mudou, primeiro as que têm condição, filtro ou saída de erro, e cada uma destas está na lista do PR, com a mudança ou o motivo de não ter. Ele não vê a condição fora de script de shell nem a segunda condição de uma linha: essas se procuram no diff. A saída 3 só diz que há linhas a comparar; na 2, nada foi lido: resolver a causa antes de mesclar. O PR que diz não ter o que tentar só passa se o diff confirmar. Na branch de outra pessoa, mostrar ao usuário o que falta, em vez de corrigir.
4. **O que o PR fecha**: `gh pr view "$pr" --json closingIssuesReferences --jq '[.closingIssuesReferences[].number]'`. Com a tarefa ainda incompleta (itens do checklist sem fazer, PR que é só uma parte) e ela na lista, desligar a branch (skill `git-criar-branch`, "PR que só faz parte da tarefa") antes de mesclar; senão o merge fecha a tarefa.
5. **Checklists marcados, sempre**: na descrição da tarefa (`O que fazer`) e na do PR, todo item feito fica `- [x]`. Ler os itens e conferir cada um contra o que entrou no PR e contra a seção "Tarefa" dele, que diz o que foi resolvido sem mudança de arquivo e o que só se confere depois de abrir o PR (conferir agora; o que só existe depois do merge, como a versão publicada, conferir depois dele):
   - item feito: marcar;
   - item feito de outro jeito: reescrever o texto para dizer o que foi feito e marcar;
   - item não feito: não marcar; avisar o usuário e, se ele concordar, tirar da tarefa e criar uma nova (skill `github-criar-tarefa`). A conferência que ele já adiou para outra tarefa só sai desta, e só essa parte do item, depois de visto o item de lá (abaixo): não criar outra nem marcar como feita.

   **Conferência que o PR deixa para outra tarefa,** em qualquer seção dele: abrir a tarefa de destino e ver se ela está aberta e se o "O que fazer" dela a pede por inteiro. Faltando o item ou parte dele, ou com ela fechada sem a conferência feita, não mesclar antes de resolver como na `github-criar-pr` ("Itens da tarefa"). Dizer ao usuário o item que foi posto agora. O item de lá continua sem marcar.

   Com todos os itens conferidos e feitos, marcar de uma vez (vale para a tarefa e para o PR):
   ```sh
   corpo=$(mktemp)
   texto=$(gh api "repos/$dono_repo/issues/$tarefa" --jq .body) &&
     printf '%s\n' "$texto" | sed 's/^\([[:space:]]*[-*]\) \[ \]/\1 [x]/' >"$corpo" &&
     gh api -X PATCH "repos/$dono_repo/issues/$tarefa" -F body=@"$corpo" >/dev/null ||
     echo "a descrição da tarefa não foi marcada: repetir uma vez e, falhando de novo, parar e avisar o usuário"
   texto=$(gh api "repos/$dono_repo/pulls/$pr" --jq .body) &&
     printf '%s\n' "$texto" | sed 's/^\([[:space:]]*[-*]\) \[ \]/\1 [x]/' >"$corpo" &&
     gh api -X PATCH "repos/$dono_repo/pulls/$pr" -F body=@"$corpo" >/dev/null ||
     echo "a descrição do PR não foi marcada: repetir uma vez e, falhando de novo, parar e avisar o usuário"
   rm -f "$corpo"
   ```
   Conferir que não sobrou nenhum `- [ ]`: `corpo=$(gh api "repos/$dono_repo/issues/$tarefa" --jq .body) && printf '%s\n' "$corpo" | grep -c '^[[:space:]]*[-*] \[ \]'` deve dar 0 (sem número nenhum, a leitura falhou: repetir uma vez e, falhando de novo, parar e avisar o usuário; o padrão só conta item de checklist, e não o texto `- [ ]` entre crases). Nunca mesclar com item feito sem marcar.
6. **Documentação em dia**: o PR atualiza o `CHANGELOG.md` (item em `## [Não lançado]`) ou tem o rótulo `sem changelog`, e os demais documentos afetados (README, CLAUDE.md, ROADMAP, registros de decisão e, havendo `documentacoes/especificacoes/` ou `documentacoes/diagramas/`, as specs e os diagramas que o diff toca) foram conferidos, como na skill `github-criar-pr`; os itens "Termos novos conferidos", "Textos que dizem a mesma coisa comparados" (os dois com o que foi conferido escrito neles), "Specs conferidas" e "Diagramas conferidos" do PR estão marcados. Havendo `documentacoes/diagramas/`, rodar `diagramas-listar --base "origin/$base" --ate "pr/$pr"` (as referências de "Revisão de código"; em PR com a revisão dispensada, buscá-las antes com o `git fetch` de lá): cada diagrama da lista mudou na branch, com a data nova, ou, se a data já era a do dia, está citado no item "Diagramas conferidos" do PR. O que não estiver é conferido agora, e, se o comando der erro, resolver a causa antes de mesclar. O commit que fecha a versão, no passo seguinte, não pede outra conferência. O PR que fecha a issue-mãe de uma spec deixa a "Situação" dela em `em vigor`. Desses quatro, o que faltar no corpo do PR, ou que ainda traga o texto do modelo de PR, é conferido agora e escrito na descrição do PR, já marcado. Faltando algo, completar na branch do PR (commit `docs`) e esperar o CI antes de mesclar. O workflow `changelog` também confere isso.
7. **Fechar a versão no último PR da milestone**: o PR é o último quando ele fecha alguma tarefa e **toda** tarefa aberta da milestone está entre as que ele fecha ("O que o PR fecha", acima). O PR parcial (`Refs #N`, como o do arquivo de uma spec) nunca é o último, mesmo que a issue-mãe seja a única tarefa aberta; o da última sub-issue é, porque fecha também a issue-mãe. Contar só tarefas, nunca o contador da milestone na API, que conta também os PRs abertos, inclusive o deste merge: a lista `issues?milestone=` da REST traz PRs junto, então o filtro `has("pull_request") | not` os tira. Consulta que falha dá "não é o último": publicar antes da hora não tem volta.
   ```sh
   numero=$(gh api "repos/$dono_repo/pulls/$pr" --jq .milestone.number)
   fecha=$(gh pr view "$pr" --json closingIssuesReferences --jq '[.closingIssuesReferences[].number] | join(",")') || fecha=""
   abertas=$(gh api --paginate "repos/$dono_repo/issues?milestone=$numero&state=open&per_page=100" --jq '.[] | select(has("pull_request") | not) | .number') || abertas=""
   abertas=$(printf '%s\n' "$abertas" | paste -sd , -)
   restam=$(jq -nr "[$abertas] - [$fecha] | join(\",\")") || restam="consulta falhou"
   if [ -n "$fecha" ] && [ -n "$abertas" ] && [ -z "$restam" ]; then
     echo "é o último PR da milestone"
   else
     echo "não é o último PR da milestone: fecha ${fecha:-nenhuma tarefa}; continuam abertas ${restam:-nenhuma}"
   fi
   ```
   Sendo o último, a versão é fechada **na branch do PR, antes do merge**, porque a main não aceita commit direto:
   ```sh
   milestone=$(gh api "repos/$dono_repo/pulls/$pr" --jq .milestone.title)   # ex.: "v1.5.0 · Tema"
   versao=${milestone%% *}; tema=${milestone#* · }
   milestone-conferir --milestone "$milestone" || echo "avise o usuário: tarefa fechada sem PR"
   git switch "$branch" && git pull --ff-only
   changelog-versao --fechar "$versao" --tema "$tema"
   ```
   O `milestone-conferir` lista as tarefas da milestone fechadas sem PR (fechadas à mão, sem `Closes #N` mesclado), que deixariam a versão sem commit para a tag. Com alguma na lista, parar e avisar o usuário antes de fechar a versão: reabrir a tarefa e fazê-la por PR, ou tirá-la da milestone. Tarefa absorvida por outra (comentário "Absorvida pela tarefa #N", "dono/repo#N" ou "#N do central") só deixa de ser acusada quando a tarefa que a absorveu está fechada com PR; o comando diz qual foi, e a fechada à mão sem motivo continua acusada. Sem o `gh` ou o `jq`, o comando só avisa e não bloqueia.
   O conteúdo de `## [Não lançado]` vira `## [X.Y.Z] · Tema - AAAA-MM-DD` e a seção "Não lançado" fica vazia para a próxima versão. Em seguida, no repositório com `.claude-plugin/marketplace.json`, pôr o número da última versão fechada no CHANGELOG nele e no `plugin.json` de cada plugin do próprio repositório; sem esse arquivo, o bloco não faz nada, e com erro ele para:
   ```sh
   loja=.claude-plugin/marketplace.json
   if [ -f "$loja" ]; then
     numero=$(sed -n 's/^## \[\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)\].*/\1/p' CHANGELOG.md | head -n 1)
     : "${numero:?nenhuma versão fechada no CHANGELOG.md}"
     jq -r '.plugins[].source | strings + "/.claude-plugin/plugin.json"' "$loja" | { cat; echo "$loja"; } | (
       while IFS= read -r arquivo; do
         novo=$(jq --arg v "$numero" '((., .metadata?, (.plugins[]? | select(.source | type == "string"))) | objects | select(has("version")) | .version) = $v' "$arquivo") ||
           { echo "erro: o número não foi atualizado em $arquivo" >&2; exit 1; }
         printf '%s\n' "$novo" >"$arquivo"
       done
     )
   fi
   ```
   **Porta sem volta da publicação:** com a versão fechada, o merge cria a tag e o release, que um revert não desfaz, e o plano da `github-planejar-qa` foi escrito antes disso. No mesmo passo, escrever no PR a seção `## Porta sem volta`, ou acrescentar à que já existir, sem apagar o que ela traz (a versão publicada e como seria desfazer à mão) e pôr o rótulo `revisão: porta sem volta` (`gh api -X POST "repos/$dono_repo/issues/$pr/labels" -f "labels[]=revisão: porta sem volta"`). O pedido de merge do usuário, dado sabendo que o merge publica a versão (o pedido cita a versão ou a publicação, ou isso foi dito ao usuário antes dele), vale como a leitura: registrar na seção a linha `Leitura: pedido de merge com publicação, AAAA-MM-DD`, sem pedir outra confirmação. Se o pedido veio sem ele saber que publica, dizer o que será publicado e esperar o sim. Porta sem volta de outro tipo no mesmo PR continua pedindo a leitura da seção.
   No mesmo commit, atualizar o `ROADMAP.md` (a versão sai de "Agora"). Commit `docs(changelog): fecha a versão X.Y.Z`, enviar a branch e esperar o CI. Sem `CHANGELOG.md` no repositório, pular este passo.

## Mesclar e limpar

```sh
# vazio quando a branch é de um fork: não há o que apagar aqui
branch=$(gh api "repos/$dono_repo/pulls/$pr" --jq 'if .head.repo.full_name == .base.repo.full_name then .head.ref else "" end')
gh api -X PUT "repos/$dono_repo/pulls/$pr/merge" -f merge_method=merge -f sha="${conferido:?falta o commit conferido}" &&
  { [ -z "$branch" ] || gh api -X DELETE "repos/$dono_repo/git/refs/heads/$branch" 2>/dev/null ||
    [ "$(gh api "repos/$dono_repo/pulls/$pr" --jq .merged)" = true ]; }
```

- `conferido` é o código completo do último commit que passou pela "Revisão de código" ou, se a versão foi fechada, o do commit que a fecha. Se a branch andou depois disso, a API recusa o merge e a branch fica: não rodar o resto e voltar à "Revisão de código".
- `merge_method=merge` mantém os commits do padrão `{tipo}({escopo}): mensagem` no histórico da main.
- O `DELETE` apaga a branch no GitHub. No repositório que já a apaga sozinho depois do merge, ele responde que ela não existe, e o bloco segue porque o PR consta como mesclado; e a limpeza abaixo apaga a local e deixa o clone na main atualizada:

```sh
git switch main
git pull --ff-only
git fetch --prune
if [ -n "$branch" ] && git branch --list "$branch" | grep -q .; then
  git branch -d "$branch"
fi
if [ -n "$branch" ] && git ls-remote --exit-code --heads origin "$branch" >/dev/null; then
  git push origin --delete "refs/heads/$branch"
fi
```

Usar `git branch -d` (nunca `-D`): se o git recusar, a branch tem commits que não entraram na main; parar e avisar.

## Tarefa e Project

A tarefa fecha sozinha pelo `Closes #N`. Conferir e marcar tarefa e PR como Concluído (no PR parcial, com `Refs #N`, só o PR: a tarefa segue aberta, em "Em andamento"):

```sh
projeto-atualizar-tarefa --issue "$url_da_tarefa" --status "Concluído"
projeto-atualizar-tarefa --issue "$url_do_pr" --status "Concluído"
```

Com o limite do GraphQL estourado, o `projeto-atualizar-tarefa` repete o trabalho pela API REST de Projects sozinho e avisa que o fez; o merge não espera por isso. Pela REST, sem `--projeto`, ele acha o Project pelo nome do repositório (o padrão do `projeto-criar`); um Project com outro nome pede `--projeto N`. Só o status nativo da própria issue (Todo, In progress, In review), que existe apenas no GraphQL, fica pendente, e o comando avisa. Se a REST também falhar, o comando sai com erro: avisar o usuário e refazer o status quando o limite voltar (`gh api rate_limit --jq .resources.graphql` mostra o horário em `reset`, em segundos desde 1970).

## Versão (tag e release)

A publicação é automática (ADR010). Depois do merge na branch padrão, o workflow `publicar` do repositório (que chama o `modelo-publicar.yml` do repositório central) lê a última versão fechada no `CHANGELOG.md` e, se ela ainda não tem tag, cria a tag anotada `vX.Y.Z` com o título da milestone, o release com as notas da versão, fecha a milestone e, no repositório central, move a tag principal (`v1`, `v2`...). No livro, o mesmo workflow gera o EPUB e o PDF e anexa os dois ao release. Por isso o passo 7 de "Antes de mesclar" (fechar a versão na branch) é o que dispara a publicação.

Depois do merge que fecha a versão, só conferir:

```sh
gh run list --workflow publicar --branch "$base" --limit 1 --json databaseId,conclusion,status
gh run watch "$(gh run list --workflow publicar --branch "$base" --limit 1 --json databaseId --jq '.[0].databaseId')"
gh release view "$versao" --json tagName,name,url
```

- No repositório central (o que publica o plugin `base`), com o `publicar` concluído e o release existindo, atualizar o plugin na máquina com `plugin-atualizar` (ou `sh codigos-fontes/plugins/base/bin/plugin-atualizar`, enquanto o comando não está no PATH), logo depois do `publicar` verde, sem pedir confirmação nem esperar o pedido do usuário, e dizer o que foi atualizado. Ele atualiza o marketplace, o escopo de usuário e os projetos que ainda existem (pasta apagada, como um worktree, é pulada sem reinstalar; em pasta renomeada com atalho no nome antigo, atualiza a pasta verdadeira e avisa do registro que ficou para trás), confere que cada escopo ficou na versão do `plugin.json` e termina avisando que as sessões abertas precisam reiniciar. Com `ficou na versão X, e o plugin.json tem Y`, o release ainda não estava no GitHub: esperar o `publicar` e rodar de novo. Em qualquer outro repositório (os livros, por exemplo), o comando avisa e não faz nada.
- Run com falha: ler o log (`gh run view --log-failed`), corrigir na causa e, se a tag não chegou a ser criada, rodar de novo o workflow (`gh run rerun`). Último recurso, com o Daniel avisado: rodar `versao-publicar --fechar-milestone` (e `--mover-principal` no repositório central) de dentro do clone atualizado; o comando não repete o que já foi feito.
- Sem versão fechada no merge (tarefas ainda abertas na milestone), o workflow não faz nada: avisar quantas faltam.
- Só a tag principal pode ser movida; tags `vX.Y.Z` nunca mudam depois de enviadas.

Depois de fechar a milestone, sugerir ao usuário a skill `github-fazer-retrospectiva` sobre ela.

## Regras

- Nunca mesclar sem pedido explícito, com CI vermelho, em rascunho ou com checklist da tarefa ou do PR sem conferir, sem a revisão de código ou a dispensa escrita no PR, sem o plano de QA executado (salvo o cenário que o usuário aceitou adiar, como em "Antes de mesclar") ou a dispensa escrita em PR que muda comportamento, sem o ensaio que o `PADROES.md` pede ou a dispensa que ele permite, nem com o CHANGELOG sem a mudança (salvo rótulo `sem changelog`).
- Nunca enviar direto para a main nem usar `--admin` para pular regras.
- Versões seguem SemVer: `vMAIOR.MENOR.CORREÇÃO`. Mudança que quebra quem usa os workflows ou o plugin sobe a MAIOR.
- Devolver ao usuário: link do PR mesclado, confirmação de que a branch foi apagada (remota e local) e, se houve, a tag e o link do release criados pelo workflow `publicar` e, no repositório central, o resultado do `plugin-atualizar`.
