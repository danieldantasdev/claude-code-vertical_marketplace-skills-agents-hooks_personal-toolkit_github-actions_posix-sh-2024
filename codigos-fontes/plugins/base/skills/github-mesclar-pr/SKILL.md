---
name: github-mesclar-pr
description: Mescla um Pull Request no padrão do Daniel e fecha o ciclo - apaga a branch (remota e local), atualiza a main local, marca tarefa e PR como Concluído e, quando a milestone termina, cria a tag de versão, o release e fecha a milestone. Use só quando o usuário pedir explicitamente para mesclar, fazer merge ou fechar um PR.
---

# Mesclar Pull Request

Só rodar com pedido explícito do usuário para mesclar aquele PR. "Ficou bom" não é pedido de merge: perguntar.

## Antes de mesclar

1. Conferir o PR: `gh pr view "$pr" --json state,mergeable,isDraft,baseRefName,headRefName,milestone,closingIssuesReferences`.
   - estado `OPEN`, não rascunho, `mergeable` igual a `MERGEABLE`;
   - `baseRefName` é a branch padrão.
2. CI verde: `gh pr checks "$pr"`. Com checagem falhando ou pendente, parar e avisar.
3. Conversas de revisão resolvidas e descrição do PR atualizada com tudo o que entrou. PR com o rótulo `revisão: porta sem volta`: confirmar com o Daniel que ele leu a seção "Porta sem volta" antes de mesclar.
4. **Checklists marcados, sempre**: na descrição da tarefa (`O que fazer`) e na do PR, todo item feito fica `- [x]`. Ler os itens e conferir cada um contra o que entrou no PR:
   - item feito: marcar;
   - item feito de outro jeito: reescrever o texto para dizer o que foi feito e marcar;
   - item não feito: não marcar; avisar o usuário e, se ele concordar, tirar da tarefa e criar uma nova (skill `github-criar-tarefa`).

   Com todos os itens conferidos e feitos, marcar de uma vez (vale para a tarefa e para o PR):
   ```sh
   corpo=$(mktemp)
   gh issue view "$tarefa" --json body --jq .body | sed 's/^\([[:space:]]*[-*]\) \[ \]/\1 [x]/' >"$corpo"
   gh issue edit "$tarefa" --body-file "$corpo"
   gh pr view "$pr" --json body --jq .body | sed 's/^\([[:space:]]*[-*]\) \[ \]/\1 [x]/' >"$corpo"
   gh pr edit "$pr" --body-file "$corpo"
   rm -f "$corpo"
   ```
   Conferir que não sobrou nenhum `- [ ]`: `gh issue view "$tarefa" --json body --jq .body | grep -c '\[ \]'` deve dar 0. Nunca mesclar com item feito sem marcar.
5. **Documentação em dia**: o PR atualiza o `CHANGELOG.md` (item em `## [Não lançado]`) ou tem o rótulo `sem changelog`, e os demais documentos afetados (README, CLAUDE.md, ROADMAP, registros de decisão) foram conferidos, como na skill `github-criar-pr`. Faltando algo, completar na branch do PR (commit `docs`) e esperar o CI antes de mesclar. O workflow `changelog` também confere isso.
6. **Fechar a versão no último PR da milestone**: se este PR fecha a última tarefa aberta da milestone (`open_issues` igual a 1 e a tarefa do PR é dessa milestone), a versão é fechada **na branch do PR, antes do merge**, porque a main não aceita commit direto:
   ```sh
   milestone=$(gh pr view "$pr" --json milestone --jq .milestone.title)   # ex.: "v1.5.0 · Tema"
   versao=${milestone%% *}; tema=${milestone#* · }
   git switch "$branch" && git pull --ff-only
   changelog-versao --fechar "$versao" --tema "$tema"
   ```
   O conteúdo de `## [Não lançado]` vira `## [X.Y.Z] · Tema - AAAA-MM-DD` e a seção "Não lançado" fica vazia para a próxima versão. No mesmo commit, atualizar o `ROADMAP.md` (a versão sai de "Agora"). Commit `docs(changelog): fecha a versão X.Y.Z`, enviar a branch e esperar o CI. Sem `CHANGELOG.md` no repositório, pular este passo.

## Mesclar e limpar

```sh
branch=$(gh pr view "$pr" --json headRefName --jq .headRefName)
gh pr merge "$pr" --merge --delete-branch
```

- `--merge` mantém os commits do padrão `{tipo}({escopo}): mensagem` no histórico da main.
- `--delete-branch` apaga a branch no GitHub e a local, e deixa o clone na main atualizada. Conferir e completar a limpeza:

```sh
git switch main
git pull --ff-only
git fetch --prune
git branch --list "$branch" | grep -q . && git branch -d "$branch"
git ls-remote --exit-code --heads origin "$branch" >/dev/null && git push origin --delete "$branch"
```

Usar `git branch -d` (nunca `-D`): se o git recusar, a branch tem commits que não entraram na main; parar e avisar.

## Tarefa e Project

A tarefa fecha sozinha pelo `Closes #N`. Conferir e marcar tarefa e PR como Concluído:

```sh
projeto-atualizar-tarefa --issue "$url_da_tarefa" --status "Concluído"
projeto-atualizar-tarefa --issue "$url_do_pr" --status "Concluído"
```

## Versão (tag e release)

Cada milestone é uma versão: o título começa por `vX.Y.Z` (ex.: `v1.0.0 · Estrutura inicial`). Quando o merge fecha a última tarefa aberta da milestone:

```sh
milestone=$(gh pr view "$pr" --json milestone --jq .milestone.title)
numero=$(gh api "repos/{owner}/{repo}/milestones?state=open" --jq ".[] | select(.title == \"$milestone\") | .number")
abertas=$(gh api "repos/{owner}/{repo}/milestones/$numero" --jq .open_issues)
versao=${milestone%% *}
```

Se `abertas` for 0:

1. Tag anotada na main, em português:
   ```sh
   git tag -a "$versao" -m "$milestone"
   git push origin "$versao"
   ```
2. Release com as notas da versão tiradas do `CHANGELOG.md` (a lista de PRs gerada pelo GitHub vem logo abaixo):
   ```sh
   notas=$(mktemp)
   changelog-versao --notas "$versao" >"$notas" 2>/dev/null || : >"$notas"
   gh release create "$versao" --title "$milestone" --notes-file "$notas" --generate-notes --verify-tag
   rm -f "$notas"
   ```
   Sem a versão no CHANGELOG (repositório sem o arquivo), o release fica só com as notas geradas.
3. Repositório com workflows reutilizáveis (algum `.github/workflows/*.yml` com `workflow_call`): mover a tag da versão principal (`v1`, `v2`...), que é a referência usada pelos outros repositórios (`uses: ...@v1`):
   ```sh
   principal=${versao%%.*}
   git tag -fa "$principal" -m "$milestone" && git push origin "refs/tags/$principal" --force
   ```
   Só a tag principal pode ser movida; tags `vX.Y.Z` nunca mudam depois de enviadas.
4. Fechar a milestone: `gh api -X PATCH "repos/{owner}/{repo}/milestones/$numero" -f state=closed`.

Com tarefas ainda abertas na milestone, não criar tag: avisar quantas faltam.

Depois de fechar a milestone, sugerir ao usuário a skill `github-fazer-retrospectiva` sobre ela.

## Regras

- Nunca mesclar sem pedido explícito, com CI vermelho, em rascunho ou com checklist da tarefa ou do PR sem conferir, nem com o CHANGELOG sem a mudança (salvo rótulo `sem changelog`).
- Nunca enviar direto para a main nem usar `--admin` para pular regras.
- Versões seguem SemVer: `vMAIOR.MENOR.CORREÇÃO`. Mudança que quebra quem usa os workflows ou o plugin sobe a MAIOR.
- Devolver ao usuário: link do PR mesclado, confirmação de que a branch foi apagada (remota e local) e, se houve, a tag e o link do release.
