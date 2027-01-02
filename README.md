# claude-code-vertical

Fonte canônica pessoal do Claude Code: tudo o que vale para todos os meus projetos fica aqui, versionado, e os projetos consultam este repositório em vez de copiar regras.

| Pasta | O que é | Como chega aos projetos |
| --- | --- | --- |
| `.claude-plugin/marketplace.json` | Marketplace `danieldantasdev` | `claude plugin marketplace add` (uma vez por máquina) ou `extraKnownMarketplaces` no `.claude/settings.json` do projeto |
| `codigos-fontes/plugins/base` | Skills, agente e hooks usados em todo projeto | Plugin `base@danieldantasdev` |
| `codigos-fontes/claude-md/CLAUDE.md` | Regras globais | Link simbólico em `~/.claude/CLAUDE.md`, criado pelo `codigos-fontes/instalar.sh` |
| `.github/workflows/modelo-*.yml` | Workflows reutilizáveis do GitHub Actions (o prefixo `modelo-` os separa dos workflows deste repositório) | `uses: danieldantasdev/<este-repositório>/.github/workflows/modelo-<nome>.yml@v2` |
| `codigos-fontes/plugins/base/modelos` | Modelos de repositório: `comum/`, a base de todo repositório, e um por tipo (`backend/dotnet`, `frontend/node`, `livro/quarto`), copiado por cima dela | Copiados pela skill `github-criar-repositorio` |
| `codigos-fontes/testes-de-livro` | Scripts de teste dos livros: as regras de arquitetura (`regra-01` a `regra-10`) e os executores dos três tipos de teste (`executar-todos.sh`), mais as conferências de texto (`conferir/conferir-*.sh`, com o `executar-conferencias.sh`), o `ajustar-epub.sh`, o `gerar-capa.sh` (a fonte única do script que gera a capa do livro, digital e impressa, com a pasta da capa como argumento; o modelo `livro/quarto` já traz uma cópia, e a regra 9 confere no livro se ela continua igual), o `modelo-da-capa.svg`, o `modelo-da-contracapa.svg` e o `modelo-da-capa-aberta.svg` (os modelos de que saem as sete peças da capa; o modelo `livro/quarto` traz os três, o primeiro com o nome `modelo.svg`, com a fonte e o `dados.env` por preencher), o `gerar-figura.sh` (o PNG de uma figura a partir do SVG, só no macOS, com a pasta das figuras como argumento), o `renderizar-diagramas.sh` e o `verificar-links.sh`, que confere os links do `referencias.bib` | Chamados pelo `modelo-testes-livro.yml`; na máquina local, `sh codigos-fontes/testes-de-livro/executar-todos.sh <raiz-do-livro>` |
| `codigos-fontes/conta/configurar-conta.sh` | Tipos e campos de issue da conta, em português | Roda uma vez por conta e de novo quando entra um campo novo (idempotente) |
| `testes/unitarios`, `testes/integracoes`, `testes/arquiteturas` | Testes dos hooks e comandos, da criação de repositório (simulada) e das regras de organização | CI deste repositório |
| `documentacoes` | Registros de decisão de arquitetura, glossário, specs (`documentacoes/especificacoes/`) e diagramas de arquitetura (`documentacoes/diagramas/`) | Leitura |
| `PADROES.md` | Régua de qualidade e regras do código deste repositório | Leitura; o `revisor-de-codigo` confere o diff contra ele |

Na raiz ficam só `codigos-fontes/`, `documentacoes/` e `testes/`, além dos arquivos `.md`, da licença, do `.github`, do `.claude-plugin` (o Claude Code exige o `marketplace.json` na raiz) e dos arquivos de configuração. Os repositórios criados pela skill `github-criar-repositorio` seguem a mesma organização (ADR002).

## Instalar numa máquina

```sh
gh repo clone danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024
cd claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024
sh codigos-fontes/instalar.sh
```

Ou, só o plugin, de dentro do Claude Code:

```
/plugin install base --marketplace danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024
```

Para atualizar: `git pull` no clone (regras globais; depois de uma mudança de pasta, rodar o `codigos-fontes/instalar.sh` de novo para refazer o link do CLAUDE.md) e `claude plugin marketplace update danieldantasdev` (plugins).

## Usar num projeto

Projetos criados pela skill `github-criar-repositorio` já vêm prontos. Num projeto existente, a skill `github-adotar-repositorio` leva o repositório ao padrão. Só para o plugin, criar `.claude/settings.json`:

```json
{
  "extraKnownMarketplaces": {
    "danieldantasdev": {
      "source": {
        "source": "github",
        "repo": "danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024"
      }
    }
  },
  "enabledPlugins": {
    "base@danieldantasdev": true
  }
}
```

O Claude Code só aplica esse arquivo depois que a pasta do projeto é marcada como confiável.

## Plugin `base`

Na lista de plugins do Claude Code ele aparece como **"Kit pessoal do danieldantasdev: tarefas, branches, commits, PRs e repositórios no GitHub"**, com autor danieldantasdev. O identificador continua `base` (`base@danieldantasdev`), para não mudar os `enabledPlugins` dos projetos nem o prefixo das skills (`base:...`). Nome de exibição (`displayName`), descrição, autor, `homepage` e palavras-chave ficam em `codigos-fontes/plugins/base/.claude-plugin/plugin.json` e na entrada do plugin em `.claude-plugin/marketplace.json`; a versão sobe nos dois a cada mudança, para o Claude Code oferecer a atualização.

Skills:

| Skill | Faz |
| --- | --- |
| `github-criar-tarefa` | Cria a issue e a coloca no GitHub Project do próprio repositório; havendo issue-mãe aberta, pergunta se a tarefa é sub-issue dela e liga as duas |
| `git-criar-branch` | Cria `{tipo}/{resumo}/{número-da-issue}` com `gh issue develop`, move a tarefa para "Em andamento", pergunta à parte a decisão que é do usuário, oferece o `implementador` em tarefa `execução: autônoma` e manda o erro para a `codigo-diagnosticar-erro` |
| `git-criar-commit` | Commit `{tipo}({escopo}): mensagem no presente, 3ª pessoa`, corpo em lista; o sim para o commit é pedido antes da revisão de código; o pedido mostra os trechos principais, com o arquivo, as linhas, a função ou a seção, o antes e o depois, e a imagem do diagrama que muda; o pedido de aprovação que passa do commit já traz o resultado do passo "Plano de QA" e diz o ensaio que falta |
| `github-criar-pr` | PR com `Closes #N`, sem rodapé de atribuição; o pedido de aprovação mostra os trechos principais, como no commit; antes de abrir, confere cada item da tarefa contra o diff e diz no PR o que foi resolvido sem mudar arquivo; põe na lista da tarefa de destino a conferência que o PR deixa para ela; só dá a decisão do usuário como feita com a resposta dele; manda comparar a regra nova ou mudada com os outros textos depois de escrita, a partir da lista do comando `textos-listar`; exige, antes do ensaio, o plano de QA, a dispensa ou o motivo de ele não se aplicar; manda aplicar a regra nova a casos reais, um que entra e um parecido que não entra; cobra uma mudança tentada em cópia para cada condição, filtro e saída de erro, com o comando `mudancas-tentar` e um teste curto, só com os casos do trecho (em texto, com a lista escrita por um agente que não viu o teste) e lembra o ensaio que o `PADROES.md` pede; em livro, roda antes os verificadores de fatos e de matemática e o revisor de texto, e só deixa entrar a correção que muda um fato depois de relida a fonte |
| `github-mesclar-pr` | Merge só com pedido explícito, e não segue sem a revisão (em livro, também a verificação do texto) nem, se o PR muda comportamento, sem o plano de QA (ou a dispensa escrita de cada um; se não muda, com o motivo de o plano não se aplicar), nem sem o ensaio que o `PADROES.md` pede; confere se a regra nova foi aplicada a casos reais; marca os checklists da tarefa e do PR; confere se a tarefa de destino lista a conferência adiada; ao fechar a versão, marca a porta sem volta da publicação; apaga a branch remota e local; Concluído no Project; ao fim da milestone, número do plugin atualizado (no repositório que publica um), tag `vX.Y.Z`, release e, em repositório de workflows, a tag principal `vX` |
| `github-criar-repositorio` | Repositório novo a partir do modelo `comum`, com um tipo opcional (`backend/dotnet`, `frontend/node`, `livro/quarto`), com commit único e Project próprio |
| `github-adotar-repositorio` | Leva um repositório existente ao padrão: mostra o plano, cria o que falta, pergunta por arquivo que difere e não sobrescreve sozinha |
| `alinhamento-entrevistar-mudanca` | Entrevista o Daniel antes de qualquer plano, uma pergunta por vez e com a resposta recomendada, até fechar as decisões |
| `documentacao-manter-glossario` | Registra e confere os termos do `documentacoes/glossario.md`, testando o nome em frases reais e a definição contra os textos que usam o termo; roda antes de todo PR que muda o glossário |
| `documentacao-criar-diagramas` | Cria, atualiza e confere os diagramas de arquitetura em Mermaid de `documentacoes/diagramas/`, com o índice e a data da última conferência |
| `github-criar-spec` | Grava a spec em `documentacoes/especificacoes/`, cria a issue-mãe que aponta para ela e a corta em tarefas verticais, com `execução: autônoma` ou `execução: com humano`, sub-issues e bloqueios; em livro, parte da especificação aprovada e cria a tarefa das páginas iniciais, a da capa, uma por capítulo, a dos apêndices, a de leitura final e, fora da issue-mãe, a do rascunho na KDP e a da publicação |
| `alinhamento-criar-prototipo` | Responde uma dúvida de forma com duas ou três variantes descartáveis numa branch `prototipo/...`, registra a escolha e apaga o resto |
| `github-planejar-qa` | Define o que é um PR que muda comportamento; pede um plano curto na atualização de dependência e no PR que tira ou renomeia capítulo de livro; marca as portas sem volta do PR (rótulo `revisão: porta sem volta`) e escreve o plano de QA em "Como testar", antes do ensaio; o cenário adiado, com o sim do usuário, entra na lista da tarefa que o recebe |
| `sessao-criar-passagem` | Escreve a passagem de contexto num comentário da tarefa e, com o sim do usuário, abre a sessão seguinte já com ela; a de um livro e a aninhada recomeçam nelas mesmas, com `/clear`, para ficar no mesmo lugar |
| `sessao-organizar-saga` | Coordena os livros em três níveis de sessão: a da coleção confere os anos e cuida das sagas; a da saga mostra o próximo volume, cria o repositório e abre a sessão do volume, que escreve. As duas primeiras decidem com o usuário o que muda na lista, nas fronteiras e nos termos de `documentacoes/livros/`, e a sessão do repositório central grava, por PR |
| `livro-planejar-volume` | Planeja um livro novo na sessão do volume: lê as fronteiras da saga, entrevista o autor, levanta as fontes de cada capítulo com o `pesquisador-de-fontes`, preenche a especificação e só depois da aprovação cria a issue-mãe e as tarefas, das páginas iniciais à publicação |
| `livro-escrever-matematica` | Escreve cada definição, teorema ou método de cálculo de um livro em oito passos (pergunta, imagem, exemplo com números, enunciado, demonstração, "Em outras palavras", notações e exercício) e diz que figura serve a cada caso e quando ela engana |
| `codigo-diagnosticar-erro` | Investiga um erro a partir de uma reprodução, que vira teste antes da correção; em instrução de agente ou de skill, a reprodução é um ensaio com o texto antigo |
| `github-fazer-retrospectiva` | Lê os comentários dos PRs da milestone, conta quantas vezes cada skill e cada agente foi chamado e propõe a regra, o documento ou a skill que evitaria cada correção |

Tipos de tarefa, branch e commit: `feature`, `bugfix`, `hotfix`, `docs`, `chore`, `refactor`, `test`. Fora desse formato, só a branch de protótipo `prototipo/{resumo}`, que nunca é mesclada, e a `{tipo}/loop-autonomo/{número}` do loop autônomo.

**Um GitHub Project por repositório.** Cada repositório tem o seu Project, com o mesmo nome, ligado a ele, com a mesma visibilidade do repositório e com o número anotado no `CLAUDE.md`. O comando `projeto-criar` monta o Project em português: Status com A fazer, Em andamento, Em revisão e Concluído (mantendo as automações nativas, como item fechado → Concluído), descrição, readme, os campos de issue da conta como colunas e três visualizações: Tabela, Quadro (por Status) e Linha do tempo (comando `projeto-criar-visualizacoes`, que também ajusta um Project existente). Na Linha do tempo, as datas (Data de início e Data de entrega) são escolhidas uma vez na interface, em "Date fields", porque a API não permite configurá-las. Os demais comandos acham o Project pelo vínculo com o repositório, sem precisar do número. O Project deste repositório central é o 8.

Cada tarefa é completa e em português: responsável (o Daniel), tipo de issue, campos de issue, milestone e Status no Project do repositório (A fazer, Em andamento, Em revisão, Concluído).

- **Tipos de issue da conta:** Funcionalidade, Erro, Tarefa, Documentação, Manutenção, Refatoração e Testes.
- **Campos de issue da conta:** Prioridade (Urgente, Alta, Média, Baixa), Esforço (Alto, Médio, Baixo), Data de início, Data de entrega, Estimativa (horas), Modelo sugerido (Fable, Opus, Sonnet, Haiku) e Esforço de raciocínio (Baixo, Médio, Alto, Extra, Máximo). Os dois últimos sugerem com que modelo de linguagem executar a tarefa e se repetem, com o motivo, na primeira linha do descritivo; a skill `git-criar-branch` põe a sessão neles ao começar a tarefa. O critério de escolha está na skill `github-criar-tarefa`. Os campos aparecem em todos os repositórios e também como colunas do Project de cada repositório.
- **Configuração da conta:** `codigos-fontes/conta/configurar-conta.sh` cria e traduz os tipos e campos (precisa de `gh auth refresh -s user`). Os campos ficam com visibilidade pública, para que o Project de um repositório público possa ser público. Pode rodar de novo sem efeito colateral.
- **Comandos no PATH do plugin** (`codigos-fontes/plugins/base/bin/`): `issue-definir-campos` define tipo e campos de issue pelo nome e repete no descritivo o modelo sugerido e o esforço de raciocínio; `tarefa-ler-sugestao --issue N` imprime essa sugestão com os nomes do Claude Code (`opus medium`); `issue-ligar-mae --listar` mostra as issues-mãe abertas, e com `--issue N --mae M` liga a tarefa a uma delas, põe o item na lista dela e confere; `projeto-criar` cria o Project de um repositório; `projeto-criar-visualizacoes` põe no Project os campos de issue da conta que faltarem e cria as visualizações Tabela, Quadro e Linha do tempo; `projeto-atualizar-tarefa` põe a issue ou o PR no Project do repositório e define o Status, e cai na API REST de Projects sozinho quando o GraphQL recusa por limite de requisições; `changelog-versao` confere a seção "Não lançado" do CHANGELOG, fecha a versão (`--fechar vX.Y.Z --tema "Tema"`) e imprime as notas de uma versão (`--notas vX.Y.Z`); `milestone-conferir --milestone "vX.Y.Z · Tema"` lista as tarefas fechadas sem PR de uma milestone, antes de fechar a versão; `diagramas-listar --base origin/main` lista os diagramas que a mudança da branch toca (os que mudaram e os que citam, na linha "Descreve:", um arquivo mudado ou a pasta dele), com a data da última conferência, avisa quando há mudança fora de commit, que não conta, e `--ate` compara outra branch ou commit, sem esse aviso se não for o commit atual; `textos-listar --base origin/main` lista os textos que citam uma skill ou um agente que a branch muda ou cita nas linhas novas, com as linhas da citação, separando os que pedem leitura dos que outro passo do PR confere em parte (diagramas, specs, testes e CHANGELOG), e não vê o texto que fala do assunto sem citar skill nem agente; `mudancas-tentar --base origin/main` mostra as linhas de script que a branch mudou e que nenhuma mudança tentada toca, primeiro as que têm condição, filtro ou saída de erro, e com `--lista` estraga o código numa cópia, uma mudança por vez e várias cópias ao mesmo tempo, para conferir que o teste cai; interrompido, mostra as que já conferiu e as que faltaram (o formato da lista e o que ele não vê estão em `--ajuda`); `checagens-conferir --pr N` confere as checagens de um PR olhando só a execução mais recente de cada uma (a `cancelled` antiga de um rótulo posto depois não barra o merge; a da suíte de checagens mais nova barra, e o comando diz qual execução rodar de novo); `plugin-atualizar` atualiza o plugin `base` na máquina depois do release do repositório central (marketplace, usuário e projetos que ainda existem) e confere a versão instalada; `usos-contar` conta quantas vezes cada skill e cada agente do plugin foi chamado entre duas versões, pelas conversas guardadas na máquina, sem copiar o conteúdo; `tarefas-executar` é o loop autônomo (seção abaixo); `repositorios-listar` lista, direto do GitHub, os repositórios filhos (os que têm o tópico `claude-code`), em tabela ou em Markdown (`--formato markdown`).
- **Status da própria issue** (recurso em preview do GitHub): a lista é fixa e em inglês, sem opção de renomear nem pela API nem nas configurações. O `projeto-atualizar-tarefa` mantém esse status alinhado ao Status do Project: A fazer → Todo, Em andamento → In progress, Em revisão → In review; Concluído vem do fechamento da issue no merge (Done).

Tópicos: todo repositório usa os **20** que o GitHub permite (só minúsculas, números e hífen, até 50 caracteres). Os do modelo ficam em `codigos-fontes/plugins/base/skills/github-criar-repositorio/topicos/` (`comum.txt` mais um arquivo por modelo) e o resto vem do tema do repositório. `aplicar-topicos.sh DONO/REPO CONJUNTO "tema1,tema2"` valida e aplica tudo de uma vez (`--listar` só mostra). Este repositório já tem os 20.

Rótulos padrão, em `codigos-fontes/plugins/base/skills/github-criar-repositorio/rotulos/`: todo repositório recebe os comuns (`situação: bloqueada`, `situação: precisa de decisão`, `origem: leitor`, `origem: revisão-técnica`, `acessibilidade`, `duplicada`, `descartada`, `execução: autônoma`, `execução: com humano` e `revisão: porta sem volta`) e os de **área** do seu modelo, para filtrar por assunto. Para pôr num repositório que já existe os rótulos que entraram depois, basta rodar de novo `aplicar-rotulos.sh <dono/repositorio> <conjunto>`. Livro: `área: capítulo`, `área: código`, `área: figuras`, `área: revisão`, `área: publicação-kdp`, `área: documentação`. A tarefa inicial de todo repositório novo leva `área: documentação`. Curso .NET: `área: código`, `área: testes`, `área: documentação`. Genérico: `área: código`, `área: ci`, `área: documentação`. Este repositório: `área: skills`, `área: hooks`, `área: workflows`, `área: documentação`. Os demais rótulos sem uso, como os padrões do GitHub em inglês, são removidos; um rótulo fora do padrão que já marca alguma issue ou PR é mantido, com aviso. Tipo e prioridade não são rótulos: ficam no tipo de issue e no campo Prioridade.

Um repositório criado pela skill `github-criar-repositorio` já nasce com esses rótulos, os 20 tópicos, o seu próprio Project, com a milestone "v0.1.0 · Estrutura inicial" e a primeira tarefa preenchida.

**Arquivos de comunidade.** Todo repositório criado pela skill `github-criar-repositorio` nasce com os arquivos que projetos maduros costumam ter, todos em português e com texto próprio (a lista teve como referência o repositório público ReceitaFederal/calculadora-rtc-regime-regular):

| Arquivo | Para quê |
| --- | --- |
| `LICENSE` | Só licenças que o GitHub reconhece (ADR005): AGPL-3.0 em código público; "todos os direitos reservados" em privado e em livro (`livro/quarto`), mesmo público; `--licenca` troca, inclusive por `mit` |
| `CONTRIBUTING.md` | O fluxo de tarefa, branch, commit, PR e merge |
| `CODE_OF_CONDUCT.md` | Código de conduta |
| `SECURITY.md` | Como relatar falhas de segurança em particular |
| `SUPPORT.md` | Onde pedir ajuda, por tipo de pedido |
| `GOVERNANCE.md` | Mantenedor único, decisões por issue, PR e ADR |
| `MAINTAINERS.md` | Quem mantém e revisa |
| `ROADMAP.md` | Agora, próximo, depois e fora do escopo |
| `CHANGELOG.md` | Mudanças por versão, no formato Keep a Changelog |
| `PADROES.md` | A régua de qualidade e as regras do repositório, que o agente lê e o `revisor-de-codigo` confere |
| `documentacoes/glossario.md` | Os termos do projeto, uma palavra por ideia |
| `documentacoes/registros-de-decisao-de-arquitetura/` | Índice e modelo de registro de decisão de arquitetura |
| `documentacoes/diagramas/` | Índice dos diagramas de arquitetura em Mermaid, por assunto, com a data da última conferência; a regra "Diagramas" já vem no `PADROES.md` |
| `.github/ISSUE_TEMPLATE/` | Modelos Funcionalidade, Erro e Tarefa, já com o tipo de issue; issue em branco desligada |
| `.github/pull_request_template.md` | As seções do PR (O que mudou, Tarefa, Como testar, Checklist, Observações) |
| `.github/workflows/changelog.yml` | Recusa PR sem mudança no CHANGELOG, salvo com o rótulo `sem changelog`, e PR ou tarefa sem milestone; só chama o `modelo-changelog.yml` daqui |
| `.github/workflows/estrutura.yml` | Avisa o que o projeto novo deixou como estava: o marcador `(preencher` ou `(definir`, a raiz fora do padrão e o índice de diagramas sem data; só chama o `modelo-estrutura.yml@v2` |
| `.github/workflows/publicar.yml` | Depois do merge na `main`, publica a versão fechada no CHANGELOG (tag, release, milestone); no livro, também o EPUB e o PDF; só chama o `modelo-publicar.yml@v2` daqui |
| `.github/FUNDING.yml` | Botão "Sponsor" ligado ao GitHub Sponsors do Daniel (`github: [danieldantasdev]`); a skill liga a opção "Sponsorships" pela API (GraphQL `updateRepository` com `hasSponsorshipsEnabled`) |
| `.github/CODEOWNERS` | O Daniel como revisor de tudo |
| `.gitignore` | Sistema, editores, segredos (`.env`, chaves) e temporários, mais o que cada modelo gera (build do .NET, saídas do Quarto e do LaTeX) |
| `.editorconfig` e `.gitattributes` | UTF-8, LF e indentação padrão; binários marcados |

Os modelos ficam em `codigos-fontes/plugins/base/modelos/comum/` e as licenças em `codigos-fontes/plugins/base/skills/github-criar-repositorio/licencas/`. Este repositório central tem os mesmos arquivos, com o seu histórico no `CHANGELOG.md`, e é público com a licença AGPL-3.0 (ADR003 e ADR005).

**Documentação junto com a mudança.** O `CHANGELOG.md` e os documentos afetados (README, CLAUDE.md, ROADMAP, CONTRIBUTING, registros de decisão) são atualizados no mesmo PR da mudança. A regra está nas skills `git-criar-commit`, `github-criar-pr` e `github-mesclar-pr` e no agente `revisor-de-codigo`, e o workflow `changelog` (neste repositório e em todo repositório novo) recusa PR que não mexe no CHANGELOG, salvo com o rótulo `sem changelog`, para mudanças só internas. Cada mudança entra em `## [Não lançado]`; no último PR da milestone, ainda na branch do PR, `changelog-versao --fechar` transforma essa seção em `## [X.Y.Z] · Tema - data`, e o release usa essa seção como notas.

Quem chama cada skill e cada agente está no diagrama [quem chama cada skill e cada agente](documentacoes/diagramas/processos/quem-chama-cada-skill-e-agente.md), e a regra 45 de arquitetura reprova o que ficar solto.

Agentes, cada um com contexto próprio:

| Agente | Faz |
| --- | --- |
| `revisor-de-codigo` | Revisa a branch contra o `PADROES.md`, o glossário e a tarefa ligada (e a spec), e compara a regra nova ou mudada com os outros textos, pela lista do `textos-listar` e pela busca do assunto; aplica a regra nova a um caso real que ele mesmo escolhe. Obrigatório antes de abrir o PR, salvo em mudança mínima; com mudança fora de commit, para e avisa; a `github-mesclar-pr` confere que a revisão ou a dispensa está no PR. Roda sempre no Opus com esforço de raciocínio alto, porque é a conferência que não pode deixar passar |
| `implementador` | Implementa uma tarefa só, com testes antes do código, sem decidir o que a tarefa não decidiu; não faz commit, devolve a prova de que funciona. Roda com o modelo de linguagem e o esforço de raciocínio que a tarefa sugere |
| `diagnosticador-de-repositorio` | Compara um repositório antigo com o que está escrito nele (padrões, glossário, ADRs, diagramas) e propõe tarefas de refatoração, na área pedida ou no repositório inteiro; não altera nada |
| `pesquisador-de-fontes` | Levanta as fontes de um capítulo de livro antes da escrita: abre cada uma, diz o que ela sustenta, com o trecho que prova e a ressalva do autor ("parece", "provavelmente"), e marca como "não li" a que não alcança (livro impresso, artigo pago). Aponta também a afirmação que ficou sem fonte. Não altera nada |
| `verificador-de-fatos` | Confere cada data, nome, número, causa e citação do capítulo pronto contra a fonte citada, que ele mesmo abre, e marca "confere", "não confere", "falta fonte" ou "não conferido". Compara também o texto com ele mesmo (corpo, resumo, tabela, gabarito). Não altera nada. Roda sempre no Fable com esforço de raciocínio alto, porque um erro que passa daqui chega ao leitor |
| `verificador-de-matematica` | Refaz as contas do capítulo pronto, por programa quando dá, e segue cada demonstração passo a passo. Confere também símbolos, exercícios, figuras de matemática, o "Em outras palavras", a frase que vale para todos os casos de um objeto matemático e a conversão da notação da época, e marca "confere", "não confere" ou "não conferido". Não altera nada. Roda sempre no Fable com esforço de raciocínio alto, porque conta errada não aparece em fonte nenhuma |
| `revisor-de-texto` | Revisa capítulos de livro (`.qmd`): erros técnicos, fontes, estrutura, clareza, termos, português e leitura em tela pequena |
| `revisor-do-livro-inteiro` | Lê o livro completo, na ordem, e compara um capítulo com o outro: contradição, história repetida, termo que mudou de nome, promessa não cumprida, assunto usado antes de ser explicado e o que a spec pedia e ficou de fora. Entra na tarefa de leitura final, antes da leitura do Daniel, ou quando ele pede no meio do livro. Não altera nada. Roda sempre no Fable com esforço de raciocínio alto, porque nenhum outro agente vê o livro todo |

**Alinhar antes, aprender depois (ADR006).** Todo repositório tem um `PADROES.md`, com a régua de qualidade e as regras, e um `documentacoes/glossario.md`, com uma palavra para cada ideia. O CLAUDE.md global manda o agente ler os dois antes de mudar algo. Mudança grande começa pela skill `alinhamento-entrevistar-mudanca`, vira uma spec em `documentacoes/especificacoes/`, atualizada junto com o que descreve (ADR015), com tarefas verticais (`github-criar-spec`) e, ao fechar a milestone, passa pela `github-fazer-retrospectiva`, que transforma as correções em regras. O comando `repositorios-listar` faz o papel do mapa dos repositórios filhos, gerado na hora. A ideia vem do método "Skills for Real Engineers", de Matt Pocock, adotado com texto próprio; as fontes estão no ADR006.

**Proteção da main.** Neste repositório, que é público, vale o ruleset "Proteção da main" do GitHub (ADR003), que só deixa mesclar com `validar`, `changelog / conferir` e `changelog / milestone` verdes. A skill `github-criar-repositorio` pergunta a visibilidade de todo repositório novo e, se for público, já o cria com esse ruleset e com as checagens do CI do seu tipo (`checagens/`, na pasta da skill). Nos repositórios privados da conta GitHub Free, a proteção é local, por hooks, porque eles não aceitam proteção de branch no GitHub. São duas camadas locais: (1) o `pre-push` versionado em `.githooks/` (todo repositório novo traz) recusa push direto, push forçado e exclusão da `main` ou `master`, para qualquer pessoa ou ferramenta na máquina; ele é ativado com `core.hooksPath` pelo `instalar.sh`, pela skill `github-criar-repositorio` e, em qualquer clone, pelo hook `SessionStart` do plugin (`ativar-githooks.sh`); (2) o hook do Claude `bloquear-push-na-main` bloqueia o mesmo antes do comando rodar, a exclusão pela API e mudanças no `core.hooksPath`. Revisão: 0 aprovações obrigatórias, porque o autor não pode aprovar o próprio PR; o merge do Daniel é a revisão. Para quando o plano permitir, fica pronto o ruleset "Proteção da main" (`aplicar-protecao.sh DONO/REPO [--aprovacoes N] [--tipo TIPO] [--checagem NOME] [--tirar-checagem NOME]`): mudança só por PR, conversas resolvidas, sem push forçado e sem apagar a branch, com checagens de CI obrigatórias quando informadas. Rodado de novo, ele só acrescenta o que falta e mantém o resto como está. O `.github/CODEOWNERS` põe o Daniel como revisor de tudo. Duas limitações do GitHub: (1) no plano Free, repositório **privado** não aceita ruleset nem proteção de branch, só com GitHub Pro ou repositório público; (2) o autor não pode aprovar o próprio PR, então o padrão é 0 aprovações obrigatórias (com `--aprovacoes 1`, o dono mescla pelo bypass do ruleset). Em qualquer caso, o hook `bloquear-push-na-main` impede o Claude de enviar direto para a main.

Hooks (`PreToolUse` no Bash), em POSIX `sh`: cada um tem uma mensagem própria (`statusMessage`), que o Claude Code mostra enquanto o hook roda, e o `hooks.json` traz uma descrição de todos. A página de plugins do claude.ai, porém, mostra os hooks só pelo tipo de evento ("Executa um comando antes de uma chamada de ferramenta"); não há campo que mude esse texto lá.

| Hook | O que faz |
| --- | --- |
| `bloquear-co-authored-by.sh` | Bloqueia `git commit` com `Co-Authored-By` |
| `bloquear-rodape-no-pr.sh` | Bloqueia commit, PR, issue ou comentário com rodapé "Generated with Claude Code", inclusive no arquivo de `--body-file` |
| `bloquear-no-verify.sh` | Bloqueia `git commit` ou `git push` com `--no-verify`, `--no-gpg-sign` ou `commit.gpgsign=false` |
| `bloquear-token-em-commit.sh` | Bloqueia `git commit` quando o comando, o stage, as mudanças ou arquivos novos do repositório que o comando aponta (`cd`, `git -C`, `--git-dir`) têm token do GitHub |
| `bloquear-push-na-main.sh` | Bloqueia push direto, forçado ou exclusão da `main` (ou `master`), exclusão pela API e mudança no `core.hooksPath`; no push sem a branch escrita, vale a do repositório que o comando aponta, ou a branch para a qual o mesmo comando mudou antes (`git switch`, `git checkout -b`) |
| `avisar-skill-nao-chamada.sh` | Avisa o agente quando o commit ou a criação do PR roda sem a skill do passo (`git-criar-commit`, `github-criar-pr`) e **barra o merge** sem a `github-mesclar-pr`, se ela não foi chamada desde a criação da branch (salvo a que comprovadamente foi criada em outro repositório, pelo nome dela ou pela pasta em que o comando a criou). Depois de um resumo automático da conversa, só continua contando a skill que está no anexo dele. O aviso chega junto do resultado do comando. No merge, a skill chamada na mesma mensagem do comando não conta, porque o agente ainda não a leu, e o texto entre aspas ou num heredoc que só cita o merge não é barrado (salvo o do heredoc cuja linha traz também um shell, como `bash` ou `eval`, sem o arquivo que ele roda). Dentro de um agente, ele não avisa, mas barra o merge se a skill não foi chamada nem na conversa principal nem na do agente |
| `ativar-githooks.sh` (`SessionStart`) | Ativa o `.githooks/` versionado do repositório com `core.hooksPath`, se ainda não houver outra pasta de hooks |

Os hooks leem a entrada com `jq` e falham abertos: sem `jq`, não bloqueiam nem avisam nada. Os que bloqueiam leem o texto do comando, então citar `--no-verify` dentro de uma mensagem de commit também é bloqueado; só o do merge deixa passar o texto entre aspas.

## Loop autônomo

O comando `tarefas-executar` (ADR007) faz sozinho as tarefas marcadas como `execução: autônoma`, uma por volta, e entrega cada uma num PR em rascunho. Serve para deixar rodando e revisar os PRs depois.

```sh
claude setup-token                        # uma vez; guarde o token no gerenciador de senhas
export CLAUDE_CODE_OAUTH_TOKEN=...        # na sessão do terminal, nunca em arquivo
tarefas-executar --uma-vez                # com humano: uma volta, branch só local, para calibrar
tarefas-executar --voltas 10              # sem ninguém olhando: até 10 voltas ou até a fila acabar
```

| Passo | Onde roda |
| --- | --- |
| Montar a fila: tarefas abertas com `execução: autônoma`, sem bloqueio aberto, sem `situação: bloqueada` ou `situação: precisa de decisão` e sem branch, com o corpo da issue-mãe, que aponta para a spec; consulta que falha deixa a tarefa de fora. Escolher a da vez: a de maior Prioridade e, no empate, a de menor número | na máquina, com o `gh` |
| Copiar só a branch base atualizada para um repositório novo numa pasta temporária | na máquina |
| Abrir o Claude Code com o modelo de linguagem e o esforço de raciocínio que a tarefa sugere, implementar com testes antes, rodar as verificações, atualizar o CHANGELOG e fazer commit (`codigos-fontes/plugins/base/loop/instrucoes.md`) | no container Docker (`loop/Dockerfile`), com o uid de quem chamou, sem capacidades extras, com limite de tempo (`--minutos`, padrão 60) e só com a cópia e o token do Claude; a branch sai num git bundle |
| Ler o bundle e conferir os commits com a configuração da máquina (partem da base, pelo menos um, sem atribuição nem o token), enviar `{tipo}/loop-autonomo/{número}` e abrir o PR em rascunho | na máquina; nunca na `main` |

Pergunta do agente vira comentário na tarefa, com o rótulo `situação: precisa de decisão`. Erro ou tempo esgotado no container descarta a volta. O progresso e os registros das últimas 20 voltas ficam em `.git/tarefas-executar/`. A imagem é reconstruída quando o `Dockerfile` ou o `volta.sh` muda e fixa a versão do Claude Code e a do ShellCheck. Precisa de Docker e gasta uso do plano do Claude a cada volta.

## Workflows reutilizáveis

Funcionam como os templates do Azure Pipelines referenciados em `resources`: este repositório só **guarda** os modelos, e quem os executa é o repositório que aponta para eles. O GitHub exige que os reutilizáveis fiquem em `.github/workflows/`, sem subpastas, por isso eles convivem ali com os workflows deste repositório. Para separar, o arquivo de todo reutilizável começa com `modelo-` e só tem o gatilho `workflow_call`, então nunca dispara sozinho; o nome na aba Actions começa com "modelo reutilizável:". Os workflows deste repositório são os que não têm o prefixo: o `ci.yml` ("ci do repositório central"), o `changelog.yml`, que chama o `modelo-changelog.yml` daqui mesmo (ADR009), e o `publicar.yml`, que chama o `modelo-publicar.yml` com o comando `versao-publicar` do próprio commit e move a tag `v2` (ADR010). O teste de arquitetura recusa reutilizável sem o prefixo e `modelo-` com outro gatilho. O CI valida todos eles com o [actionlint](https://github.com/rhysd/actionlint), inclusive o `livro.yml` gerado pelo modelo de livro.

Uso num repositório (equivalente ao `template: ...@ferramentas` do Azure):

```yaml
jobs:
  ci:
    uses: danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024/.github/workflows/modelo-ci-dotnet.yml@v2
    with:
      caminho: src/MinhaSolucao.sln
```

| Workflow | Para |
| --- | --- |
| `modelo-changelog.yml` | Recusa PR sem mudança no `CHANGELOG.md` (salvo com o rótulo `sem changelog`) e confere que o PR e a tarefa que ele fecha têm milestone: aviso por padrão, erro com `milestone-obrigatoria: true` (este repositório) |
| `modelo-estrutura.yml` | Roda o `conferir-estrutura-do-projeto.sh` num projeto criado pela skill: marcador `(preencher` ou `(definir` esquecido, inclusive no prefácio, na coleção, nos agradecimentos e no "Sobre o autor" de um livro, raiz fora do padrão e índice de diagramas sem data; o achado só avisa por padrão, e `estrutura-obrigatoria: true` faz o job falhar |
| `modelo-testes-livro.yml` | Roda os testes de um livro em três jobs: unitários (`testes/unitarios/**/testar*.sh`), integração (`dotnet test` em `testes/integracoes/` e os `testar*.sh` de lá, com os SDKs de `dotnet-versoes`) e arquitetura (as regras de `codigos-fontes/testes-de-livro/`); pasta sem testes avisa e passa. Dois jobs opcionais: `conferencias` (conferências de texto) e `diagramas` (entrada `diagramas: true`: renderiza com o `mmdc` os diagramas Mermaid do livro) |
| `modelo-verificar-links.yml` | Verifica os links do `referencias.bib` de um livro e abre uma tarefa por link quebrado (404, 410 ou falha de DNS); 401, 403, 429, 5xx e tempo esgotado ficam só no resumo. Não bloqueia nada; o livro o chama toda semana e à mão, nunca em PR |
| `modelo-livro-quarto.yml` | Gera EPUB e PDF com Quarto e valida o EPUB com o EPUBCheck (um erro só avisa; `epubcheck-reprova: true` faz o job falhar, e `validar-epub: false` desliga o passo) e, com `referencia-nao-resolvida-reprova: true`, faz o job falhar quando o `quarto render` acusa referência cruzada não resolvida e, com `citacao-nao-resolvida-reprova: true`, quando acusa citação não resolvida (script `renderizar-conferindo.sh`) e, com `formula-quebrada-reprova: true`, quando o EPUB pronto traz fórmula que o Quarto não converteu ou elemento MathML fora da lista da KDP (script `conferir-formulas-do-epub.sh`, ADR016) e, com `capa-do-epub: <imagem>`, gera também um EPUB com a capa dentro (`-com-capa` no nome, script `gerar-epub-com-capa.sh`), validado e anexado junto; em tags, anexa à release |
| `modelo-ci-dotnet.yml` | Restaura, compila, confere formatação e testa .NET; sem solução nem projeto, avisa e passa. Chamado pelo `ci.yml` dos repositórios `backend/dotnet` |
| `modelo-ci-node.yml` | `npm ci`, build e testes de projetos Node; sem `package.json`, avisa e passa. Chamado pelo `ci.yml` dos repositórios `frontend/node` |
| `modelo-publicar.yml` | Depois do merge na `main`, publica a última versão fechada no CHANGELOG: tag `vX.Y.Z`, release com as notas, milestone fechada e, se pedido, a tag principal movida (ADR010) |

Os projetos apontam para uma tag (`@v2`), não para a `main`. A `v1` continua apontando para a 1.15.0, com os nomes antigos (`changelog.yml`, `livro-quarto.yml`, `ci-dotnet.yml`, `ci-node.yml`). Uma mudança aqui só chega a eles quando a tag é movida ou uma nova é criada. Parâmetro novo entra sempre com valor padrão.

Como este repositório é público, qualquer repositório pode usar os workflows reutilizáveis.

Os repositórios criados pela skill `github-criar-repositorio` nascem só com workflows finos, que chamam estes pela tag `v2` (ADR008): o `changelog.yml` e o `publicar.yml` em todos, o `ci.yml` em `backend/dotnet` e `frontend/node` e o `livro.yml` no modelo de livro. O que o GitHub não deixa herdar de outro repositório (hooks do git, `CODEOWNERS`, licença, `.gitignore`, `.editorconfig`, `.gitattributes`, Dependabot) continua copiado.

## Desenvolver

```sh
for t in testes/unitarios/*.sh testes/integracoes/*.sh testes/arquiteturas/*.sh; do sh "$t" || break; done
claude plugin validate .
```

- **Unitários** (`testes/unitarios/`): hooks, o `conferir-milestone-do-pr.sh`, o `conferir-estrutura-do-projeto.sh`, o `conferir-diagramas.sh` (com `mmdc` simulado), o passo do `modelo-estrutura.yml`, o `aplicar-protecao.sh`, o `adotar-github.sh`, o `gerar-capa.sh` e o `gerar-figura.sh` (com `qlmanage` e `sips` falsos), as conferências de texto (`conferir-*.sh`), o `conferir-versao-do-plugin.sh`, o `rodar-linters.sh` e os comandos `changelog-versao`, `checagens-conferir`, `diagramas-listar`, `textos-listar` e `mudancas-tentar` (os três em repositórios de exemplo), `issue-ligar-mae`, `milestone-conferir`, `plugin-atualizar`, `projeto-atualizar-tarefa`, `repositorios-listar` e `usos-contar`, com entradas simuladas (um `gh`, `claude`, `git` ou `jq` falso no PATH).
- **Integração** (`testes/integracoes/`): cria um repositório simulado de cada modelo e confere pastas, arquivos de comunidade, marcadores e commit único; roda o `tarefas-executar` com git de verdade, um remoto local e `docker` e `gh` simulados; e compila o cabeçalho do PDF do modelo de livro para conferir os links do sumário e o número da parte no sumário e na abertura dela (pede `pdflatex` com KOMA-Script, TikZ e hyperref no PATH; sem eles, o teste pula).
- **Arquitetura** (`testes/arquiteturas/`): raiz organizada, testes nas três pastas, marketplace apontando para o plugin, com o número da última versão fechada no CHANGELOG, cada skill com `SKILL.md`, cada agente com `name` e `description`, scripts em POSIX sh e hooks do `hooks.json` existentes.

- **Testes dos livros** (`codigos-fontes/testes-de-livro/`): o `modelo-testes-livro.yml` roda os testes de um livro. As regras de arquitetura são, em ordem: raiz organizada; toda chave `[@x]` existe no `.bib` e toda entrada é citada; todo capítulo do `_quarto.yml` existe, nenhum `.qmd` fica órfão e toda parte se chama "Parte I · Nome", com o número na ordem (os limites da regra 3 estão no cabeçalho do script); todo exemplo de `codigos-fontes/codigo/` tem teste (o que não dá para testar vai em `testes/exemplos-sem-teste.txt`, com o motivo); exemplo não referencia outro e o teste não depende dos capítulos; toda imagem existe e tem `fig-alt`; e, com `regras-opcionais: true`, o texto não traz marca de processo; a regra 9, só com `regra-capa: true`, confere que a cópia do `gerar-capa.sh` do livro é igual à do central; e a regra 10 avisa, sem reprovar, quando o texto do "Sobre o autor" do livro difere do da página do modelo `livro/quarto`, sem contar a frase da saga (o livro sem a página passa, e a saga errada não é acusada; os limites estão no cabeçalho do script). Cada regra tem em `testes/unitarios/testar-regras-de-livro.sh` um livro de mentira que passa e uma variação com o defeito de propósito. As conferências de texto (`conferir/conferir-*.sh`) rodam no job `conferencias`, ligado pela entrada `conferencias` (`todas` ou os nomes, como `termos aspas`; vazia, o job não roda), na raiz do livro. Elas leem caminhos fixos do livro (`codigos-fontes/referencias.bib`, `capitulos/`, `apendices/`, `index.qmd`, `documentacoes/glossario.md`, `README.md`, `CHANGELOG.md`, `ROADMAP.md`) e as listas dele em `codigos-fontes/scripts/` (`capitulos-com-aviso.txt`, `termos-ignorados.txt`, `siglas-dispensadas.txt`, `nomes-dispensados.txt` e `glossario-so-do-projeto.txt`, todas opcionais); a entrada `pasta` não vale para elas, e o livro sem esses arquivos reprova. A `avisos` só avisa: aponta onde parece faltar, ou estar fora do lugar, o aviso de obra não consultada ou a data da consulta, e escreve os achados também no resumo da execução (os limites estão no cabeçalho do script). O modelo `livro/quarto` nasce com `termos`, `aspas`, `siglas`, `versoes`, `fontes`, `referencias` e `avisos` ligadas, e o `PADROES.md` dele diz quando ligar as outras quatro. O `ajustar-epub.sh` acrescenta ao EPUB o começo da leitura e agrupa no índice os capítulos por parte (usa o `quarto inspect` e o `jq`, na pasta de `QUARTO_PROJECT_DIR` ou na atual). Ele (o livro o chama pela variável `QUARTO_PROJECT_OUTPUT_DIR`; o modelo `livro/quarto` já traz uma cópia em `codigos-fontes/templates/`, ligada por `post-render`, e a regra 28 a mantém igual à daqui) e o `renderizar-diagramas.sh` (para ver os diagramas no navegador) não fazem parte das conferências. Na máquina local: `sh codigos-fontes/testes-de-livro/executar-todos.sh <raiz-do-livro>`, de um clone deste repositório, e `sh codigos-fontes/testes-de-livro/executar-conferencias.sh <raiz-do-livro>` para as conferências de texto.

O CI roda também `shellcheck --shell=sh` em todos os scripts e o actionlint nos workflows. Os dois têm a versão fixada em `codigos-fontes/workflows/rodar-linters.sh`: o CI baixa essas versões e confere a soma de verificação; na máquina, o script avisa quando a versão é outra. A imagem do loop autônomo instala o mesmo ShellCheck, também conferido pela soma.

Fluxo deste próprio repositório: tarefa no Project 8 (o Project dele), branch `{tipo}/{resumo}/{número}`, PR com `Closes #N`.
