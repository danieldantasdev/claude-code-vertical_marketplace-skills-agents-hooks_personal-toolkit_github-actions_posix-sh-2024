---
name: github-adotar-repositorio
description: Leva um repositório que já existe ao padrão do Daniel (arquivos do kit, rótulos, Project, proteção da main), mostrando antes o que falta e o que difere e sem sobrescrever nada sem pergunta. Use quando o usuário pedir para adotar o padrão, aplicar o kit ou padronizar um repositório existente.
---

# Adotar um repositório existente

Repositório novo é com a skill `github-criar-repositorio`. Aqui o repositório já tem código e história: nada é sobrescrito sem o usuário escolher, e nada muda antes de ele confirmar o plano.

As variáveis do shell não passam de uma chamada para outra: repetir em cada bloco as atribuições que ele usa, com os valores já obtidos.

```sh
kit_dir="${CLAUDE_PLUGIN_ROOT}/skills/github-criar-repositorio"
adotar="${CLAUDE_PLUGIN_ROOT}/skills/github-adotar-repositorio"
```

## 1. Conhecer o repositório

1. Dentro do clone, com a árvore limpa (`git status`) e a branch padrão atualizada. Com mudança não commitada, parar e avisar.
2. **Tipo:** `sh "$adotar/adotar-arquivos.sh" tipo .` lista os indícios. Propor o tipo e **esperar a confirmação**. Sem indício ou com mais de um, perguntar, oferecendo também "nenhum" (só o modelo comum, com `tipo=""`).
3. Ler do GitHub os dados:
   ```sh
   gh repo view --json name,nameWithOwner,description,visibility,projectsV2
   ```
   `nome` é o `name` (sem o dono); `repo` é o `nameWithOwner`. Sem descrição, perguntar uma.
4. **Montar o kit** numa pasta temporária e anotar o caminho. A licença é a padrão da criação (público de código: `agpl-3.0`; privado ou livro: `reservados`). Com GitHub Project, passar o número em `--projeto`:
   ```sh
   kit=$(mktemp -d); echo "$kit"
   sh "$kit_dir/montar-kit.sh" --destino "$kit" --tipo "$tipo" --licenca "$licenca" --nome "$nome" --descricao "$descricao" --projeto "$projeto"
   ```
   Sem Project ainda, omitir `--projeto`.

## 2. Mostrar o plano, sem mudar nada

```sh
sh "$adotar/adotar-arquivos.sh" plano . "$kit"
sh "$adotar/adotar-arquivos.sh" publicar .
sh "$adotar/adotar-github.sh" "$repo" "${tipo:-sem-tipo}"
```

Mostrar: o que será criado, o que difere, o que está bloqueado (e por quê), o que já está igual (só a contagem) e o que falta no GitHub. Com os três comandos sem nada a mudar, dizer que o repositório já está no padrão, oferecer o diagnóstico (seção 6) e parar.

**`risco vX.Y.Z`:** o merge com o `publicar.yml` criaria essa tag e o release com o código atual, o que um revert não desfaz. Deixar `.github/workflows/publicar.yml` de fora, salvo se o usuário pedir para incluir; incluído, o PR leva o rótulo `revisão: porta sem volta` e a seção "Porta sem volta". Nunca criar tags antigas nem reescrever o CHANGELOG.

## 3. Decidir os arquivos

- Em `difere`, **um arquivo por vez**: mostrar a diferença (`diff`) e perguntar **manter** (padrão), **juntar** ou **substituir**.
  - juntar: acrescentar ao arquivo do repositório só o que falta do kit, sem apagar linha dele, mostrar o resultado e gravar com a confirmação;
  - `LICENSE`: só manter ou substituir; trocar licença é porta sem volta.
- `LICENSE` em `criar`: **perguntar antes**, com a licença proposta; escolher licença é porta sem volta.
- `bloqueado`: não copiar; dizer o caminho.

## 4. Tarefa, branch e arquivos

Depois do plano confirmado:

1. Tarefa `chore: adota o padrão do kit`, pela skill `github-criar-tarefa`, com o plano em "O que fazer". A milestone é a versão seguinte à última tag; sem tag, `v0.1.0 · Adoção do padrão`. Sem GitHub Project, criar antes com `projeto-criar --repo "$repo"` (entra no plano confirmado) e **montar o kit de novo** com `--projeto`, para o `CLAUDE.md` sair com o número.
2. Branch pela skill `git-criar-branch`.
3. Copiar:
   ```sh
   sh "$adotar/adotar-arquivos.sh" criar . "$kit" <caminhos em criar, menos os recusados>
   sh "$adotar/adotar-arquivos.sh" substituir . "$kit" <caminhos que o usuário mandou substituir>
   ```
4. Com o `.githooks/pre-push` presente: `git config core.hooksPath .githooks`, salvo se o repositório já usar outro `core.hooksPath` ou hooks próprios em `.git/hooks`; nesse caso, perguntar.
5. **Marcadores:** preencher só o que der para conferir. Comando de build ou teste só entra depois de rodado com sucesso; o resto fica `(preencher` e vira item da tarefa.
6. CHANGELOG ("Não lançado"), commit pela skill `git-criar-commit` e PR pela skill `github-criar-pr`, cada um com a confirmação do usuário. Sem merge sem pedido.

## 5. Configurações do GitHub

Não passam por PR: valem na hora.

- **Uma lista, um sim:** rótulos que faltam (`sh "$kit_dir/aplicar-rotulos.sh" --manter-extras "$repo" "${tipo:-sem-tipo}"`, que não altera os existentes), apagar a branch depois do merge (`gh repo edit "$repo" --delete-branch-on-merge`), alertas do Dependabot (`gh api -X PUT "repos/$repo/vulnerability-alerts"`) e, com menos de 20 tópicos, a lista proposta (`aplicar-topicos.sh`, que substitui todos: incluir os atuais).
- **À parte, proteção da `main`** (`sh "$kit_dir/aplicar-protecao.sh" "$repo"`): avisar que o push direto deixa de funcionar, inclusive o de automação.
- **À parte, rótulos fora do padrão:** mostrar os `rotulo-fora`. Só com um sim, rodar o `aplicar-rotulos.sh` sem `--manter-extras`, que apaga os que não marcam nenhuma tarefa nem PR.

## 6. Oferecer o diagnóstico

A adoção arruma o kit, não o código. Depois do PR, ou quando o repositório já está no padrão, oferecer o agente `diagnosticador-de-repositorio` para comparar o código com o `PADROES.md` e propor tarefas. Só rodar se o usuário aceitar, depois de perguntar o alcance (uma área, qual, ou o repositório inteiro), e passar o alcance no pedido ao agente. Com o PR ainda aberto, o `PADROES.md` só existe na branch da adoção: rodar nela.

## Regras

- Nada é criado, copiado ou configurado antes da confirmação do plano.
- Nunca sobrescrever arquivo sem o usuário escolher.
- Não mudar visibilidade, não mover código de pasta, não criar tags e não mesclar.
- Rodar de novo num repositório já adotado não muda nada: o que foi mantido aparece em `difere`, e manter é o padrão.
