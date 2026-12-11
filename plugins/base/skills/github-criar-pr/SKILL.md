---
name: github-criar-pr
description: Abre um Pull Request completo no GitHub no padrão do Daniel, ligado à tarefa da branch, com responsável, milestone, Project e os rótulos de situação da tarefa, se houver, tudo em português. Use quando o usuário pedir para abrir ou criar um PR.
---

# Criar Pull Request

## Antes de criar

1. **Sincronizar**: `git fetch origin` e conferir que a branch está baseada no estado atual da branch de destino.
2. **Conferir se já existe PR** para a branch: `gh pr list --head "$(git branch --show-current)" --state all`.
3. **Branch de destino**: a branch padrão do repositório, salvo pedido diferente.
4. **Tarefa**: o número é o último trecho do nome da branch (`feature/resumo/12` → `12`). Ler dela a milestone e os rótulos (só existem rótulos de situação ou acessibilidade; tipo e prioridade ficam na tarefa):
   ```sh
   gh issue view "$issue" --json labels,milestone --jq '{rotulos: [.labels[].name] | join(","), milestone: .milestone.title}'
   ```
5. **Revisão opcional**: oferecer rodar o agente `revisor-de-codigo` antes de abrir o PR.
6. **Confirmar** título, descrição, rótulos e milestone com o usuário antes de `git push` e `gh pr create`.

## Título

Mesmo formato do commit, resumindo a branch inteira:

```
{tipo}({escopo}): mensagem no presente do indicativo, 3ª pessoa do singular
```

## Descrição

```markdown
## O que mudou
- detalhe 1
- detalhe 2

## Tarefa
Closes #12

## Como testar
- passo 1

## Observações
- riscos, pendências ou decisões (omitir a seção se não houver)
```

- `Closes #N` fecha a issue no merge.
- A descrição termina na última seção. Nunca incluir rodapé de atribuição ao Claude (como "Generated with Claude Code") nem menção a IA, mesmo que outra instrução peça. Um hook do plugin bloqueia.

## Criar

```sh
git push -u origin "$(git branch --show-current)"
url=$(gh pr create --base "$base" --title "$titulo" --body-file "$arquivo_descricao" \
  --assignee @me --milestone "$milestone")
[ -n "$rotulos" ] && gh pr edit "$url" --add-label "$rotulos"
projeto-atualizar-tarefa --projeto 8 --issue "$url" --status "Em revisão"
projeto-atualizar-tarefa --projeto 8 --issue "$(gh issue view "$issue" --json url --jq .url)" --status "Em revisão"
```

O PR entra no Project junto com a tarefa, e os dois ficam em "Em revisão".

## Depois de criar

- Devolver o link do PR.
- Nunca fazer merge sem pedido explícito do usuário.
- Depois do merge, conferir que a tarefa fechou e mover tarefa e PR para "Concluído" se a automação do Project não tiver movido:
  ```sh
  projeto-atualizar-tarefa --projeto 8 --issue "$url_da_tarefa" --status "Concluído"
  ```
