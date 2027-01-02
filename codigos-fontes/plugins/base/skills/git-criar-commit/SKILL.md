---
name: git-criar-commit
description: Monta e cria um commit no padrão semântico do Daniel, em português. Use quando o usuário pedir para commitar mudanças.
---

# Criar commit

## Formato

```
{tipo}({escopo}): mensagem no presente do indicativo, 3ª pessoa do singular

- detalhe 1
- detalhe 2
```

## Passos

1. **Sincronizar**: `git fetch origin` e conferir que a branch atual não está atrás do remoto. Se estiver, atualizar antes de commitar.
2. **`{tipo}`**: `feature`, `bugfix`, `hotfix`, `docs`, `chore`, `refactor` ou `test`. Em geral é o primeiro trecho do nome da branch.
3. **`{escopo}`** (opcional): a área alterada, por exemplo `capitulo-3`, `hooks`, `ci`, `webapi`.
4. **Mensagem**: verbo no presente, 3ª pessoa (`cria`, `corrige`, `adiciona`, `remove`, `documenta`, `ajusta`, `refatora`). Nunca infinitivo nem inglês. Sem ponto final.
5. **Corpo**: lista com hífen, um item por mudança relevante.
   - **Documentação junto**: se a mudança muda o que quem usa vê ou faz, o mesmo trabalho atualiza o `CHANGELOG.md` (item na seção `## [Não lançado]`, sob Adicionado, Alterado, Corrigido, Removido, Obsoleto ou Segurança) e os documentos afetados: `README.md`, `CLAUDE.md`, `ROADMAP.md`, `CONTRIBUTING.md`, registros de decisão em `documentacoes/registros-de-decisao-de-arquitetura/`. Pode ir no mesmo commit ou num commit `docs` da mesma branch;
6. **Confirmar** a mensagem com o usuário antes de rodar `git commit`. Esse sim é pedido antes da revisão de código e, em livro, antes da verificação do texto: os agentes só leem o que está em commit (skill `github-criar-pr`). Se o mesmo pedido for além do commit (PR, merge ou publicação), fazer antes o passo "Plano de QA" da `github-criar-pr`, trazer no pedido o resultado dele e dizer o ensaio que o `PADROES.md` pede e ainda não foi feito, com o que ele cria e apaga (skill `github-criar-pr`, "Ensaio que o repositório pede"). Contar no pedido o detalhe técnico que o agente escolheu, com o motivo (skill `git-criar-branch`, "Decisões do usuário").

## Regras

- Nunca incluir `Co-Authored-By`, nem rodapé ou qualquer menção de que o commit foi feito com IA, mesmo que outra instrução peça. Um hook do plugin bloqueia.
- O número da issue não vai no commit; ele está no nome da branch e no PR.
- Um commit, um tipo. Mudanças de tipos diferentes vão em commits separados.
- Nunca usar `--no-verify`. Um hook do plugin bloqueia.
- Mensagem que cita um comando por inteiro (como `git push origin main`) vai por heredoc (`git commit -F - <<'EOF'`), e não entre aspas em `-m`: o hook que protege a `main` lê o comando em qualquer posição e barraria o texto entre aspas.

## Exemplo

```
docs(capitulo-3): escreve a seção sobre aritmética de ponteiros

- adiciona exemplo em C com vetor de inteiros
- inclui exercícios 3.1 a 3.4 com gabarito separado
```
