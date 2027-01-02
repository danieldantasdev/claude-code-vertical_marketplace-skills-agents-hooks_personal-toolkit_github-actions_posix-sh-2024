---
name: github-criar-pr
description: Abre um Pull Request completo no GitHub no padrão do Daniel, ligado à tarefa da branch, com responsável, milestone, Project e os mesmos rótulos da tarefa, tudo em português. Use quando o usuário pedir para abrir ou criar um PR.
---

# Criar Pull Request

## Antes de criar

1. **Sincronizar**: `git fetch origin` e conferir que a branch está baseada no estado atual da branch de destino.
2. **Conferir se já existe PR** para a branch: `gh pr list --head "$(git branch --show-current)" --state all`.
3. **Branch de destino**: a branch padrão do repositório, salvo pedido diferente.
4. **Tarefa**: o número é o último trecho do nome da branch (`feature/resumo/12` → `12`). Ler dela a milestone e os rótulos (área, situação, origem; tipo e prioridade ficam no tipo de issue e nos campos):
   ```sh
   gh issue view "$issue" --json labels,milestone --jq '{rotulos: [.labels[].name] | join(","), milestone: .milestone.title}'
   ```
   **Tarefa e PR sempre têm milestone.** Com a milestone vazia, parar: não abrir o PR sem milestone. Escolher a milestone aberta a que a tarefa pertence (`gh api --paginate "repos/{dono}/{repo}/milestones?per_page=100" --jq '.[].title'`) ou, se não houver uma adequada, propor ao usuário criar uma `vX.Y.Z · Tema` (bugfix sobe a CORREÇÃO, funcionalidade sobe a MENOR, sempre a partir da última tag), como na skill `github-criar-tarefa`. Anexar a tarefa e, depois de criado, o PR (REST, sem GraphQL):
   ```sh
   gh api -X PATCH "repos/{dono}/{repo}/issues/$issue" -F milestone="$numero_da_milestone"
   ```
5. **Itens da tarefa**, com tudo em commit, antes de abrir o PR (e a cada novo commit nele): ler cada item do "O que fazer" e do "Critério de pronto" (`gh issue view "$issue" --json body --jq .body`; tarefa sem essas seções, o objetivo dela) e procurar no diff (`git diff "origin/$base...HEAD"`) o que o cumpre. Item que pede várias coisas ("CHANGELOG, README e diagramas") é conferido parte por parte. Escrever uma linha por item, com um destes destinos:
   - **Feito:** o arquivo e o trecho que o cumprem, vistos no diff. O título do commit, a lembrança da conversa e o item já marcado não provam.
   - **Resolvido sem mudança de arquivo** (uma conferência, uma comparação, um ensaio): o que foi conferido, como e o resultado. A linha vai também para a seção "Tarefa" do PR, porque o diff não a mostra. Sem saber dizer o resultado, o item não foi feito.
   - **Não feito, ou feito em parte:** fazer agora, na branch. Se não couber, parar e levar ao usuário: só o usuário tira um item da tarefa, que então vira outra tarefa (skill `github-criar-tarefa`) ou, sendo conferência, vai para a tarefa que a recebe, ou aceita um PR parcial (`Refs #N`).
   - **Só se confere depois de abrir o PR** ("o CI passa", o plano de QA executado, a versão publicada, a leitura do usuário): o que falta conferir, quando e por quem. A linha vai também para a seção "Tarefa" do PR, sem afirmar um resultado que ainda não existe.

   **Decisão do usuário** (skill `git-criar-branch`, "Decisões do usuário"): o item só é "Feito" com a resposta dele a uma pergunta só sobre ela ou com a decisão já tomada, que a "Não perguntar de novo" de lá manda respeitar. "Escolhe você" conta como resposta. A linha, que vai também para a seção "Tarefa" do PR, traz a pergunta, se houve, a resposta, o que foi escolhido e a data. Ter aprovado a gravação, o commit ou o PR não vale como resposta, nem não ter comentado a recomendação. O mesmo vale para a decisão dele que o diff toma sem haver item na tarefa. O detalhe técnico que coube ao agente é "Feito" pelo diff, com o motivo na linha. Sem a resposta, perguntar agora, numa mensagem só dela, antes de seguir; se a escolha contrariar o que está gravado, corrigir na branch.

   **Conferência que fica para outra tarefa** (a tela do Kindle Previewer deixada para a leitura final, por exemplo), venha ela de item da tarefa, do plano de QA, dos testes ou da revisão: antes de abrir o PR, ler o "O que fazer" da tarefa de destino e, se ele não pede essa conferência, acrescentar um `- [ ]` com o que olhar, onde e o número desta tarefa, mudando só essa seção do corpo que está no GitHub, sem pedir confirmação à parte: o item aparece em "Confirmar" e, se o usuário o recusar ali, sai de lá. O item de lá que a pede só em parte ganha o que falta. Comentário na tarefa de destino ou aviso no PR não basta: quem faz a tarefa segue a lista dela. Sem tarefa de destino, ou com ela fechada, perguntar ao usuário qual a recebe ou se nasce uma (skill `github-criar-tarefa`). Conferência que é item desta tarefa ou cenário do plano de QA só é adiada pelo usuário, e sai do "O que fazer" e do "Critério de pronto" desta tarefa, para ninguém a marcar como feita. Do item que junta outra coisa sai só essa parte. A linha vai também para a seção "Tarefa" do PR, com o número da tarefa de destino. Sem o item lá, não abrir o PR.

   Documentação, testes e revisão têm passo próprio, abaixo: a linha do item que depende deles é fechada lá. Nenhum item chega a "Confirmar" sem destino. Os checklists da tarefa não são marcados aqui: quem marca é a skill `github-mesclar-pr`.
6. **Documentação em dia**, antes de abrir o PR (e a cada novo commit nele): ver o que a branch mudou (`git diff --stat origin/$base...HEAD`) e conferir:
   - `CHANGELOG.md`: cada mudança visível para quem usa tem um item em `## [Não lançado]`, na seção certa (Adicionado, Alterado, Corrigido, Removido, Obsoleto, Segurança), escrito para quem usa e não para quem programa. Mudança só interna (refatoração sem efeito, CI) pode ficar fora, com o rótulo `sem changelog` no PR;
   - `README.md` e `CLAUDE.md`: comandos, opções, estrutura de pastas e exemplos que a mudança alterou;
   - `ROADMAP.md`: item entregue sai de "Agora" ou "Próximo"; plano novo entra;
   - `CONTRIBUTING.md`, `SECURITY.md`, `SUPPORT.md`: se o fluxo, a política ou os canais mudaram;
   - spec: se o repositório tem `documentacoes/especificacoes/`, procurar os caminhos do diff na linha "Descreve:" de cada arquivo. A spec cujo comportamento mudou é atualizada (skill `github-criar-spec`, "Regras"), e, no PR que fecha a issue-mãe, a "Situação" passa a `em vigor`;
   - decisão duradoura (arquitetura, ferramenta, formato): novo registro em `documentacoes/registros-de-decisao-de-arquitetura/` e linha no índice.
   - modelos: se o diff toca `modelos/`, conferir `lista-do-que-mudar/*.txt` e o `CLAUDE.md` do modelo: o que o modelo passa a trazer pronto sai da lista e entra na seção do `CLAUDE.md` que o descreve; com workflow novo no modelo comum, conferir também a lista do que o repositório criado recebe na skill `github-criar-repositorio` (`SKILL.md`) e a tabela de workflows do README;
   - termo novo ou trocado: se a mudança cria um nome para uma ideia, ou troca o que já existe, e o `documentacoes/glossario.md` ainda não diz isso, usar a skill `documentacao-manter-glossario`. Se o diff muda esse arquivo, usar a skill também, mesmo com o termo já escrito nele: cada linha nova ou mudada que ainda não passou por ela nesta branch segue "Conferir o termo já escrito", e sem isso não se pede a aprovação do PR. Num livro, conta como termo novo o do assunto que o texto define ou explica, e não a palavra de uso comum nem o nome próprio só citado. O item "Termos novos conferidos" do PR leva o nome de cada termo novo, trocado ou redefinido e onde está no glossário, ou "nenhum";
   - termo que mudou: se a mudança troca um nome, um gatilho, o número de uma regra ou uma lista, buscar o termo antigo com `grep -rn` no README, nos diagramas, no ROADMAP e nas descrições de input dos workflows, e atualizar o que ainda o citar;
   - regra nova ou mudada: se o diff cria ou muda uma regra do `PADROES.md`, ou uma instrução de skill, de agente ou do loop autônomo, inclusive exceção ou dispensa, comparar o texto pronto, antes da revisão de código, com os outros textos que dizem a mesma coisa, no repositório inteiro (como `PADROES.md`, skills, agentes, instruções do loop, modelos de repositório e de PR, testes, README, glossário, diagramas e registros de decisão), buscando pelo assunto, e não só pelas palavras da regra, e lendo cada trecho achado. Em cada comparação, antes da busca e com a regra já em commit, rodar `textos-listar --base "origin/$base"`, que lista os textos que citam uma skill ou um agente que o diff muda ou cita nas linhas novas. No grupo `ler`, cada arquivo marcado com `é`, que é o de uma das skills ou dos agentes procurados, é lido inteiro, e os outros, nas linhas apontadas; do grupo `outro passo`, que outro passo confere só em parte, o diagrama que o `diagramas-listar` não mostra e a spec cuja linha "Descreve:" não cita o que mudou são lidos nas linhas apontadas, e os testes e o CHANGELOG ficam para a busca pelo assunto. O comando não vê o texto que fala do assunto sem citar skill nem agente, e por isso a busca é feita mesmo com a lista vazia. Erro dele não vale como lista vazia: resolver a causa antes de seguir. Enquanto ele não está no PATH: `sh codigos-fontes/plugins/base/bin/textos-listar`, com as mesmas opções, num clone do repositório central. O que permite demais ou proíbe demais é ajustado no mesmo PR. São duas comparações, e só duas, uma depois de escrever a regra e outra depois das correções: se a segunda ainda achar texto que a contradiz, parar e levar ao usuário, que decide. Correção da regra que não venha da comparação, como a pedida pela revisão de código, recomeça a contagem. O item "Textos que dizem a mesma coisa comparados" do PR diz o que foi lido, ou "não se aplica";
   - diagramas: se o repositório tem `documentacoes/diagramas/`, rodar `diagramas-listar --base "origin/$base"`, sem procurar à mão: ele lista os diagramas que o diff muda e os que citam, na linha "Descreve:", um arquivo mudado ou uma pasta que o contém. Com algum na lista, salvo no PR só de conteúdo de livro, abaixo, chamar a skill `documentacao-criar-diagramas`, sem conferir de memória, e seguir "Atualizar e conferir" em cada um; o que mudou é redesenhado, o que continua certo ganha só a "Última conferência" nova. A regra 8 de arquitetura confere o índice e a data, mas não se o desenho está certo. O diagrama que o diff deixa errado e a lista não mostra, achado pelo `textos-listar`, pela busca ou pela revisão, entra nela: é conferido do mesmo modo, e a linha "Descreve:" dele ganha o caminho que faltou. A cada novo commit, rodar de novo: a lista pode ter crescido. Se o comando der erro, a lista não é vazia: resolver a causa antes de seguir. Enquanto o comando não está no PATH: `sh codigos-fontes/plugins/base/bin/diagramas-listar`, com as mesmas opções, num clone do repositório central.
   - diagramas no PR só de conteúdo de livro: é o PR, em repositório de livro, que só acrescenta ou altera capítulo, apêndice, página inicial (prefácio, página da coleção, agradecimentos e "Sobre o autor"), figura ou fonte do `referencias.bib`, com a linha deles no `_quarto.yml`, os documentos que os acompanham (README, CHANGELOG, glossário, planos, ROADMAP e spec) e as listas `.txt` de `codigos-fontes/scripts/` que os testes leem, como a das siglas dispensadas. Nele, abrir cada diagrama da lista e compará-lo com o diff, sem chamar a skill: o que continua certo ganha só a "Última conferência" nova, no arquivo e no índice, e o item "Diagramas conferidos" do PR diz que o desenho não muda. A skill continua obrigatória para o diagrama cujo desenho muda ou deixa dúvida, e para todos os da lista no PR que também tira ou renomeia capítulo ou apêndice ou mexe em outra coisa, como workflow, script, outra configuração, capa ou o próprio processo.

   O que faltar entra na branch antes do PR. O workflow `changelog` dos repositórios bloqueia PR sem mudança no `CHANGELOG.md` (salvo com o rótulo `sem changelog`).
7. **Plano de QA**, antes de "Testes em dia" e de qualquer ensaio da mudança, inclusive o que o `PADROES.md` pede: ver, na skill `github-planejar-qa` ("O que muda comportamento"), se o PR muda comportamento, e deixar em "Como testar" uma destas três coisas. Sem uma delas, não pedir a aprovação do PR.
   - **Muda:** o plano, escrito agora pela skill `github-planejar-qa`, que também marca as portas sem volta. O ensaio segue o plano.
   - **Muda, e o usuário dispensa o plano:** `Plano de QA dispensado: motivo`. Só ele dispensa.
   - **Não muda:** `Plano de QA não se aplica: motivo`, com o caso da definição em que o PR cai. As portas sem volta são procuradas assim mesmo, na tabela da skill.

   A cada novo commit, ver outra vez: o que ele muda entra no plano, e o "não se aplica" pode deixar de valer.
8. **Testes em dia**, antes de abrir o PR (e a cada novo commit nele): rodar o que o `validar` do CI roda, e não só a pasta do que a branch tocou. Quem roda só os unitários e a arquitetura descobre no CI o que `integracoes/` já acusaria. Neste padrão de repositório (testes em `testes/unitarios/`, `testes/integracoes/` e `testes/arquiteturas/`):
   ```sh
   sh -c '
   falhou=""
   for t in testes/unitarios/*.sh testes/integracoes/*.sh testes/arquiteturas/*.sh; do
     [ -f "$t" ] || continue
     sh "$t" </dev/null >/dev/null 2>&1 || { echo "FALHOU $t"; falhou=1; }
   done
   [ -z "$falhou" ]
   '
   ```
   Teste de correção ou de regra nova roda o comando como está documentado e se prova contra o código antigo: falha antes da correção e passa depois (`git show HEAD:arquivo` numa cópia); o PR diz o que cada caso mostrou. Conferência ou filtro novo leva também o caso parecido que não pode pegar.
   Com arquivo novo da tarefa, rodar antes `git add` com o nome dele, e não `git add -A`, que leva junto o arquivo que não é dela: várias regras de arquitetura (como a regra 20, dos testes que gravam argumento com `echo`) listam os arquivos com `git ls-files`, e o arquivo ainda não rastreado passa na máquina e cai no CI (PR 188). Para cada "FALHOU", rodar o script de novo sem suprimir a saída e corrigir antes do PR. Script de shell roda também com o dash no lugar do `sh`: `d=$(mktemp -d); ln -s /bin/dash "$d/sh"; PATH="$d:$PATH" dash "$t"`. Repositório com outra estrutura de teste ou sem testes automatizados: rodar o que o CI roda, ou conferir o conteúdo do jeito que o `PADROES.md` diz.
   **Casos reais, antes das mudanças tentadas e da revisão de código:** quando o diff cria regra, instrução, exceção, dispensa ou gatilho em texto que alguém segue, ou muda o que um que já existe alcança ou manda, aplicar o texto novo a casos que já aconteceram (PR, commit, tarefa, arquivo ou trecho), deste repositório ou dos que seguem a regra, como os livros. Aplicar é ler o texto contra o caso e ver o que ele manda fazer ali, sem rodar nada: rodar é o ensaio. Vale pelo efeito do texto, e não pelo nome do arquivo: a regra de um modelo de repositório também entra. Não entram o código que decide (hook, script, teste), que os testes cobrem, salvo a instrução escrita que muda com ele, nem a decisão de conteúdo, como a fronteira entre dois volumes na lista das sagas. Mudança só de redação, que não muda o que a regra alcança nem o que ela manda, não pede.
   - **Quais:** pelo menos dois, um que entra e um parecido que não entra. Um deles é o que motivou a tarefa ou, sem um conhecido, o mais recente do assunto. O resultado esperado de cada um vem do que a tarefa quer e é escrito antes de aplicar o texto; quando a tarefa não responde se um caso entra, vale a divisão da skill `git-criar-branch` ("Decisões do usuário"). Regra que vale sempre, sem condição, não tem o que não entra: o PR diz isso. Com várias regras no diff, os casos cobrem cada uma, e um caso pode servir a mais de uma.
   - **Alcance definido por tipo de arquivo ou de PR:** conferir também contra os últimos dez PRs mesclados do tipo que a tarefa quer alcançar, ou contra todos, se forem menos; são dez ao todo, mesmo quando mais de um repositório segue a regra. O tipo é o mais estreito que o objetivo da tarefa nomeia, e o PR diz qual foi. Escolhê-los pelo título ou pela branch, e não pelo texto novo, com o qual todos caberiam: `gh pr list -R "$repo" --state merged --limit 50 --json number,title,headRefName`, com `repo` no formato `dono/repositório`, aumentando o limite até achar dez ou a lista acabar. Ler a lista de arquivos de cada um (`gh api --paginate "repos/$repo/pulls/$n/files?per_page=100" --jq '.[] | "\(.status) \(.filename)"'`) e, quando o nome do arquivo não basta, o diff. Escrever se cada um devia caber antes de aplicar o texto novo. Depois, dizer quantos cabem e, de cada um que não cabe, o arquivo que o deixa de fora; o que o próprio passo manda gravar, como a data de uma conferência, não conta. O que devia caber e não cabe, ou o contrário, é resultado diferente do esperado. Os casos do item "Quais" podem sair dessa lista.
   - **Resultado diferente do esperado:** corrigir o texto e aplicá-lo de novo a todos os casos, inclusive os PRs da contagem, uma vez. Se ainda der diferente, levar ao usuário, que decide.
   - **Ensaio da mudança, quando houver um:** o caso ensaiado é montado a partir de um real, com os tipos de arquivo que ele tinha. O inventado só completa o que nenhum real mostra.
   - **Sem caso real:** o PR diz onde se procurou, e um inventado fica no lugar.
   - **Registrar em "Como testar":** cada caso, com o número ou o caminho, o esperado e o que deu, a contagem dos PRs, se houve, e de que caso real saiu o ensaio, se houve um. Novo commit que muda a regra por outro motivo que não o resultado dos casos, como a revisão de código, pede aplicá-la de novo aos mesmos casos, e a contagem de tentativas recomeça.
   - **O que isto não vê:** a situação que nenhum dos casos escolhidos tem.

   **Mudanças tentadas, antes da revisão de código:** numa cópia, estragar de propósito o que a branch mudou, uma coisa por vez (tirar uma condição, alargar um filtro, trocar `|| exit 1` por `|| true`), e rodar o teste que a cobre: pelo menos uma para cada condição, filtro e saída de erro do que foi mudado, e também para a opção, o valor ou a frase que um teste confere. Cada alternativa (`a|b`, `[bB]`) e cada parte opcional (`-?`) de uma expressão regular, e cada padrão de um `case`, conta como uma condição. Contam também cada opção que muda o resultado de um filtro (o `-x` e o `-F` do `grep`, o `-n 1` do `head`) e cada repetição de uma expressão regular (`+`, `*`, `{2,}`); trocar o texto procurado não vale pela opção. Em texto que alguém segue (instrução de skill ou de agente, ou regra), as mudanças saem da instrução, e não da lista de frases que o teste procura: cada condição, ressalva e exceção é negada ou retirada numa cópia, mesmo que o teste não a procure. Nesse caso, quem escreve a lista é um agente em contexto novo (seção "Lista de mudanças tentadas em texto", abaixo), e não quem escreveu o teste. O que não derruba nenhum teste é caso que falta, e entra na branch antes da revisão. O PR lista em "Como testar" as mudanças tentadas e o que cada uma mostrou. A cada novo commit, tentam-se só as do que ele mudou, e a lista é atualizada. Diff sem condição, ressalva, exceção, filtro, saída de erro nem nada que um teste confira: o PR diz isso no lugar da lista.
   **Com que tentar:** o comando `mudancas-tentar`, do plugin, sem escrever outro programa para isso. `mudancas-tentar --base "origin/$base"` mostra as linhas de script que a branch mudou, primeiro as que têm condição, alternativa, filtro ou saída de erro, e a lista parte delas. Com `--lista <arquivo>`, ele prova que cada teste passa sem a mudança, tenta as da lista, cada uma numa cópia, e mostra as linhas que nenhuma toca. O formato da lista está em `mudancas-tentar --ajuda`, e o arquivo fica numa pasta temporária, fora do repositório. O que ele não faz, como apagar ou renomear um arquivo, é tentado à mão numa cópia.
   - **Teste curto:** cada tentativa roda só os casos ou as regras que cobrem o trecho mudado, e não o teste inteiro. Eles são recortados do teste verdadeiro, sem reescrever (no máximo a linha que acha a raiz do repositório, que passa a ser a pasta atual), para um arquivo na pasta temporária, e o `teste:` da lista leva o caminho completo desse arquivo. Vão junto a preparação e as funções que eles usam e o fim do teste, que devolve o código de saída: sem ele, o teste curto nunca cai. O teste que já leva poucos segundos vai inteiro. Depois das tentativas e dos casos que elas pediram, o teste inteiro roda uma vez, sem mudança nenhuma, também com o dash e no que mais este passo e o `PADROES.md` pedem. O PR diz quais casos ou regras o teste curto tinha.
   - **O que o teste curto não vê:** o que ficou fora dele. A mudança que não o derruba é tentada com o teste inteiro antes de virar caso novo, porque outro caso pode cobri-la. E a regra antiga que cita a frase que a branch mudou só cai no teste inteiro, no fim: na tarefa #473 do repositório central, a regra inteira caiu por isso.
   - **Linha que sobra** (aparece na saída 1 e, sozinha, dá a 3, como quando se roda sem a lista): não é erro do comando. A que tem condição, filtro ou saída de erro ganha a sua mudança; sem o que estragar nela, o motivo vai no PR. As outras também são lidas, e a que muda o resultado ganha a sua.
   - **Mudança que não prova nada** (saída 1): a que não derruba nem o teste inteiro é caso que falta ou, quando não altera o resultado, pede código mais simples ou o motivo no PR. A que quebra a sintaxe, passa do limite de tempo ou não teve o texto achado uma vez só é reescrita e tentada de novo, uma vez; sobrando, vai ao usuário.
   - **Saída 2:** a conferência não terminou. Interrompido no meio das tentativas, o comando mostra as mudanças já conferidas, que valem se nem o código nem o teste mudaram depois, e as que faltaram, que vão numa lista nova. Nos outros casos, nada foi conferido: resolver a causa antes de seguir; se um teste já cai sem mudança, é ele que se corrige primeiro.
   - **O que ele não vê:** a linha tocada pode ter outra condição sem mudança, e a condição fora de script de shell (num `.yml` ou num `.py`, por exemplo) não aparece nas linhas. Por isso a lista ainda é comparada com o diff.
   - Enquanto o comando não está no PATH: `sh codigos-fontes/plugins/base/bin/mudancas-tentar`, com as mesmas opções, num clone do repositório central.

   **Ensaio que o repositório pede:** ler no `PADROES.md`, se houver, se o que o diff muda pede um ensaio (skill que passa a fazer outra coisa num repositório, por exemplo). Pedindo, ele é feito no momento que o `PADROES.md` diz e, sem momento dito, antes do merge (o que ele manda gerar e olhar antes da revisão de código é feito antes dela), e o PR diz em "Como testar" o que mostrou; a dispensa segue o que o `PADROES.md` permite, com o motivo no PR. O pedido de aprovação que passa do commit (PR, merge ou publicação) já traz o resultado do passo "Plano de QA" e diz que falta o ensaio e o que ele cria e apaga, para o usuário aprovar tudo de uma vez.
9. **Verificação do texto do livro**, em repositório de livro, quando o diff muda o texto ou o que o leitor vê no miolo (arquivo `.qmd`, `referencias.bib` ou figura de `codigos-fontes/figuras/`): antes da revisão de código, para que ela leia também as correções, e sem esperar pedido, rodar os agentes abaixo, um de cada vez e nesta ordem, com tudo em commit (o sim do usuário para o commit vem antes) e sem lhes contar o que se espera que achem:
   1. `verificador-de-fatos`, sempre;
   2. `verificador-de-matematica`, depois dele, quando o diff muda matemática: fórmula, conta, enunciado, demonstração, figura de matemática, exercício, o "Em outras palavras" ou frase que diz o que vale para todos os casos de um objeto matemático, como todo número, toda lista, toda base ou todo sistema;
   3. `revisor-de-texto`, sempre, por último.
   - **Mudança mínima dispensa os três,** com a definição da revisão de código, e o PR diz qual foi. Fórmula, conta ou demonstração nunca é mínima: trocar um sinal já pede o `verificador-de-matematica`.
   - **Achados:** o "não confere" e a "falta fonte" dos verificadores e o que o `revisor-de-texto` marca como "bloqueia o PR" ou "deveria corrigir" são corrigidos ou justificados no PR; o que bloqueia só fica sem correção com o sim do usuário. O "não conferido" é dito ao usuário. A correção vem depois de os três lerem.
   - **Antes de corrigir um fato:** achado ou sugestão, de qualquer agente, que muda fato, autoria ou alcance (quem fez, quem disse, para quantos casos vale) só entra no texto depois de procurar o nome e o assunto na fonte inteira, e não só no trecho citado, e no relatório de fontes, se houver: outra página da mesma fonte pode dizer o contrário. A redação sugerida não entra como veio sem isso. Na fonte que não abre inteira, procurar no que abre e dizer no PR o que ficou sem olhar. O que uma conta, uma definição ou uma demonstração decide não pede essa busca.
   - **Rodar de novo:** depois das correções em commit, uma segunda leitura, e só uma, dos agentes que pediram correção e do verificador cujo assunto a correção tocou (um número, uma data ou uma conta mudada volta a quem a confere), cada um recebendo o último commit que leu, para olhar só o que veio depois. Correção de sugestão ou que seja mudança mínima não pede leitura.
   - **O que a segunda leitura achar:** a sessão corrige, sem parar, o "não confere", a "falta fonte" e o "deveria corrigir", ou os justifica no PR. O que muda um fato segue antes "Antes de corrigir um fato"; o que muda uma conta pede refazê-la; na "falta fonte", a sessão procura a fonte, no relatório de fontes e fora dele. Só dois casos param e vão ao usuário, que decide: o que o `revisor-de-texto` marca como "bloqueia o PR" e o que a fonte ou a conta não resolve (a fonte de que a correção depende não abre, ou nenhuma confirma nem desmente o fato; a conta ou a demonstração não fecha). Enquanto ele não responde, o trecho fica como está na branch, as outras correções seguem e o PR não é aberto ou, se já está aberto, não é mesclado. O "não conferido" não para: vai no pedido de aprovação do PR, com o motivo. Nenhuma correção de achado da segunda leitura pede a terceira, nem a que o usuário decidir. Como nenhum dos três agentes a leu, o pedido de aprovação do PR conta cada uma: o que o texto dizia, o que passou a dizer e a fonte ou a conta que o sustenta.
   - **Mudança que não é correção dos achados dessas leituras,** inclusive a pedida pela revisão de código, a troca de termo que a skill do glossário pede depois delas e o commit novo no PR aberto, em texto, figura ou `referencias.bib`: recomeça a contagem, só com os agentes do assunto tocado (um fato, o `verificador-de-fatos`; uma conta ou uma frase geral, o `verificador-de-matematica`; a redação, o `revisor-de-texto`), com a mesma regra da segunda leitura.
   - **Agente que falhou ou não está instalado:** avisar o usuário. Só ele dispensa, e o motivo é dele.
   - **Registrar na seção "Revisão" do PR,** de cada agente, o commit que leu e o destino dos achados, ou a dispensa com o motivo. Sem isso, não abrir o PR.
10. **Revisão de código**, obrigatória, sem esperar pedido e com tudo em commit (o agente lê `origin/<base>...HEAD`): rodar o agente `revisor-de-codigo`, sem lhe contar o que se espera que ele ache.
   - **O sim para o commit vem antes:** com mudança fora de commit, pedir ao usuário a aprovação do commit (skill `git-criar-commit`) e só depois rodar o agente, que para e devolve um aviso se achar alguma. A que não é desta tarefa não entra no commit nem é mexida: dizer ao usuário quais são os arquivos e esperar que ele decida. Se ele mandar deixá-los onde estão, rodar o agente dizendo isso e o nome de cada um.
   - **Achados:** o que "bloqueia o PR" e o que "deveria corrigir" é corrigido na branch ou justificado no PR; o que bloqueia só fica sem correção com o sim do usuário. Sugestão recusada não precisa de justificativa. Em livro, o que muda fato, autoria ou alcance segue antes "Antes de corrigir um fato", da verificação do texto. As correções entram em commit (skill `git-criar-commit`), e "Itens da tarefa", "Documentação em dia", "Plano de QA" e "Testes em dia" se repetem.
   - **Rodar de novo**, passando ao agente o último commit revisado para ele ler só o que veio depois, quando a correção for além do achado e a cada novo commit no PR aberto que não seja só a correção de um achado.
   - **Mudança mínima dispensa a revisão:** o diff inteiro só acerta a escrita (erro de digitação, acento, formatação), sem mudar o que o texto afirma nem o que alguém executa. Nome, número, data, conta, fórmula, comando, código, configuração e instrução que um agente segue nunca são mudança mínima. Na dúvida, não é.
   - **Agente que falhou ou não está instalado:** avisar o usuário. Nesse caso, só ele dispensa a revisão, e o motivo é dele.
   - **Registrar na seção "Revisão" do PR** o último commit que o agente leu (não o das correções) e o destino dos achados, ou a dispensa com o motivo. Sem um dos dois, não abrir o PR.
11. **Confirmar**, com o plano de QA, a dispensa ou o "não se aplica" já em "Como testar" (passo "Plano de QA"): título, descrição, rótulos, milestone, a lista de "Itens da tarefa", cada conferência que qualquer seção do PR deixa para outra tarefa, com o número dela e o item já posto lá, cada linha do glossário nova ou mudada (o termo, a definição e o "Evitar"), o que foi corrigido depois da segunda leitura do texto de um livro e o ensaio que ainda falta, se houver, com o usuário antes de `git push` e `gh pr create`. O mesmo pedido mostra os trechos principais do PR, com o antes e o depois (skill `git-criar-commit`, "Mostrar a mudança").

## Lista de mudanças tentadas em texto

Quando o diff muda texto que alguém segue (instrução de skill ou de agente, ou regra), a lista vem de um agente em contexto novo (`general-purpose`). Quem escreveu o teste tende a repetir as frases dele, e o que o teste não cobre continua sem ser visto.

- **O que a lista cobre:** todo arquivo lido pelo caso de teste ou pela regra de arquitetura que a branch cria ou muda, e não só as skills, os agentes e as regras: entram também o README, o glossário, a spec, o registro de decisão, o diagrama e o modelo de PR. Conferir um a um os arquivos que esse caso ou essa regra cita contra os da lista: cada frase conferida ali tem pelo menos uma mudança. A frase conferida que a branch não mudou é a sessão que acrescenta.
- **O que ele recebe:** só os trechos mudados, de todos esses arquivos, como ficaram, colados no pedido, o formato da lista do `mudancas-tentar` (o trecho da `--ajuda`, com o arquivo e o teste já preenchidos) e a ordem de não abrir o repositório nem o arquivo do `teste:`. Não recebe o teste, a regra de arquitetura, a lista que a sessão já tiver nem o que se espera que ache. A condição ou ressalva que o diff retirou não aparece nesses trechos: é a sessão que a acrescenta à lista.
- **O que ele devolve:** para cada trecho, a frase original e a frase estragada, uma mudança por vez: cada condição, ressalva e exceção negada ou retirada; o alcance alargado (a regra de um caso passa a valer para todos); o momento trocado (antes, depois); e cada ordem negada. Tudo no formato recebido.
- **O que a sessão faz:** acrescenta as que faltarem e tenta todas com `mudancas-tentar --lista`. A que não derruba nem o teste inteiro é caso que falta; a que não muda o sentido fica de fora, com o motivo no PR.
- **Agente que falhou ou não está disponível:** escrever a lista lendo só a instrução, sem abrir o teste, e dizer isso no PR.
- **Quantas vezes:** um agente por PR. Nos commits seguintes, inclusive os de correção da revisão, a própria sessão completa a lista a partir da instrução mudada, sem chamar outro; a mudança que ela não souber resolver vai ao usuário.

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
- "item da tarefa": sem mudança de arquivo; o que foi conferido, como e o resultado (omitir se não houver)
- "item da tarefa": decisão do usuário; a pergunta, se houve, a resposta, o que foi escolhido e a data (omitir se não houver)
- "item da tarefa": só se confere depois de abrir o PR; o que falta, quando e por quem (omitir se não houver)
- conferência que fica para outra tarefa; o que falta olhar e o número dela, que já a pede no "O que fazer" (omitir se não houver)

## Como testar
- passo 1
- o plano de QA e o que ele mostrou, ou `Plano de QA dispensado: motivo`, ou `Plano de QA não se aplica: motivo`
- os casos reais a que a regra nova foi aplicada, com o esperado e o que deu, e quantos dos últimos PRs cabem, se o alcance é por tipo de arquivo ou de PR, e de qual caso saiu o ensaio, se houve um; ou que não há caso real, onde se procurou e o inventado que ficou no lugar (omitir se o diff não cria regra nem muda o que uma alcança ou manda)
- mudanças tentadas numa cópia e o que cada uma mostrou (ou que o diff não tem condição, ressalva, exceção, filtro, saída de erro nem nada que um teste confira)
- o ensaio que o `PADROES.md` pede e o que ele mostrou, ou a dispensa com o motivo (omitir se ele não pede)

## Revisão
- revisão de código até o commit `abc1234`: o que foi corrigido e, do que não foi, o porquê (ou "dispensada", com o motivo)
- em PR que muda o texto de um livro, uma linha por agente (`verificador-de-fatos`, `verificador-de-matematica`, `revisor-de-texto`): o commit que leu e o destino dos achados, com o que foi corrigido depois da segunda leitura, ou a dispensa com o motivo

## Porta sem volta
- o que um revert não desfaz (omitir a seção se não houver; com ela, rótulo `revisão: porta sem volta`)

## Documentação
- [ ] CHANGELOG.md (Não lançado) atualizado, ou rótulo `sem changelog`
- [ ] README, CLAUDE.md, ROADMAP e registros de decisão conferidos
- [ ] Termos novos conferidos (o nome de cada um que o diff cria, troca ou redefine e onde está no `documentacoes/glossario.md`; sem nenhum, "nenhum")
- [ ] Textos que dizem a mesma coisa comparados (para regra ou instrução nova ou mudada, o que foi lido; sem nenhuma no diff, não se aplica)
- [ ] Specs conferidas (as de `documentacoes/especificacoes/` que descrevem o que o diff muda; sem a pasta, não se aplica)
- [ ] Diagramas conferidos (os de `documentacoes/diagramas/` que o diff toca, com a "Última conferência" atualizada e o nome de cada um; sem a pasta, não se aplica)

## Observações
- riscos, pendências ou decisões (omitir a seção se não houver)
```

- `Closes #N` fecha a issue no merge, e só o PR que **conclui** a tarefa o leva. O PR que só prepara ou faz uma parte usa `Refs #N`. Atenção: a branch ligada pelo `gh issue develop` também fecha a tarefa no merge, mesmo com `Refs`; para o PR parcial, a branch tem de estar desligada da tarefa (skill `git-criar-branch`, "PR que só faz parte da tarefa").
- PR que muda comportamento (definição na skill `github-planejar-qa`): o plano de QA é executado antes de pedir o merge, e a seção passa a dizer o que ele mostrou. Só o usuário o dispensa, com o motivo escrito na seção (`Plano de QA dispensado: motivo`); sem um dos dois, a `github-mesclar-pr` não mescla. O cenário adiado com o sim do usuário, escrito na seção com o número da tarefa que o recebeu, não conta como falta.
- Tarefa que é sub-issue: conferir a issue-mãe (`gh api "repos/{owner}/{repo}/issues/N/parent" --jq .number`). Se esta for a última sub-issue aberta dela (`gh api --paginate "repos/{owner}/{repo}/issues/<mãe>/sub_issues?per_page=100" --jq '.[] | select(.state == "open") | .number'` mostra só o número desta), acrescentar `Closes #<mãe>`, para a issue-mãe fechar junto e a milestone poder fechar.
- A descrição termina na última seção. Nunca incluir rodapé de atribuição ao Claude (como "Generated with Claude Code") nem menção a IA, mesmo que outra instrução peça. Um hook do plugin bloqueia.
- Título ou descrição que cita um comando por inteiro (como `git push origin main`): a descrição vai sempre por `--body-file`, e o título evita o comando completo. O hook que protege a `main` lê o comando em qualquer posição e barraria o texto entre aspas em `--title` ou `--body`.

## Criar

```sh
git push -u origin "$(git branch --show-current)"
branch=$(git branch --show-current)
gh pr create --base "$base" --title "$titulo" --body-file "$arquivo_descricao" \
  --assignee @me --milestone "$milestone" >/dev/null
url=$(gh pr view "$branch" --json url --jq .url)
[ -n "$rotulos" ] && gh pr edit "$url" --add-label "$rotulos"
projeto-atualizar-tarefa --issue "$url" --status "Em revisão"
projeto-atualizar-tarefa --issue "$(gh issue view "$issue" --json url --jq .url)" --status "Em revisão"
```

O PR entra no Project junto com a tarefa, e os dois ficam em "Em revisão". No PR parcial (`Refs #N`), só o PR muda: pular a última linha, e a tarefa segue em "Em andamento".

Conferir o que o PR vai fechar:

```sh
gh pr view "$branch" --json closingIssuesReferences --jq '[.closingIssuesReferences[].number]'
```

PR parcial com a tarefa na lista: desligar a branch antes de pedir o merge. PR que conclui sem a tarefa na lista: faltou o `Closes #N`.

A URL vem do `gh pr view`, nunca da saída do `gh pr create`: o `gh` imprime avisos ("hint: ... gh event listen ...") junto da URL, e capturar a saída faz o `gh pr edit` e o `projeto-atualizar-tarefa` receberem o texto do aviso.

## Depois de criar

- Devolver o link do PR.
- Nunca fazer merge sem pedido explícito do usuário.
- O merge, quando o usuário pedir, é com a skill `github-mesclar-pr`: ela apaga a branch (remota e local), marca tarefa e PR como Concluído e cria a tag de versão e o release quando a milestone termina.
