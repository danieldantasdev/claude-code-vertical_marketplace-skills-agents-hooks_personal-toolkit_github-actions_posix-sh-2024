# Glossário

Uma palavra para cada ideia. O agente usa estes termos em código, textos, tarefas e PRs, e a skill `documentacao-manter-glossario` registra os novos. Um termo novo entra quando uma entrevista ou uma revisão o fixa; um termo trocado fica em "Evitar".

| Termo | O que é | Evitar |
| --- | --- | --- |
| Adoção | Levar um repositório que já existe ao padrão, sem sobrescrever o que ele tem (skill `github-adotar-repositorio`) | migração |
| Diagnóstico | Comparação de um repositório que já existe com o que está escrito nele, que termina num relatório com tarefas propostas, sem alterar arquivos; o de um erro só é o diagnóstico de erro | auditoria |
| Repositório central | Este repositório: fonte das regras, skills, agentes, hooks, modelos de repositório e workflows que os outros seguem. O "vertical" do nome do repositório é só parte do nome | repo vertical, repo de ferramentas |
| Kit | O conjunto de regras, modelos de repositório, skills e workflows do repositório central que um repositório novo ou adotado recebe, e que o ADR001 do repositório novo registra | pacote, boilerplate |
| Repositório filho | Repositório que instala o plugin `base` e segue o repositório central; tem o tópico `claude-code` | projeto filho |
| Modelo de repositório | Conjunto de arquivos em `codigos-fontes/plugins/base/modelos/` de onde nasce um repositório novo: `comum/`, mais um tipo opcional: `backend/dotnet`, `frontend/node` ou `livro/quarto` | template, modelo (sozinho) |
| Modelo de linguagem | O modelo do Claude que roda uma conversa ou um agente (Fable, Opus, Sonnet, Haiku) | modelo (sozinho) |
| Modelo sugerido | Campo da tarefa com a família do modelo de linguagem que vale a pena usar nela, sem a versão; repete-se com o motivo no descritivo (skill `github-criar-tarefa`), e a sessão passa a usá-lo ao começar a tarefa (skill `git-criar-branch`) | modelo recomendado, modelo da tarefa |
| Esforço de raciocínio | Quanto o modelo de linguagem pensa antes de responder (Baixo, Médio, Alto, Extra, Máximo); campo da tarefa, ao lado do modelo sugerido | effort, esforço (esse é o tamanho do trabalho) |
| Esforço | Campo da tarefa que mede o tamanho do trabalho (Alto, Médio, Baixo), e não quanto o modelo de linguagem pensa | complexidade |
| Plugin | Pacote do Claude Code com skills, agentes, hooks e comandos; aqui, o `base` | extensão |
| Checagem | Resultado de um job do CI num PR, que a proteção da `main` pode exigir para o merge | check, status check |
| Suíte de checagens | Grupo de checagens que o GitHub cria para cada execução de workflow num commit; a nova tentativa da mesma execução fica na mesma suíte | check suite |
| Conferência de texto | Script `conferir-*.sh` do repositório central que confere um livro contra o `PADROES.md` e o glossário (termos, aspas, versões, fontes, citações, siglas, apêndices, referências cruzadas, status, avisos ao leitor). Roda na raiz do livro, sem argumento, pelo job `conferencias`; não é regra de arquitetura nem teste unitário | verificação de texto, lint do livro |
| Executor | Script `executar-*.sh` do repositório central que roda um tipo de teste de livro (ou todos) e devolve 0 se passou, 1 se algo reprovou | runner |
| Skill | Instrução em `SKILL.md` que o agente segue para um tipo de trabalho | prompt, receita |
| Agente | Subagente do Claude Code com contexto próprio: os do plugin, em `agents/`, e os que já vêm com o Claude Code, como o `general-purpose` | bot |
| Hook | Script que o Claude Code ou o git rodam num momento fixo (antes de um comando do agente, no início da sessão, antes de um push) e que pode bloquear a ação | gatilho |
| Comando | Script em `bin/` que fica no PATH enquanto o plugin está ativo | utilitário |
| Trava | Arquivo que uma execução cria antes de começar e apaga no fim, para que outra não rode ao mesmo tempo | lock, bloqueio (esse é entre tarefas) |
| Tarefa | Issue completa no GitHub Project do repositório: tipo, campos, milestone e Status | card, ticket |
| Tarefa vertical | Tarefa que entrega um comportamento inteiro, atravessando todas as camadas, que dá para demonstrar sozinho; o contrário é cortar por camada | fatia vertical, tracer bullet |
| Issue-mãe | A tarefa que acompanha uma spec: aponta para o arquivo dela, e as tarefas verticais ficam ligadas a ela como sub-issues | épico, issue pai |
| Sub-issue | Tarefa ligada a uma issue-mãe pelo recurso de sub-issues do GitHub | subtarefa |
| Bloqueio | Ligação "bloqueada por" do GitHub entre duas tarefas: uma só começa quando a outra fecha. Dependência de algo de fora do repositório usa o rótulo `situação: bloqueada` | dependência (entre tarefas) |
| Autônoma | Tarefa que um agente termina sem parar para perguntar (rótulo `execução: autônoma`) | AFK |
| Com humano | Tarefa que precisa de uma decisão ou conferência do Daniel no meio (rótulo `execução: com humano`) | HITL |
| Spec | Descrição do estado final de uma mudança grande, num arquivo de `documentacoes/especificacoes/`, de onde saem as tarefas verticais; muda no mesmo PR que muda o que ela descreve (ADR015) | PRD |
| Spec do livro | A spec de um volume inteiro: público, recorte, nível de matemática, capítulos com objetivo e fontes, e o que fica para outro volume. Fica no repositório do volume e só vira tarefas depois de o Daniel aprovar (ADR014) | plano do livro |
| Modelo de especificação | O arquivo em branco, no modelo de repositório `livro/quarto`, que vira a spec do livro quando é preenchido | template da spec, modelo (sozinho) |
| Sumário | No livro, o `documentacoes/sumario.md`: as milestones, o que cada uma entrega e até quando; os capítulos ficam na spec do livro | cronograma, índice |
| Divisão padrão das entregas | As milestones com que o sumário de um livro nasce: estrutura inicial, uma por parte (ou uma só de capítulos), apêndices, leitura final, rascunho na KDP e publicação em produção | plano de entregas |
| Plano das figuras | No livro, o `documentacoes/plano-das-figuras.md`: cada figura de cada capítulo, decidida antes do desenho, como "fazer", "opcional" ou "não fazer" | roteiro de imagens |
| Plano de lançamento | No livro, o `documentacoes/plano-de-lancamento.md`: o que fazer antes, no dia e depois da publicação, com quem faz e de que decisão depende | plano de marketing |
| Coleção | Conjunto de sagas do mesmo assunto; é o nível mais alto da lista: coleção › saga › volume | bloco, série |
| Página da coleção | No livro, o `codigos-fontes/colecao.qmd`, depois do prefácio: a coleção, a saga, o volume e as sagas da coleção | página da série |
| Páginas iniciais | No livro, o que vem antes do primeiro capítulo: prefácio, página da coleção, agradecimentos e "Sobre o autor" | páginas de abertura |
| Saga | Conjunto de livros sobre um mesmo tema amplo, com volumes em ordem cronológica de assunto; pertence a uma coleção | série (essa é a da KDP) |
| Volume | Um livro de uma saga, com um assunto só e um repositório próprio | tomo, edição |
| Lista das sagas | A pasta `documentacoes/livros/` do repositório central: as coleções, os volumes de cada saga com o marco e a situação, as fronteiras, os assuntos sem volume próprio, os termos comuns e o limite de volumes abertos; a sessão da coleção e a da saga decidem com o Daniel o que muda nos volumes, nas fronteiras e nos termos, cada uma na sua parte, e a `plugin-central`, a sessão do repositório central, é a única que grava a mudança, por PR | catálogo, plano das sagas |
| Marco | O acontecimento que o ano de um volume representa, com a fonte em que foi conferido, ou "a conferir" enquanto ela não existe; define a posição do volume na lista das sagas | milestone (essa é a versão no GitHub) |
| Fronteira | O limite entre dois volumes que tratam de assuntos próximos: o que um conta e o outro só cita; fica em `documentacoes/livros/README.md` | divisa, escopo do volume |
| Sessão central | Conversa do Claude Code que coordena um assunto e repassa o pedido à sessão que o executa, como a `projetos-central` | sessão mãe |
| Sessão da coleção | Conversa do Claude Code que coordena uma coleção: confere os anos, cuida da ordem das sagas e das fronteiras entre elas e abre as sessões das sagas, mesmo quando a coleção tem uma só (ADR014) | sessão centralizadora |
| Sessão da saga | Conversa do Claude Code que coordena uma saga: escolhe o próximo volume com o Daniel, cuida das fronteiras entre os volumes dela, abre as sessões dos volumes e devolve o andamento à sessão da coleção; não escreve capítulo (ADR014) | sessão centralizadora |
| Sessão do volume | Conversa do Claude Code que planeja e escreve um volume, dentro do repositório dele, e devolve o andamento à sessão da saga (ADR014) | sessão do livro |
| Leitura final | Última tarefa da escrita de um livro, na milestone do mesmo nome, antes do rascunho na KDP e da publicação: começa pela revisão do livro inteiro e termina com o Daniel lendo o livro completo e aprovando a versão que vai a release, e fecha a issue-mãe | revisão final |
| Rascunho na KDP | O livro salvo no painel da KDP, com a ficha preenchida e a prévia conferida, antes de o autor o enviar para publicação; dá nome à milestone que o prepara | publicação KDP |
| Publicação em produção | O livro enviado pelo autor para revisão na KDP e posto à venda, com a página da loja conferida; dá nome à última milestone do livro | publicação final |
| Revisão do livro inteiro | Leitura do livro completo, na ordem, pelo agente `revisor-do-livro-inteiro`, em contexto novo, para comparar um capítulo com o outro; vem antes de o Daniel ler | revisão geral |
| Promessa | O que o texto de um livro diz que virá ("veremos no capítulo 5") ou que já veio ("como vimos"); a revisão do livro inteiro confere se é cumprida. "Fica para o volume sobre X" não é promessa | |
| Ficha | As anotações de um arquivo do livro (fatos, termos, promessas, histórias e posições) que o `revisor-do-livro-inteiro` grava antes de abrir o seguinte e usa para comparar | |
| Revisão de código | Leitura de tudo o que a branch muda, texto inclusive, pelo agente `revisor-de-codigo`, em contexto novo e antes de abrir o PR; obrigatória, salvo em mudança mínima | revisão opcional |
| Mudança mínima | A que só acerta a escrita, sem mudar o que o texto afirma nem o que alguém executa; dispensa as revisões, com o motivo escrito no PR (skill `github-criar-pr`) | mudança pequena, mudança trivial |
| Caso real | PR, commit, tarefa, arquivo ou trecho que já existe, ao qual se aplica uma regra nova ou mudada, para ver se ela alcança e manda o que devia, e só isso (skill `github-criar-pr`, "Casos reais") | exemplo real |
| Mudança tentada | Alteração feita de propósito numa cópia do que foi mudado, para ver o teste cair; a que não derruba teste é caso que falta. Quem as tenta, e mostra as linhas de script que nenhuma toca, é o comando `mudancas-tentar` | alteração proposital, cópia mudada |
| Teste curto | Só os casos ou as regras de um teste que cobrem o trecho mudado, recortados dele para a mudança tentada rodar em menos tempo; não substitui o teste inteiro, que roda no fim (skill `github-criar-pr`) | recorte de teste, teste parcial |
| Verificação de fatos | Conferência de datas, nomes, números e citações de um capítulo pronto, na fonte e em contexto novo; não é a conferência de texto, que só olha a forma | checagem, fact-checking |
| Verificação de matemática | Conferência das contas, das demonstrações, dos símbolos, dos exercícios e das figuras de matemática de um texto pronto, refeitos em contexto novo; não compara com fonte, que é a verificação de fatos | revisão matemática |
| Duas leituras | Forma de escrever a matemática de um livro em que o trecho se entende com a parte formal (definição, teorema, demonstração) e também sem ela, pela imagem, pelos números e pelo "Em outras palavras" (ADR016) | versão simplificada, resumo para leigos |
| Entrevista | Conversa em que o agente pergunta, uma questão por vez e com resposta recomendada, até não sobrar decisão aberta (skill `alinhamento-entrevistar-mudanca`) | grill |
| Passo de workflow | Um item de `steps:` de um workflow do GitHub Actions; com `run:`, roda um script no YAML | etapa, step |
| Retrospectiva | Revisão do fim da milestone que transforma correções repetidas em regra, documento ou skill (skill `github-fazer-retrospectiva`) | retro |
| Porta sem volta | Mudança que um revert não desfaz; os tipos estão na tabela da skill `github-planejar-qa` e o PR leva o rótulo `revisão: porta sem volta` | mudança irreversível |
| Contagem de usos | Quantas vezes cada skill e cada agente foi chamado entre duas versões, pelas conversas guardadas na máquina (comando `usos-contar`) | métrica, telemetria |
| Ensaio | Execução para ver o que a peça faz de fato: a mudança, antes do merge, ou o texto antigo de um agente ou de uma skill, para reproduzir um erro. Quem muda arquivos, histórico ou o GitHub é ensaiado num repositório descartável, e, antes do merge, a skill que muda repositório é ensaiada de ponta a ponta; na mudança só no que um passo lê, pode bastar o ensaio dessa leitura, sem repositório descartável, como o `PADROES.md` diz | simulação (é a opção `--simular`, que não grava nada) |
| Plano de QA | Roteiro para usar a mudança de verdade antes do merge: preparação, cenários, casos de borda e critério de aceite, ou, no plano curto, só três passos e o critério; é escrito antes do ensaio, no PR que muda comportamento (skill `github-planejar-qa`) | roteiro de testes |
| PR que muda comportamento | PR depois do qual um programa ou um agente passa a fazer outra coisa, ou quem usa o resultado passa a ver ou a fazer algo diferente; a skill `github-planejar-qa` diz o que entra e o que fica fora | mudança funcional |
| Protótipo | Variante descartável, numa branch `prototipo/...` que nunca é mesclada, construída para tomar uma decisão (skill `alinhamento-criar-prototipo`) | POC, spike |
| Passagem de contexto | Documento curto que deixa outra conversa continuar o trabalho, guardado num comentário da tarefa; com o sim do Daniel, a sessão seguinte já abre por ele, com o mesmo nome e o mesmo papel (skill `sessao-criar-passagem`) | handoff |
| Sessão aninhada | Sessão do Claude Code que aparece dentro de outra na lista do aplicativo, como a do volume na da saga, a da saga na da coleção e a da coleção na `livros-central`; nasce assim quando a outra a abre, ou o Daniel a põe lá em "Aninhar em" | subsessão |
| Sessão seguinte | A mesma sessão do Claude Code numa conversa limpa, aberta pela passagem de contexto, com o mesmo nome e o mesmo papel; a de um livro e a aninhada não abrem outra: recomeçam nelas mesmas, com `/clear` | sessão nova, sessão filha |
| Sessões ligadas | As sessões que devolvem o andamento a uma sessão e a que recebe o dela, como, para a da saga, as dos volumes e a da coleção | sessões vinculadas |
| Reprodução | O menor caso que faz um erro acontecer, transformado em teste antes da correção; em instrução de agente ou de skill, é um ensaio (skill `codigo-diagnosticar-erro`) | repro |
| Loop autônomo | O comando `tarefas-executar`, que faz as tarefas autônomas uma por volta, num container, e entrega cada uma num PR em rascunho (ADR007) | Ralph, loop noturno |
| Fila | As tarefas que o loop autônomo pode pegar numa volta: abertas, com `execução: autônoma`, sem bloqueio, sem decisão pendente e sem branch | backlog |
| Volta | Uma execução do agente dentro do loop autônomo, numa tarefa da fila; termina num PR em rascunho, numa branch local (modo com humano), numa pergunta na tarefa ou descartada | iteração, rodada |
| Milestone | Conjunto de tarefas que vira uma versão `vX.Y.Z · Tema`, com tag e release; a de uma coleção que espera a vez ainda não tem o número (`PADROES.md`, "GitHub") | sprint |
| Tag principal | A tag móvel `v1`, `v2`... do repositório central, que aponta para a última versão compatível e que os workflows dos repositórios chamam (`@v2`) | tag vigente, tag major |
| Diagrama de arquitetura | Desenho em Mermaid, em `documentacoes/diagramas/`, que documenta o projeto (processo, estrutura, trocas, estados, dados, linha do tempo); não é a figura do miolo de um livro (ADR012) | figura (essa é a do miolo), esquema, mapa |
| Figura | Imagem do miolo de um livro (SVG e PNG, com legenda, fonte e `fig-alt`), no estilo da seção "Estilo das figuras" do `PADROES.md` do livro | diagrama (esse é o de arquitetura) |
| Desenho da capa | A imagem no centro da capa, própria de cada livro, feita pela sessão dele e aprovada pelo Daniel | figura (essa é a do miolo), ilustração |
| Selo | A marca redonda da capa com o número do volume, que só aparece depois do sim do Daniel | carimbo, etiqueta |
| Tons da coleção | Os cinco tons (texto, rótulo, desenho, apoio e fundo), da família da cor da capa, que os livros dela usam nas figuras, nos títulos, nos links e nas tabelas | paleta (essa é a imagem com a cor da capa de cada coleção) |
| Contracapa | A parte de trás do livro; no digital, a última página do EPUB e do PDF | quarta capa |
| Capa aberta | A folha única da capa do livro impresso, com a contracapa, a lombada e a frente | capa completa, capa planificada |
| Diagrama de contexto | Diagrama de arquitetura que mostra o repositório e quem fica ao redor dele: pessoas e outros sistemas (C4 nível 1) | visão geral (como tipo) |
| Diagrama de contêineres | Diagrama de arquitetura que mostra as peças por dentro do repositório (skills, workflows, scripts, ferramentas) e como se ligam (C4 nível 2) | diagrama de componentes |
| Diagrama de processo | Diagrama de arquitetura que mostra um fluxo, com os passos e os pontos de decisão, e as raias de quem faz cada um (fluxograma) | diagrama de negócio, fluxograma (sozinho) |
| Diagrama de sequência | Diagrama de arquitetura que mostra quem fala com quem, em que ordem, numa troca | diagrama de interação |
| Diagrama de estados | Diagrama de arquitetura que mostra os estados de uma coisa e as passagens entre eles, como o Status da tarefa | máquina de estados |
| Diagrama de dados | Diagrama de arquitetura que mostra como os dados andam ou se relacionam: fluxo de dados e entidade-relacionamento | modelo de dados |
| Linha do tempo | Diagrama de arquitetura que mostra o que vem quando: milestones, versões e roadmap | cronograma |
| Última conferência | Linha de cada arquivo de diagrama, com a data (AAAA-MM-DD) em que alguém releu o desenho contra o código, mesmo sem mudá-lo | data de atualização |
| Diagrama tocado | Diagrama de arquitetura que a mudança de uma branch altera, ou cuja linha "Descreve:" cita um arquivo mudado ou uma pasta que o contém; quem os lista é o comando `diagramas-listar` | diagrama afetado |
| PR só de conteúdo de livro | PR, num repositório de livro, que só acrescenta ou altera capítulo, apêndice, página inicial, figura ou fonte do `referencias.bib`, com a linha deles no `_quarto.yml`, os documentos que os acompanham e as listas `.txt` que os testes leem; confere os diagramas tocados sem a skill deles (skill `github-criar-pr`) | PR de conteúdo |
| Link quebrado | URL do `referencias.bib` que responde 404 ou 410, ou cujo domínio não resolve (DNS); o verificador de links abre uma tarefa para cada um | link morto, link inválido |
| Link inconclusivo | URL do `referencias.bib` que o verificador não consegue julgar (401, 403, 429, 5xx ou tempo esgotado); fica só no resumo da execução, para conferir à mão | link suspeito |
