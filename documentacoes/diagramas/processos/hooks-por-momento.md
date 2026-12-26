# Hooks por momento

- **Pergunta que responde:** que hook roda em que momento, e o que cada um bloqueia ou avisa?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/hooks/`, `codigos-fontes/plugins/base/modelos/comum/.githooks/pre-push`
- **Última conferência:** 2026-12-26

```mermaid
flowchart LR
    sessao(["Início da sessão<br/>SessionStart"]) --> ativar["ativar-githooks.sh<br/>liga o .githooks com core.hooksPath,<br/>se existir e ainda não houver outro"]
    comando(["Antes de cada comando Bash<br/>do agente, PreToolUse"]) --> coautor["bloquear-co-authored-by<br/>só em git commit: linha Co-Authored-By"]
    comando --> rodape["bloquear-rodape-no-pr<br/>rodapé de atribuição em commit,<br/>PR, issue ou comentário"]
    comando --> noverify["bloquear-no-verify<br/>commit ou push que pulam<br/>as verificações do git"]
    comando --> token["bloquear-token-em-commit<br/>só em git commit: token do GitHub<br/>no comando ou nas mudanças"]
    comando --> pushmain["bloquear-push-na-main<br/>push direto, forçado ou exclusão da main,<br/>inclusive pela API, e mudança do hooksPath"]
    comando --> aviso["avisar-skill-nao-chamada<br/>só avisa: commit, PR ou merge<br/>sem a skill do passo"]
    pushgit(["git push, dentro ou fora<br/>do Claude Code"]) --> prepush[".githooks/pre-push<br/>recusa push direto, forçado<br/>e exclusão da main"]
    ativar -.->|"garante que vale em qualquer clone"| prepush

    classDef agente fill:#eef
    class coautor,rodape,noverify,token,pushmain,aviso agente
```

**Legenda:** as caixas azuis são os seis hooks do plugin `base` que olham comandos e rodam só quando é o agente quem executa o comando; o `pre-push` é um hook do git, versionado no repositório, que vale para qualquer pessoa ou ferramenta. Cada hook de comando reconhece a chamada de `git` ou `gh` no texto do comando, sem o corpo dos heredocs que só escrevem um arquivo (um diagrama que cita esses comandos não bloqueia), mas a mensagem de um commit real, mesmo num heredoc, continua sendo lida inteira. Um `echo` que cita o comando ainda é lido como se fosse a chamada. O `bloquear-push-na-main` reconhece o `git` e o `gh` em qualquer posição do comando (depois de `env`, `if`, `sh -c`, `$(...)` ou `xargs`, por exemplo), e por isso também barra um texto entre aspas que traga o comando completo; mensagem de commit e descrição de PR com esse texto vão por heredoc ou `--body-file`. Ele também barra o push com `refs/heads/main`, com a branch entre aspas, com `--mirror` ou `--all` e a exclusão pela API em qualquer ordem dos argumentos; o nome da branch montado por variável ou por curinga, e a quebra de linha no meio dos argumentos, ficam por conta do `pre-push` e do ruleset. No push sem a branch escrita, ele olha a branch do repositório que o comando aponta por `cd`, `pushd`, `git -C` ou `--git-dir`, e não só o da conversa; o `bloquear-token-em-commit` procura o token nesse mesmo repositório. Quando não dá para saber qual é (caminho com variável, crases ou curinga, `cd -`, `popd`, `GIT_DIR`, `GIT_WORK_TREE` ou pasta que ainda não existe), os dois deixam passar: no push resta a mesma proteção do `pre-push` e do ruleset, e no token, nenhuma. O `avisar-skill-nao-chamada` é o único que não barra: ele lê o arquivo da conversa e avisa quando a skill do passo não foi chamada desde a criação da branch ou o último resumo automático, e o aviso chega ao agente junto do resultado do comando. Dentro de um agente ele não diz nada. A criação de branch só é ignorada quando dá para provar que foi em outro repositório: o nome está escrito no comando e não é branch nem aparece no reflog do repositório do passo (o da conversa e os citados por `cd` ou `git -C`). Limites dele: o commit feito num repositório de ensaio é cobrado como os outros; a criação feita fora ainda recomeça a contagem quando o nome vem de variável, quando é por `git worktree add`, quando o nome também existe aqui, quando o caminho do comando não está escrito por inteiro ou não leva a um repositório, e quando o passo aponta o repositório de outro jeito (`-R`, `GH_REPO`, a URL do PR, `gh api`, `--git-dir`, `pushd`, `cd` entre aspas ou crases). No sentido contrário, ele ainda pode calar sem razão quando a branch foi criada aqui num worktree já removido e apagada depois. Outros limites: o caminho da API montado com outro `gh` dentro (`repos/$(gh repo view ...)/pulls/3/merge`) não é reconhecido; e, como o Claude Code grava a conversa com algum atraso, o comando que vem logo depois da skill pode receber um aviso a mais. Todos falham aberto quando falta o `jq`. A seta tracejada mostra por que o `SessionStart` existe: sem ele, o `core.hooksPath` não estaria ligado num clone novo. Ficou de fora o que os hooks dizem ao agente na mensagem de bloqueio, que aponta a skill certa (por exemplo, `git-criar-commit`).
