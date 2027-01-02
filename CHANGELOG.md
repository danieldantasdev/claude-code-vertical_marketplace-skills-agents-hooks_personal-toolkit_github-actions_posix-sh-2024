# Histórico de mudanças

Todas as mudanças relevantes deste repositório ficam registradas aqui. O formato segue a ideia do [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/), e as versões seguem o [Versionamento Semântico](https://semver.org/lang/pt-BR/). Cada versão corresponde a uma milestone `vX.Y.Z · Tema` e a uma release no GitHub; a tag `v1` acompanha a versão 1.x mais recente.

## [Não lançado]

### Alterado

- Skill `github-criar-repositorio`: o repositório do livro de uma saga passa a se chamar `colecao-{coleção}_saga-{saga}_livro-{livro}_quarto-{versão}`, sem acento nem pontuação, e a skill diz o que encurtar quando o nome passa do limite do GitHub.
- Listas das sagas: os livros da contagem, do C# e do .NET aparecem com o nome novo do repositório.
- Lista dos livros, tabela "Escrita dos números": base, casa, valor da posição, sistema aditivo, sistema multiplicativo e sistema posicional passam a ter a definição do glossário do volume 1, mais precisa. A base vale também para a fala e para as próprias coisas, e a casa, também para as colunas maias. "Base dez" entra no que se evita; a forma usada é "base 10".
- Lista dos livros, "Escrita dos números": diz que o tamanho da base se escreve com algarismos ("base 10", "base 2"), e não por extenso. Antes, essa regra só estava no `PADROES.md` do volume 1, que os outros volumes não leem.
- Lista dos livros: o volume 1 da saga Histórias da Computação, "Contagem e sistemas de numeração", passa a "Escrito". A vaga dele fica livre para outro volume.
- Skill `sessao-organizar-saga`: o repositório do volume novo nasce dentro da pasta da coleção e da saga, em `~/repos/github/projetos/livros/`.
- Skill `sessao-organizar-saga`: a sessão de uma coleção e a de uma saga trabalham só na pasta do nível delas, sem worktree do repositório central. Elas decidem com o usuário o que muda na lista dos livros e deixam o pedido numa tarefa; quem grava, por PR, é só a `plugin-central`, a sessão do repositório central, onde o usuário aprova o commit, o PR e o merge. O limite de volumes abertos conta também o volume pedido numa tarefa que ainda não virou PR.
- Skill `sessao-criar-passagem`: diz como conferir o estado e guardar a passagem na sessão de coleção e na de saga, cuja pasta não é um clone.

## [2.56.0] · Regras testadas em casos reais - 2027-01-02

### Alterado

- `github-planejar-qa`: a atualização de dependência e o PR que tira ou renomeia o arquivo de um capítulo ou apêndice de livro pedem um plano de QA curto, de três passos. A troca do capítulo de exemplo do modelo pelo primeiro capítulo fica dispensada.
- `github-criar-pr`, no PR de livro: as páginas iniciais, como o prefácio, entram no "PR só de conteúdo de livro". A skill diz também o que fazer com a frase sem fonte enquanto o autor não responde, com a troca de termo depois das leituras, com o diagrama que o diff deixa errado e o `diagramas-listar` não mostra e com o termo do assunto do capítulo.
- `documentacao-manter-glossario`: o termo novo entra por assunto, ao lado dos que o explicam, e não em ordem alfabética.
- CI deste repositório: o actionlint passa a ser baixado direto do release oficial, na versão fixada em `rodar-linters.sh` (1.7.12), e conferido pela soma de verificação. O `rodar-linters.sh` mostra a versão e avisa quando a da máquina é outra.
- Loop autônomo (`tarefas-executar`): a imagem instala o ShellCheck 0.12.0 do release oficial, conferido pela soma de verificação, no lugar do que vem no `apt`.
- CI deste repositório: o ShellCheck deixa de ser o que vem na imagem do GitHub e passa a ser a versão fixada em `rodar-linters.sh` (0.12.0), baixada do release oficial e conferida pela soma de verificação. O `rodar-linters.sh` mostra a versão e avisa quando a da máquina é outra.
- Skill `github-criar-pr`: regra, instrução, exceção, dispensa ou gatilho novo, ou que muda no que alcança ou manda, é aplicado a casos reais antes da revisão de código, pelo menos um que entra e um parecido que não entra. Quando o alcance é definido por tipo de arquivo ou de PR, é conferido também contra os últimos dez PRs do tipo que a tarefa quer alcançar. O PR diz os casos e o resultado, e o modelo de PR tem a linha para isso. Nenhuma das conferências vê a situação que os casos escolhidos não têm.
- Skill `github-criar-pr`: em texto, a lista de mudanças tentadas cobre todo arquivo lido pelo caso de teste ou pela regra de arquitetura que a branch cria ou muda, como o README, o glossário e os diagramas, e não só as skills.
- Skill `github-mesclar-pr` e agente `revisor-de-codigo`: a primeira confere se o PR traz os casos reais, e o segundo aplica a regra nova a um caso que ele mesmo escolhe.
- `PADROES.md`: o hook que lê um comando para deixar de exigir algo só deixa com prova, e cada suposição da leitura leva no teste um caso de dúvida e um de prova, salvo a que nem o comando nem o repositório resolvem, que fica no cabeçalho como limite. A regra traz sete pares de exemplo, vindos da tarefa #485, e diz o que fica fora dela e como conferir.
- Comando `mudancas-tentar`: interrompido no meio das tentativas, mostra as mudanças já conferidas e as que faltaram, e diz que a conferência não terminou. Antes, os resultados se perdiam. A saída continua 2, e a mudança que estava no teste interrompido conta como falta, e não como derrubada.
- Skill `github-criar-pr` e agente `revisor-de-codigo`: as tentativas usam um teste curto, só com os casos ou as regras do trecho mudado, recortados do teste verdadeiro. Na skill, o teste inteiro roda uma vez no fim, porque o curto não vê a regra antiga que cita a mesma frase.

### Corrigido

- Comando `diagramas-listar`: avisa na saída de erro quando há mudança fora de commit, inclusive arquivo novo, que ele não conta. Antes, respondia só "nenhum diagrama tocado", e parecia que os diagramas tinham sido conferidos. O aviso não muda a lista nem o código de saída, e não aparece quando `--ate` aponta outro commit que não o atual.

## [2.54.0] · Conferências antes do PR - 2027-01-02

### Adicionado

- Skill `github-planejar-qa`: diz, num lugar só, o que é um PR que muda comportamento. Entram script, configuração, instrução de skill e de agente e regra, inclusive as dos modelos de repositório; ficam fora o texto que só informa e o conteúdo de livro.
- Skill `github-criar-pr`: passo "Plano de QA", antes dos testes e do ensaio. Todo PR passa a trazer em "Como testar" o plano, a dispensa do usuário ou o motivo de o plano não se aplicar, e o modelo de PR tem a linha para isso.
- Comando `textos-listar`: mostra, para cada skill ou agente que a branch muda ou cita nas linhas novas, o arquivo dele e as linhas dos textos que o citam. Separa o que pede leitura do que outro passo do PR já confere em parte, como os diagramas. Não vê o texto que fala do assunto sem citar skill nem agente.

### Alterado

- Skills `git-criar-commit` e `github-criar-pr`: o pedido de aprovação mostra os trechos principais da mudança, com o arquivo, as linhas, a função ou a seção, o antes e o depois, e diz o que ficou fora. Diagrama que muda vai em imagem, gerada na máquina com o `mmdc`. Serve para aprovar pelo celular. A `documentacao-criar-diagramas` também mostra o desenho em imagem.
- Agente `revisor-de-codigo`: com mudança fora de commit, para e devolve só o aviso, no lugar de revisar sem ela. Só segue com o sim do usuário para deixar de fora os arquivos citados pelo nome, e lê a versão deles que está em commit.
- Skills `github-criar-pr` e `git-criar-commit`: o sim para o commit é pedido antes da revisão de código e, em livro, antes da verificação do texto. Antes dos testes, a `github-criar-pr` manda pôr no git só os arquivos novos da tarefa, pelo nome, e não mais tudo o que está na pasta.
- Skill `github-mesclar-pr`: confere o motivo de o plano de QA não se aplicar, e o que a definição não confirma vale como plano que falta.
- Skill `github-criar-pr` e agente `revisor-de-codigo`: a comparação de uma regra nova ou mudada com os outros textos parte da lista do `textos-listar`, e a busca pelo assunto continua depois dela.

### Corrigido

- Hook `avisar-skill-nao-chamada`: a branch criada num ensaio, em outra pasta, não faz mais o hook esquecer as skills já chamadas quando o nome dela vem de uma variável ou quando o commit, o PR ou o merge usa o `gh api`. Antes, o commit e o PR recebiam um aviso à toa, e o merge feito com a skill era barrado. A pasta vem do próprio comando que criou a branch; quando não dá para saber qual é, a criação continua contando.

## [2.53.0] · Conferência do merge - 2027-01-01

### Alterado

- Hook `avisar-skill-nao-chamada`: o merge de um PR sem a skill `github-mesclar-pr` ter sido chamada passa a ser barrado antes de rodar, e não só avisado depois. Vale para o `gh pr merge`, a API de merge e as mutações do GraphQL que mesclam, ligam o merge automático ou põem o PR na fila. Barrado, o agente chama a skill, faz o que ela pede e roda o comando de novo. A skill chamada na mesma mensagem do merge não conta, porque o agente ainda não a tinha lido. No commit e na criação do PR, o hook continua só avisando.
- O merge sem a skill dentro de um agente também é barrado; vale a skill chamada na conversa principal ou na do agente.

### Corrigido

- Hook `avisar-skill-nao-chamada`: o texto entre aspas, num comentário ou num heredoc que só cita o merge, como `grep "gh pr merge"`, não é mais tomado por um merge (o heredoc ainda é, se a linha dele traz também um shell, como `bash` ou `eval`, sem o arquivo que ele roda), e o merge com outro `gh` dentro do caminho, como `repos/$(gh repo view ...)/pulls/3/merge`, passa a ser reconhecido.
- `checagens-conferir`: deixa de dar verde quando o GitHub vai recusar o merge por uma checagem cancelada. Com dois rótulos postos no mesmo segundo, a execução cancelada pode ficar na suíte de checagens mais nova, a única que o GitHub avalia em cada workflow segundo a [documentação dele](https://docs.github.com/en/pull-requests/collaborating-with-pull-requests/collaborating-on-repositories-with-code-quality-features/troubleshooting-required-status-checks), mesmo com outra que passou depois. O comando agora sai com 1 nesse caso e diz qual execução rodar de novo, e a `github-mesclar-pr` a roda e volta a esperar o CI. A cancelada de uma suíte mais antiga continua sem barrar.

## [2.52.0] · Publicação dos livros - 2027-01-01

### Alterado

- O livro novo nasce planejado até a loja: o `documentacoes/sumario.md` traz as milestones "Rascunho na KDP" e "Publicação em produção" depois da leitura final, e a `github-criar-spec` cria a tarefa de cada uma junto com as outras, no lugar de só propor a publicação no fim. A issue-mãe continua a fechar na leitura final, e as duas tarefas ficam fora dela: o livro passa a "Escrito", e a vaga para o próximo volume abre, sem esperar a publicação. Enviar os arquivos e publicar continuam atos do autor. O livro já planejado não muda; o que ainda está em planejamento recebe as duas linhas no sumário.
- A sessão de um volume só é arquivada depois de fechadas as tarefas do rascunho na KDP e da publicação, se o repositório as tem, e a da saga dele também espera por elas.
- A conferência que um PR deixa para outra tarefa passa a entrar na lista dela: a `github-criar-pr` não abre o PR sem o item no "O que fazer" da tarefa de destino, a `github-mesclar-pr` confere isso antes do merge, e a `github-planejar-qa` segue a mesma regra. Os modelos de PR ganham a linha que diz o que falta e em que tarefa. O item adiado sai da tarefa de origem sem ser marcado como feito, e o cenário de QA que o usuário aceitou adiar deixa de impedir o merge. Antes, um comentário ou um aviso no PR se perdia.
- A tarefa de leitura final de um livro já nasce com o item de o autor olhar o EPUB na tela do Kindle Previewer: apêndices, capítulos com sinais ou tabelas, índice, contracapa e modo escuro. Livro já planejado não muda.

### Corrigido

- No `PADROES.md` do livro criado pelo modelo de repositório, a busca da regra do fato corrigido passa a ignorar maiúsculas e minúsculas: antes, "artigo de congresso" não achava a nota "Artigo de congresso" do `referencias.bib`. A regra passa também a incluir o prefácio e as notas das referências, a mandar abrir cada lugar que cita a mesma fonte, a procurar nas outras fontes do assunto o que desminta a frase e, na frase que diz que não se sabe algo, a conferir até onde isso vale. O livro que já existe não muda; recebe a regra copiando a linha "Fato corrigido".

## [2.51.0] · Cores das figuras - 2027-01-01

### Adicionado

- A lista dos livros traz os tons de cada uma das 19 coleções, da família da cor da capa, para as figuras e para o texto do livro, com o contraste conferido.

### Alterado

- O livro novo usa cor também no texto: títulos, índice, links e linhas das tabelas saem no tom da coleção, no PDF e no EPUB; o texto corrido continua preto. Ele nasce com os tons da coleção 4, e a `livro-planejar-volume` os troca pelos da coleção do livro, também nas regras das figuras, que antes pediam sempre o mesmo roxo. Os livros já feitos não mudam com esta versão.

## [2.50.0] · Índice e página da coleção - 2027-01-01

### Adicionado

- A regra 3 dos livros reprova a parte do `_quarto.yml` que não se chama "Parte I · Nome" ou que tem o número fora da ordem; os limites estão no cabeçalho do script. Livro sem partes não muda.

### Alterado

- O livro criado pelo modelo de repositório mostra o número da parte uma vez só no índice do PDF, e a abertura da parte traz "Parte I" numa linha e o nome embaixo. O livro que já existe recebe isso copiando, do `_quarto.yml` do modelo de repositório, as linhas de `\renewcommand*{\addparttocentry}` a `\ExplSyntaxOff`, e só com as partes já no formato "Parte I · Nome": sem ele, a parte sai sem número.
- A página da coleção do livro novo mostra os números da capa: "Coleção N", "Saga N" (o da coluna "Na capa" da lista das sagas) e, depois do sim do autor, "Volume N", com o título e o subtítulo no lugar do tema. A `livro-planejar-volume` preenche e confere a página assim, e manda escrever o título das partes como "Parte I · Nome".

## [2.49.0] · Regras da escrita dos livros - 2027-01-01

### Adicionado

- Conferência `avisos` nos livros (`conferir-avisos.sh`): aponta, em cada capítulo, o aviso "Este livro não consultou X." cuja frase anterior não traz chave, a fonte sem ano citada pela primeira vez sem a data da consulta e o nome de pessoa que não é autor no `referencias.bib` nem está num aviso ou na frase anterior a ele. Ela só avisa, nunca reprova, e escreve os achados também no resumo da execução do CI. O nome que está certo vai para `codigos-fontes/scripts/nomes-dispensados.txt`. O livro criado pelo modelo nasce com ela ligada; o que usa `conferencias: todas` passa a recebê-la sozinho, e nos outros basta acrescentar `avisos` à entrada `conferencias`.

### Alterado

- No PR de livro, a sessão corrige sozinha o que a segunda leitura dos agentes ainda achar e conta cada correção no pedido de aprovação: o que o texto dizia, o que passou a dizer e a fonte ou a conta que o sustenta. Ela só para e pergunta no que bloqueia o PR e no que a fonte ou a conta não resolve. Antes, parava em qualquer achado.
- Todo PR que muda o `documentacoes/glossario.md` passa pela skill `documentacao-manter-glossario`, mesmo com o termo já escrito à mão. A skill passa a testar a definição e a coluna "Evitar" contra todos os textos que usam o termo, e, no termo já escrito, a confirmação vai junto do pedido de aprovação do PR.
- O PR que só acrescenta ou altera capítulo, apêndice, figura ou fonte de um livro confere os diagramas da lista sem chamar a skill `documentacao-criar-diagramas`, que continua obrigatória quando o desenho muda, há dúvida ou o PR mexe em outra coisa.
- No `PADROES.md` do livro criado pelo modelo de repositório, a regra do fato corrigido passa a valer também para o nome dado a uma fonte ("artigo", "trabalho de congresso") e para a afirmação repetida com outras palavras em resumo, objetivo, gabarito ou apêndice, e manda conferir na fonte qual de duas frases está certa antes de igualá-las. O livro que já existe recebe a regra copiando a linha "Fato corrigido".
- Nos livros, a conferência `fontes` reprova também a referência que não é página da internet (`@book`, por exemplo) e não tem ano nem data de acesso (`urldate`): a citação no texto leva sempre a uma referência com data. Antes, só a entrada `@online` precisava da data de acesso.
- Em livro, o trecho que o `pesquisador-de-fontes` copia traz a ressalva do autor ("parece", "provavelmente", "pelo menos") e o fato a repete. O achado ou a sugestão que muda fato, autoria ou alcance só entra no texto depois de procurar o nome e o assunto na fonte inteira, ou no que dela abre, e a redação sugerida pelos agentes de revisão que afirma um fato diz que partes da fonte foram olhadas.
- O livro criado pelo modelo nasce com seis regras de escrita a mais no `PADROES.md`, cada uma com o jeito de conferir: a paráfrase mantém a ressalva da fonte, e "sempre", "nunca", "nenhum" e "só" pedem fonte ou prova; o exercício não pede resposta que o capítulo já traz pronta; a obra não consultada tem uma frase própria de aviso; cada discordância entre fontes vai para o capítulo ou para as "Decisões" da especificação; a figura conta o sinal repetido por grupo e diz quando pode passar de uns 12 elementos; definição, teorema, gabarito com conta e frase geral são testados nos casos extremos. Os verificadores de fatos e de matemática, as skills `livro-escrever-matematica` e `livro-planejar-volume` e o plano das figuras do modelo dizem o mesmo. O livro que já existe copia as linhas do modelo para o seu `PADROES.md`; sem especificação, o motivo de uma divergência ficar fora do texto vai no PR.
- Em PR de livro, a frase que diz o que vale para todos os casos de um objeto matemático, como todo número, toda lista, toda base ou todo sistema, passa a chamar o `verificador-de-matematica`, mesmo em capítulo sem fórmula.

### Corrigido

- O `conferir-apendices.sh` reprova a linha do apêndice A sem nenhuma chave na coluna "Fonte", vazia, só com texto ou só com referência cruzada, com o marco da linha na mensagem. Antes ela passava sem achado. O `PADROES.md` do modelo de livro passa a pedir a chave em cada linha para ligar a conferência `apendices`.
- No PDF do livro criado pelo modelo, o sumário e os marcadores de um capítulo sem número (Prefácio, "A coleção deste livro", Agradecimentos, "Sobre o autor" e Referências) abrem a página do próprio título, e não a do título anterior. O livro que já existe recebe a correção copiando para o `include-in-header` do PDF, no `_quarto.yml` dele, depois de `\usepackage{tikz}`, as linhas `\AddtoDoHook{heading/branch/star/chapter}{\ancoradocapitulo}` e `\newcommand{\ancoradocapitulo}[1]{\phantomsection}`, e apagando, se o tiver, o bloco `\AddToHook{begindocument/end}{...}` inteiro do ajuste com `\kern` (e o `\usepackage{etoolbox}`, se nada mais o usar).

## [2.48.1] · Terminal em português e trava do loop - 2026-12-31

### Adicionado

- O `PADROES.md` passa a pedir que trava entre processos não use `mkdir`, com a regra 86 do teste de arquitetura.
- O `PADROES.md` pede que o teste de cada script mudado rode também em UTF-8 no macOS antes do PR, e que a validação de nome com faixa de letras num `case` seja feita em `LC_ALL=C`. A regra 85 do teste de arquitetura confere o texto.

### Corrigido

- Duas execuções do `tarefas-executar` no mesmo repositório, mesmo que em worktrees diferentes, não passam mais juntas: a segunda para com erro e não apaga a trava da primeira. Antes passavam em worktrees, e podiam passar onde o `mkdir` responde sucesso às duas, como no Ubuntu 26.04. O progresso e os registros ficam sempre no `.git/tarefas-executar/` do repositório.
- Com o terminal em português (UTF-8) no macOS, o `gerar-capa.sh`, o `gerar-figura.sh`, o `criar-repositorio.sh` e o `executar-conferencias.sh` recusam o nome com letra maiúscula fora do lugar ou com acento, como já faziam em `LC_ALL=C`. O `criar-repositorio.sh` aceitava, por exemplo, `--tipo Backend/dotnet`. No `dados.env` da capa, a chave que não começa por maiúscula sem acento também é recusada pelo formato. O livro que liga a `regra-capa` precisa copiar o `gerar-capa.sh` novo.
- O `conferir-paginacao-da-api.sh` lê até o fim o texto com acento nesse mesmo terminal, em vez de parar com erro do `awk`.

## [2.48.0] · Conferência das provas - 2026-12-31

### Adicionado

- Comando `mudancas-tentar`: mostra as linhas de script que a branch mudou e que nenhuma mudança tentada toca, e tenta as mudanças de uma lista, cada uma numa cópia, para conferir que o teste cai. Ele para se um teste já cai sem a mudança e aponta a que não derruba o teste, a que quebra a sintaxe e a que não teve o texto original achado uma vez só.
- Regra 84 do teste de arquitetura: reprova o teste que procura uma frase num `.md` inteiro, em vez de só na seção que a deve ter (`conferir-busca-no-documento-inteiro.sh`, com teste próprio). A busca que precisa do documento todo fica em `testes/arquiteturas/buscas-no-documento-inteiro.txt`, com o motivo, e só avisa.

### Alterado

- As skills `github-criar-pr` e `github-mesclar-pr`, o `revisor-de-codigo` e os dois `PADROES.md` mandam usar o `mudancas-tentar` nas mudanças tentadas, em vez de um programa escrito a cada tarefa.
- O teste de arquitetura procura cada frase só na seção ou na abertura do arquivo que a deve ter; cinco buscas continuam no documento inteiro, na lista de exceções.

## [2.47.2] · Leitura completa da API e das tags - 2026-12-31

### Adicionado

- Regra 82 do teste de arquitetura: reprova a consulta com `gh api` a uma lista que lê só a primeira página (`conferir-paginacao-da-api.sh`, com teste próprio). O `PADROES.md` ganha essa regra e a de que um comando que não consegue ler os dados termina com erro.

### Corrigido

- As consultas a listas do GitHub leem todas as páginas: as milestones abertas nas skills `github-criar-tarefa` e `github-criar-pr` e no `versao-publicar`, as sub-issues na `github-criar-pr`, as tarefas da milestone na `github-mesclar-pr`, os bloqueios no loop autônomo e no agente `implementador`, e a proteção da `main` no `aplicar-protecao.sh` e na adoção de repositório.
- O `versao-publicar` avisa quando não consegue listar as milestones, em vez de dizer que não há milestone aberta. A versão é publicada do mesmo jeito, e no GitHub Actions o aviso aparece no resumo da execução.
- A `github-mesclar-pr` não toma mais por "nenhum item sem marcar" a tarefa que não conseguiu ler nem apaga a descrição da tarefa ou do PR quando a leitura falha ao marcar os itens, e o `milestone-conferir` diz quando não consegue ler a tarefa que absorveu outra.
- O `versao-publicar`, rodado à mão num clone com a tag principal (`v2`) desatualizada, não para mais sem mensagem ao buscar as tags.
- A skill `github-fazer-retrospectiva` e o aviso do `usos-contar` mandam buscar as tags com `git fetch --tags --force`: sem o `--force`, a busca falha quando a tag principal foi movida.

## [2.47.1] · Milestones além da centésima - 2026-12-31

### Corrigido

- O `milestone-conferir` lê todas as páginas da API. Com mais de 100 milestones no repositório, ele respondia "milestone não encontrada" para uma que existe.
- O `milestone-conferir` não responde mais que está tudo certo quando o `gh` falha ao listar as tarefas ou ao ler a linha do tempo delas: ele para com a mensagem do que não conseguiu ler.

## [2.47.0] · Capa no livro novo - 2026-12-31

### Adicionado

- O livro novo já traz em `codigos-fontes/capa/` tudo o que gera as sete peças da capa: o `gerar-capa.sh`, os três modelos, a fonte Source Serif 4 com a licença e a pasta `volume-N/`, com um `dados.env` que diz o que preencher em cada linha. Só o desenho é feito em cada livro.
- A tarefa de leitura final do livro pede, pelo nome, as cinco peças do livro impresso, que esperam o número de páginas e são refeitas se ele mudar.

### Alterado

- A tarefa da capa do livro diz cada arquivo que sai dela e não pede mais o registro da imagem gerada, que a capa deixou de aceitar na v2.46.0.
- O livro novo nasce com a regra 9 ligada: o CI reprova a cópia do `gerar-capa.sh` diferente da do repositório central.

### Corrigido

- A criação e a adoção de um repositório de livro não param mais no meio no macOS com idioma UTF-8: o script lia como texto a figura de exemplo, que é um arquivo binário, e agora pula esse tipo de arquivo.
- A contracapa do EPUB deixa de ter a moldura branca no Kindle E-reader, conferido no Kindle Previewer: a imagem anula as margens de leitura, com `-amzn-page-align: all`, e o `gerar-capa.sh` passa a gerar o `contracapa.jpg` com 1920 × 2560, na proporção da tela, com o fundo estendido dos lados. No Tablet e no Phone, de tela mais comprida, sobra uma faixa branca embaixo. Os livros que já existem precisam copiar o `ajustar-epub.sh` e o `gerar-capa.sh` e gerar a contracapa e o EPUB de novo.

## [2.46.1] · Aviso de skill depois do resumo - 2026-12-31

### Corrigido

- O `avisar-skill-nao-chamada` não avisa mais, depois de um resumo automático da conversa, da skill que foi chamada na branch e que o resumo trouxe de volta. O aviso continua quando a skill não foi chamada, foi chamada antes da criação da branch ou não voltou com o resumo.
- O `avisar-skill-nao-chamada` reconhece a branch criada por `gh issue develop ... --checkout` com outro comando ou redirecionamento colado depois, como em `--checkout; git log`. Antes, a skill chamada na branch anterior calava o aviso.

## [2.46.0] · Capa com selo e desenho - 2026-12-30

### Adicionado

- O `gerar-capa.sh` tira sete peças dos dados do volume: a capa e a contracapa digitais e, para o livro impresso em A5, a frente, a lombada, a contracapa e a capa aberta, sem e com as linhas de dobra e de corte. A lombada é calculada pelo número de páginas. O `modelo-da-contracapa.svg` e o `modelo-da-capa-aberta.svg` são novos.
- O EPUB e o PDF do modelo de livro terminam na contracapa, quando ela existe. O livro que já existe copia o `ajustar-epub.sh` novo e põe no `_quarto.yml` a chave `contracapa` e o trecho do PDF.
- A lista dos livros mostra a cor das 19 coleções numa imagem e traz a coluna "Na capa", com o número da saga dentro da coleção, e o total de coleções, sagas e volumes. O `conferir-sagas.sh` confere os dois.

### Alterado

- A capa das sagas tem desenho novo: fundo na cor da coleção, um desenho do assunto no centro, o selo com o volume e o número da coleção e o da saga. O subtítulo é próprio de cada livro, na forma "Do... ao...", que a `livro-planejar-volume` passa a propor, e as 19 cores mudaram.
- Quem faz o desenho da capa é a sessão do livro, no mesmo traço em todos, e o Daniel aprova.

### Removido

- A imagem gerada no meio da capa: o `gerar-capa.sh` não aceita mais `gravura.png` nem `gravura.jpg`, e saíram o `modelo-da-gravura.md` e as instruções de como pedir a imagem.

## [2.45.1] · Provas da revisão e da regra visual - 2026-12-30

### Alterado

- O `revisor-de-codigo` faz mudança tentada só numa cópia do repositório, entrando nela em cada chamada, e confere no fim que o repositório ficou como estava.
- A `github-criar-pr` faz o ensaio no momento que o `PADROES.md` diz, e não só antes do merge.
- O `PADROES.md` manda gerar e olhar, antes da revisão de código, o que uma regra diz como montar (capa, página, figura), em cada variação e no limite de cada faixa.

## [2.45.0] · Capa vintage das sagas - 2026-12-30

### Adicionado

- O `gerar-capa.sh` aceita uma imagem como arte da capa (`gravura.png` ou `gravura.jpg`) e exige ao lado dela o `gravura.md`, com o pedido, a semente, o tamanho e o gerador de imagens usados. O `modelo-da-gravura.md` traz os campos a preencher.

### Alterado

- Todo livro tem título e subtítulo: a `livro-planejar-volume` diz isso, e o `gerar-capa.sh` recusa a capa sem o título ou sem o subtítulo que o modelo dela mostra.
- A capa das sagas tem desenho novo, com aparência de livro antigo: a cor e o nome da coleção no alto, uma gravura própria de cada livro no meio e a saga e o autor embaixo. As 19 coleções têm cor definida, e o C# e o .NET também passam para esse desenho.
- O `gerar-capa.sh` só pede os dados, a arte e as fontes que o modelo da capa usa, e o tamanho da letra do título e da saga vai no `dados.env`. As capas que já existem saem iguais. O livro que liga a `regra-capa` precisa copiar o script novo.
- No PDF do livro, a página da capa leva uma cor só nas sobras dos lados, a do alto da capa. A faixa colorida saiu do modelo de repositório.

## [2.44.1] · Definição de correspondência um a um - 2026-12-30

### Alterado

- A lista dos livros define "correspondência um a um" pelos dois lados: cada coisa, de um conjunto e do outro, fica com uma, e só uma, do outro lado. Antes, a definição só falava de um dos lados. A tabela passa a trazer também o verbo, "combinar um a um".

## [2.44.0] · Capa na estrutura inicial - 2026-12-30

### Alterado

- A capa do livro novo sai na estrutura inicial, em tarefa própria, ao lado da tarefa das páginas iniciais. Antes, ela só era proposta na leitura final, junto da publicação. A leitura final passa a conferir a capa e a refazê-la, com a mesma arte, se o título, o subtítulo, a coleção ou a saga mudaram ou se o número do volume foi confirmado e ainda não está nela. A publicação segue em tarefa à parte.
- A regra da capa diz que o título e o subtítulo vêm da especificação aprovada do livro, e não da ficha da KDP, que só é preenchida no fim.

## [2.43.2] · EPUB na largura do celular - 2026-12-30

### Corrigido

- No EPUB dos livros, a tabela com legenda deixa de ter a margem lateral do aplicativo de leitura, e o endereço longo no texto quebra em vez de passar da largura da tela do celular. Ainda podem passar a tabela com muitas colunas de palavras longas e a que traz um endereço longo numa célula. O livro que já existe recebe a correção copiando o `templates/epub.css` do modelo.

## [2.43.1] · Conferências antes do PR - 2026-12-30

### Alterado

- O checklist do PR cobra duas conferências que só a revisão de código vinha achando: os termos novos, com o lugar de cada um no glossário, e os textos que dizem a mesma coisa que a regra ou instrução mudada. A `github-mesclar-pr` exige os dois itens preenchidos.

### Corrigido

- A tarefa de configuração inicial de um livro não pede mais para dar o tema do projeto à primeira milestone: ela fica com o título do sumário.

## [2.43.0] · Páginas e entregas prontas no modelo de livro - 2026-12-30

### Adicionado

- O livro novo nasce com as páginas "Sobre o autor", já escrita, e "Agradecimentos", com a parte que se repete escrita e o resto por preencher. O prefácio nasce em roteiro, com a regra das fontes pronta.
- O CI avisa quando sobra algo por preencher no prefácio, na página da coleção, nos agradecimentos ou no "Sobre o autor", e o plano de lançamento confere isso antes do envio.
- O CI do livro avisa, sem reprovar, quando o texto do "Sobre o autor" ficou diferente do modelo de repositório, e diz as linhas. A frase da saga não conta. Vale para todos os livros, sem mudar o workflow deles.
- O sumário do livro novo nasce com a divisão padrão das entregas: páginas iniciais, uma milestone por parte, apêndices com o prefácio final e leitura final. No livro curto, sem partes, os capítulos ficam numa milestone só. O planejamento confirma a divisão e as datas, em vez de montá-la do zero.
- O planejamento do livro cria também uma tarefa para as páginas iniciais e outra para os apêndices e a versão final do prefácio, bloqueada pelos capítulos. A tarefa de configuração inicial deixa de pedir o que passou para as outras.

### Corrigido

- Os diagramas do modelo de livro dizem o que os workflows fazem: o CI do livro inclui o `estrutura.yml`, a publicação também não sai sem nenhuma versão fechada no CHANGELOG, e o índice traz as mesmas datas dos arquivos.
- A conferência de termos dos livros não lê mais, na sua máquina, o arquivo que o git ignora, como um relatório de fontes: ela reprovava o que o CI nem recebe. O arquivo novo, ainda não rastreado, continua a ser lido.
- A regra 2 de arquitetura e a conferência de citações dos livros não tratam mais como citação sem entrada no `.bib` a referência a definição, exemplo, exercício, aviso ou outro bloco que o Quarto numera (`@def-`, `@exm-`, `@exr-`, `@nte-`, `@prf-` e os demais prefixos reservados, também com a primeira letra maiúscula). Na conferência de citações, a forma entre colchetes também deixa de contar no máximo de chaves do parágrafo.
- O livro cujo primeiro capítulo não é uma introdução gera o EPUB: o começo da leitura fica no primeiro capítulo, com qualquer identificador. Para isso o ajuste do EPUB usa o Quarto e o `jq` em todo livro, e não só no que tem partes, e o primeiro capítulo de `capitulos/` precisa de um título `#` no próprio arquivo, e não no `title:` do YAML nem num include. No livro em que a introdução não é o primeiro capítulo, o começo passa a ser o primeiro. O livro que já existe recebe a correção copiando o `templates/ajustar-epub.sh` do modelo.

## [2.42.8] · Frase dos termos na lista dos livros - 2026-12-29

### Corrigido

- A lista dos livros não diz mais que todos os termos valem em todos os volumes e coleções. Onde cada tabela de termos vale está na seção "Termos" do README dos livros.

## [2.42.7] · Ensaio do passo que só lê - 2026-12-29

### Alterado

- Na skill que muda repositório, o ensaio antes do merge pode ser só da leitura mudada quando a mudança é só no que um passo lê, sem tocar no que a skill manda gravar, com o sim do usuário a um pedido que diga isso. Esse ensaio dispensa o repositório descartável e não grava nem avisa ninguém. Vale mesmo que o passo também grave ou que o que ele lê mude o texto gravado depois, mas não quando a leitura decide o que apagar ou sobrescrever.

## [2.42.6] · Tabelas de termos no planejamento - 2026-12-29

### Corrigido

- A `livro-planejar-volume` passa a guardar todas as tabelas da seção "Termos" da lista dos livros que valem para o volume, e não só a primeira. Sem isso, a sessão de um volume podia perder os termos da escrita dos números.

## [2.42.5] · Termos da escrita dos números - 2026-12-29

### Alterado

- A lista dos livros traz os doze termos da escrita dos números, como "sinal", "algarismo", "casa" e "sistema posicional", com o sentido de cada um e o que evitar. Eles valem nos volumes da saga Histórias da Computação que tratam do assunto, e não mudam o sentido das mesmas palavras em outras sagas.

## [2.42.4] · Fronteira dos algarismos no mundo islâmico - 2026-12-29

### Alterado

- A lista dos livros diz quem conta a passagem dos algarismos indianos pelo mundo islâmico: o volume 7 da saga Histórias da Computação, "Al-Khwarizmi e a álgebra". Os volumes 1 e 9 só a citam.

## [2.42.3] · Volume 1 da coleção 1 aberto - 2026-12-29

### Alterado

- O volume 1 da saga Histórias da Computação, "Contagem e sistemas de numeração", fica aberto na lista dos livros, com o seu repositório. Quatro fronteiras novas dizem o que ele conta e o que fica para os volumes do ábaco, do zero, dos algarismos indo-arábicos na Europa e do sistema binário.

## [2.42.2] · Dispensa da lista com um motivo só - 2026-12-29

### Corrigido

- A `github-mesclar-pr` passa a aceitar um só motivo para a lista de mudanças tentadas em texto não vir de um agente em contexto novo, o mesmo da `github-criar-pr`: o agente falhar ou não estar disponível. Antes, a frase dava a entender que qualquer explicação no PR bastava.

## [2.42.1] · Regra nova comparada depois de escrita - 2026-12-29

### Alterado

- A `github-criar-pr` e o `PADROES.md` passam a mandar comparar a regra nova ou mudada com os outros textos que dizem a mesma coisa depois de escrita, nos dois sentidos (o que permite demais e o que proíbe demais). São duas comparações: se a segunda ainda achar texto contraditório, o agente para e pergunta. Antes, o `PADROES.md` cobrava a busca só para exceção ou dispensa.

## [2.42.0] · Decisões perguntadas à parte - 2026-12-29

### Alterado

- A decisão que é do usuário vem numa pergunta só dela, com as opções e a recomendada: a `git-criar-branch` a separa do detalhe técnico ao começar a tarefa, e a `github-criar-pr` só dá o item como feito com a resposta. Aprovar a gravação, o commit ou o PR não vale como resposta. O `implementador` e o loop autônomo param só na decisão do usuário e escolhem o detalhe técnico, dizendo qual foi.

## [2.41.0] · Sessão da saga em toda coleção - 2026-12-29

### Alterado

- Toda coleção tem a sessão da saga, mesmo quando tem uma saga só: a skill `sessao-organizar-saga` não junta mais os dois papéis na sessão da coleção, e a que já trabalhava com os dois oferece abrir a da saga.

## [2.40.1] · Mudanças tentadas nos filtros - 2026-12-29

### Alterado

- Nas mudanças tentadas, cada opção que muda o resultado de um filtro e cada repetição de uma expressão regular também contam como condição (`PADROES.md`, o do modelo comum, a `github-criar-pr` e a `github-mesclar-pr`).
- O agente `revisor-de-codigo`, os dois `PADROES.md` e o ADR012 partem da lista do `diagramas-listar`, e o glossário ganha "Diagrama tocado".

## [2.40.0] · Diagramas tocados - 2026-12-29

### Adicionado

- Comando `diagramas-listar --base BRANCH`, que lista os diagramas que a mudança de uma branch toca, com a data da última conferência e o motivo. As skills `github-criar-pr`, `github-mesclar-pr` e `documentacao-criar-diagramas` partem dessa lista, em vez de procurar à mão.

### Alterado

- O item "Diagramas conferidos" dos modelos de PR pede o nome de cada diagrama.

## [2.39.0] · Fontes e testes conferidos - 2026-12-29

### Alterado

- No `PADROES.md`, a busca limitada à seção do arquivo vale para todo teste que confere uma linha ou frase, e não só para o teste de estrutura. A busca que prova a ausência de uma frase olha o arquivo inteiro, também no `PADROES.md` dos repositórios novos.
- A página ligada a cada marco da lista dos livros tem de trazer o acontecimento e a data que ele afirma, e o mês só entra quando a fonte o diz sem dúvida. A skill `sessao-organizar-saga` confere isso na conferência dos anos e quando um tema novo entra na lista.

## [2.38.1] · Coleção 1 · A origem - 2026-12-29

### Adicionado

- O diagrama das sessões do aplicativo, com o que cada uma faz e qual coordena qual.
- O livro novo traz a regra de como citar um volume de outra saga.
- O PDF do livro novo abre com a capa em página inteira, quando ela existe, com a faixa da coleção até as bordas.

### Alterado

- As sessões de coleção, de saga e de volume levam o nome por extenso, como `colecao-a-origem`, `saga-historias-das-linguagens-de-programacao` e `livro-historia-do-csharp`.
- A sessão de uma coleção de livros fica dentro da `livros-central`, que a abre, e não mais no topo da lista do aplicativo.
- A saga que já tem livro aberto, escrito ou publicado pode ter sessão antes da conferência dos anos da coleção.
- Os números do C# (94) e do .NET (28) na lista das sagas passam a ser definitivos: não mudam mesmo que a lista mude em volta deles, e a skill `sessao-organizar-saga` para e pergunta quando um volume novo deslocaria um deles.
- A coleção 1, "A origem", tem os 95 anos conferidos na fonte e a ordem dos volumes fechada: seis volumes mudaram de lugar, outros foram renumerados com eles, e o 94 passa a se chamar "A computação ubíqua".

### Corrigido

- A página da coleção do livro novo não sugere mais que alguma saga da lista já tem livro publicado.

## [2.38.0] · Coleções e sagas - 2026-12-28

### Adicionado

- As sagas de livros passam a se reunir em coleções: a lista mostra a coleção de cada saga, e o volume novo sabe a que coleção pertence.
- Um volume pode entrar na lista das sagas com o ano "a conferir".
- A lista das sagas traz o plano completo: 19 coleções, 127 sagas e 5.880 volumes, 424 deles com o ano já conferido na fonte.
- O README dos livros mostra cada coleção num bloco que abre e fecha, e cada coleção tem o seu README, com as sagas dela e quantos anos faltam conferir.
- As sessões dos livros passam a ter três níveis: a da coleção confere os anos e coordena as sagas, a da saga coordena os volumes, e a do volume escreve. Na lista do aplicativo, cada uma fica aninhada na do nível de cima. A coleção de uma saga só tem uma sessão para os dois papéis.
- A passagem de contexto de uma sessão de livro diz o papel dela, a coleção e a saga. A sessão de um livro e a aninhada recomeçam nelas mesmas, com `/clear`, para não sair do lugar na lista.
- O livro novo traz, depois do prefácio, uma página com a coleção, a saga, o volume e as sagas da coleção, e a `livro-planejar-volume` a preenche a partir da lista.
- A capa dos volumes novos tem um desenho só: a coleção numa faixa no alto e a saga embaixo, com cores próprias de cada livro. O número do volume só entra com o sim do autor.
- A lista das sagas fixa a tradução de CLR ("ambiente comum de execução de linguagens") e de COM ("modelo de objetos componentes").

### Alterado

- A `sessao-organizar-saga` não abre volume de uma coleção que ainda tem ano a conferir, e a conferência da lista acusa se isso acontecer.
- A lista das sagas mudou de `documentacoes/sagas/` para `documentacoes/livros/`, com uma pasta por coleção. A `sessao-organizar-saga` de uma versão anterior do plugin não a encontra: é preciso atualizar.
- As 3 sagas antigas foram distribuídas pelas novas: o C# passa a ser o volume 94 da saga 21, e o .NET, o volume 28 da saga 23, números ainda provisórios. As fronteiras apontam para os volumes novos, e os assuntos que não tinham volume próprio agora têm.

## [2.37.0] · Checagens do CI na proteção da main - 2026-12-26

### Adicionado

- O repositório público novo já nasce com a `main` exigindo o CI verde: só mescla com as checagens do seu tipo aprovadas.
- A adoção mostra as checagens do CI que a proteção da `main` ainda não exige, e só passa a exigir as que já passaram num PR do repositório.
- O `aplicar-protecao.sh` ganha `--tipo`, que exige as checagens do tipo do repositório, e `--tirar-checagem`.

### Alterado

- A checagem informada em `--checagem` tem de vir do GitHub Actions, soma às que já eram exigidas e não pede mais a branch atualizada com a `main`.

### Corrigido

- O `aplicar-protecao.sh`, rodado de novo, não apaga mais o que a proteção da `main` já tinha: checagens do CI, aprovações, exceções e outras regras ficam como estão, e ele só acrescenta o que falta.

## [2.36.10] · Regras da retrospectiva da v2.36.9 - 2026-12-26

### Alterado

- O `PADROES.md` pede, no PR que muda o código de um hook, a comparação da versão da `main` com a da branch numa lista de comandos comuns, antes da revisão de código e depois de cada rodada de correções.

## [2.36.9] · Regras da retrospectiva da v2.36.8 - 2026-12-26

### Alterado

- O `PADROES.md` pede, no hook novo ou mudado cuja decisão depende do repositório, um caso de teste para cada forma de apontar outro, e, no código que depende de quando um campo da conversa guardada muda, a medida em conversas reais.

### Corrigido

- Hooks `bloquear-push-na-main` e `bloquear-token-em-commit`: o push sem a branch escrita e o token são conferidos no repositório que o comando aponta (`cd`, `pushd`, `git -C`, `--git-dir`), e não só no da conversa. O push de uma branch de tarefa em outra pasta, ou da branch para a qual o mesmo comando acabou de mudar (`git switch`, `git checkout -b`), deixa de ser barrado porque a conversa está na `main`, e, quando não dá para saber qual é o repositório, os dois deixam passar.
- Hook `bloquear-push-na-main`: barra também o push na `main` com a saída desviada para um arquivo (`2>/dev/null`), com os argumentos quebrados em linhas por `\` e com a pasta entre aspas no `git -C`.
- Hook `bloquear-token-em-commit`: acha o token também em arquivo novo com acento no nome e em arquivo novo fora da pasta em que o commit roda.

## [2.36.8] · Regras da retrospectiva da v2.36.7 - 2026-12-26

### Alterado

- Em texto que alguém segue, a lista de mudanças tentadas vem de um agente em contexto novo, que recebe só os trechos mudados e não o teste (`github-criar-pr`, `github-mesclar-pr` e `PADROES.md`).
- O pedido de aprovação que passa do commit (PR, merge ou publicação) já diz o ensaio que o `PADROES.md` pede e o que ele cria e apaga (`git-criar-commit`, `github-criar-pr` e `PADROES.md`), e a `github-mesclar-pr` não segue sem ele. Os modelos de PR ganham uma linha para o ensaio.

### Corrigido

- Hook `avisar-skill-nao-chamada`: a branch com nome que não existe no repositório do commit, como a de um ensaio, não recomeça mais a contagem das skills chamadas, e o commit seguinte não recebe o aviso sem motivo.

## [2.36.7] · Regras da retrospectiva da v2.36.6 - 2026-12-25

### Alterado
- A `github-criar-pr` manda chamar a `documentacao-criar-diagramas` quando o diff muda um diagrama, um caminho que ele descreve ou um arquivo de uma pasta descrita.
- A `github-mesclar-pr` marca a porta sem volta da publicação no fechamento da versão, com o pedido de merge valendo como a leitura.
- Nas mudanças tentadas, cada alternativa e cada parte opcional de uma expressão regular, e cada padrão de um `case`, conta como uma condição (`PADROES.md`, o do modelo comum, a `github-criar-pr` e a `github-mesclar-pr`).
- O `PADROES.md` pede que o teste que simula um registro do Claude Code copie a forma de um real, com a origem dita no PR.

## [2.36.6] · Regras da retrospectiva da v2.36.5 - 2026-12-25

### Alterado
- O corpo de PR do loop autônomo (`tarefas-executar`) cita as mudanças tentadas em "Como testar", como os modelos de PR.

### Adicionado
- Hook `avisar-skill-nao-chamada`: o commit, a criação do PR ou o merge feito sem a skill do passo ter sido chamada, desde a criação da branch ou o último resumo automático da conversa, rende um aviso ao agente. Ele não bloqueia o comando.

## [2.36.5] · Regras da retrospectiva da v2.36.4 - 2026-12-25

### Corrigido
- O laço de testes da `github-criar-pr` funciona também quando colado no zsh num repositório sem uma das três pastas de teste; antes, ele abortava sem rodar nenhum.

### Alterado
- A `github-mesclar-pr` compara a lista de mudanças tentadas do PR com o diff antes do merge, e os modelos de PR passam a citar a lista em "Como testar".
- O `PADROES.md` pede que a exceção ou dispensa nova, ou alargada, seja procurada nos outros textos que dizem a mesma regra, e que o texto que ela contradiz seja ajustado no mesmo PR.
- A `github-criar-pr` diz de onde saem as mudanças tentadas num texto: de cada condição, ressalva e exceção da instrução, negada ou retirada numa cópia, e não da lista de frases que o teste procura.

## [2.36.4] · Regras da retrospectiva da v2.36.3 - 2026-12-25

### Alterado
- A `codigo-diagnosticar-erro` diz como reproduzir o erro que está no texto de um agente ou de uma skill: ensaiar com o texto antigo antes de corrigir, ou dizer no PR por que não foi possível, e conferir o texto novo contra esse caso em cada arquivo mudado.
- A `github-criar-pr` cobra, no passo "Testes em dia" e antes da revisão de código, pelo menos uma mudança tentada em cópia para cada condição, filtro e saída de erro do que foi mudado, com a lista no PR; antes, a regra só estava no `PADROES.md`.

### Corrigido
- O `conferir-termos.sh` dos livros acha o termo da coluna "Evitar" que o glossário traz entre aspas; antes, as aspas contavam como parte do termo e ele passava sem aviso. O ponto colado antes do termo conta como parte da palavra, e ".NET Standard" não é acusado como "NET Standard". Os livros que escrevem os termos entre aspas podem ter achados novos.

## [2.36.3] · Regras da retrospectiva da v2.36.2 - 2026-12-25

### Corrigido
- Os agentes passam a ter a instrução de não baixar nem instalar a ferramenta que falta na máquina: dizem no relatório o que faltou e o que ficou sem conferir. O `implementador` ainda restaura a dependência que o próprio projeto declara.

### Alterado
- O `PADROES.md` passa a pedir pelo menos uma mudança tentada em cópia para cada condição, filtro e saída de erro do que foi mudado, também no modelo comum dos repositórios novos, e que o texto que cita uma conferência diga o que ela não vê.

## [2.36.2] · Regras da retrospectiva da v2.36.0 - 2026-12-25

### Adicionado
- A `github-criar-pr` ganha o passo "Itens da tarefa": antes de abrir o PR, cada item do "O que fazer" e do "Critério de pronto" é conferido contra o diff. O que faltar é feito na branch ou levado ao usuário, e o PR diz o que foi resolvido sem mudar arquivo, com o que foi conferido, e o que só se confere depois de aberto. Os modelos de PR trazem o lugar para isso, e a `github-mesclar-pr` o lê antes do merge.
- A `github-criar-tarefa` procura as issues-mãe abertas e pergunta se a tarefa nova é sub-issue de uma delas. Com o sim, o comando novo `issue-ligar-mae` liga as duas, põe o item na lista da issue-mãe, confere o que gravou e avisa do PR aberto que a fecharia antes da tarefa nova.

### Alterado
- O `PADROES.md` ganha cinco regras, cada uma com o modo de conferir: repetição de revisão em skill ou agente diz quando para; toda condição "ligar quando X" tem um teste; o modelo de repositório só passa ao workflow do central uma entrada que a tag principal já tenha, ou o PR diz que o repositório novo espera a versão; teste com `set -e` guarda o código de saída na mesma linha do comando; e teste acha o passo de uma skill pelo nome, e não pelo número. As duas últimas são conferidas por uma regra de arquitetura, e os testes que não as cumpriam foram ajustados.

### Corrigido
- Fechar uma versão atualiza também o número do plugin: a `github-mesclar-pr` o põe no `plugin.json` e no `marketplace.json`, no repositório que tem os dois. O CI deste repositório reprova o PR em que ele não é o da última versão fechada no CHANGELOG (`conferir-versao-do-plugin.sh`); antes, só conferia se os números do plugin eram iguais entre si.

## [2.36.1] · Revisão das sagas - 2026-12-25

### Adicionado
- Listas das sagas: dois volumes novos, "Computação no Brasil" (saga 1) e "Git e GitHub" (saga 3), com 99 volumes no total. Cada volume com ano traz o marco que ele representa e a fonte em que foi conferido; só o ano de Objective-C ficou sem confirmação.
- Seção "Assuntos sem volume próprio" no README das sagas: diz em que livro entram análise de sistemas, computação em nuvem, IA generativa, software livre e MacApp. O `conferir-sagas.sh` acusa a linha que não diz o volume ou aponta para o errado, e as skills `sessao-organizar-saga` e `livro-planejar-volume` a levam à sessão do volume.

### Alterado
- A ordem das sagas segue a primeira versão ou publicação documentada, com o mês como desempate e as exceções explicadas. "Macintosh" entra no lugar de "MacApp", e "TensorFlow" passa a "TensorFlow e PyTorch". C# continua o volume 33 da saga 2, e .NET, o 12 da saga 3.
- Fronteiras entre os volumes: 15 linhas novas, entre elas C e Unix, JavaScript, contêineres e Git. "Redes e web" deu lugar a "ARPANET e internet" e "Invenção da web", e as outras tiveram os números acertados.

## [2.36.0] · Produção de livros em escala - 2026-12-24

### Adicionado
- Em livro, o PR que muda o texto, uma figura ou as referências passa, antes da revisão de código, pelo `verificador-de-fatos`, pelo `verificador-de-matematica` (quando a matemática muda) e pelo `revisor-de-texto`, nesta ordem, e a `github-mesclar-pr` não segue sem eles ou a dispensa. A `github-criar-spec` recebe a spec do livro já aprovada e cria a issue-mãe, uma tarefa por capítulo e a de leitura final.
- O livro novo traz o sumário das milestones, o plano das figuras e o plano de lançamento, em `documentacoes/`, com os campos por preencher. O livro que já existe os recebe ao adotar o padrão, sem sobrescrever o que tiver.
- Arquitetura da produção de livros por saga (ADR014): os diagramas `producao-de-livros`, `do-tema-as-tarefas-do-livro` e `do-capitulo-ao-livro`, e nove termos novos no glossário. Os diagramas mostram também as peças da matemática e da revisão do livro inteiro. Os diagramas do fluxo de trabalho mostram por onde um livro novo entra.
- Diagrama `quem-chama-cada-skill-e-agente`: que skill ou regra chama cada skill e cada agente do plugin, e quais ainda ninguém chama.
- Pasta `documentacoes/especificacoes/`, com a spec da produção de livros em escala como primeiro arquivo.
- Campos de issue "Modelo sugerido" e "Esforço de raciocínio": as skills `github-criar-tarefa` e `github-criar-spec` propõem os dois, com o motivo, por uma tabela de critério, e o `issue-definir-campos` (`--modelo-sugerido`, `--raciocinio` e `--motivo`) os grava no campo e na primeira linha do descritivo. A primeira tarefa de um repositório novo já sai com eles. É sugestão: o GitHub não troca o modelo da sessão.
- Comando `usos-contar`: diz quantas vezes cada skill e cada agente do plugin foi chamado entre duas versões, pelas conversas guardadas na máquina, sem copiar o conteúdo delas. A `github-fazer-retrospectiva` o usa para apontar o que devia ter entrado e não entrou.
- Skill `sessao-organizar-saga`: a sessão da saga mostra o próximo volume, cria o repositório com a confirmação do usuário e abre a sessão do volume já dentro dele, com as fronteiras e o texto de abertura. No máximo 2 volumes abertos ao mesmo tempo.
- Pasta `documentacoes/sagas/`: a lista dos volumes das três sagas, o que fica em cada um e os termos comuns, que cada sessão de volume lê antes de planejar. O `conferir-sagas.sh` reprova o PR com número pulado, contagem errada, fronteira que aponta para outro volume ou volumes abertos acima do limite.
- O livro novo nasce com as regras gerais que os livros já feitos aprenderam: o `PADROES.md` do modelo `livro/quarto` ganha as seções de conferências, código, fontes e afirmações, figuras (com o estilo delas), estrutura do capítulo e termos e língua, e o capítulo de exemplo ganha a seção do gabarito.
- O livro novo traz o modelo de especificação em `documentacoes/especificacoes/especificacao-do-livro.md`: público, o que o leitor aprende, o que fica de fora, partes e capítulos com objetivo, fontes e exemplo ou figura, nível de matemática do livro, o que ganha imagem em cada capítulo e perguntas abertas. O autor o preenche e aprova antes do primeiro capítulo.
- O livro novo nasce pronto para matemática: a fórmula sai como texto no EPUB, acompanhando a letra e o modo escuro do Kindle, e o `PADROES.md` ganha a seção "Matemática". Cada conceito traz problema, imagem, exemplo com números, parte formal e "Em outras palavras", para ser entendido também por quem pula a parte formal (ADR016). O capítulo de exemplo mostra a forma, com figura, definição, teorema e demonstração.
- Skill `livro-planejar-volume`: na sessão de um volume, lê as fronteiras e os termos da saga, entrevista o autor sobre público, recorte, nível de matemática, capítulos e entregas, levanta as fontes de cada capítulo e preenche a especificação do livro. Só depois da aprovação do autor cria a issue-mãe e as tarefas, pela `github-criar-spec`. Planejamento interrompido continua de onde parou.
- Skill `livro-escrever-matematica`: o roteiro de oito passos para cada definição, teorema ou método de cálculo de um livro, da pergunta que ele resolve ao exercício com resolução, com a demonstração completa e uma explicação que se entende sem ela. Traz a tabela da figura que serve a cada caso e de quando ela engana.
- Agente `pesquisador-de-fontes`: antes de um capítulo ser escrito, abre cada fonte, diz o que ela sustenta, com o trecho que prova, e marca como "não li" a que não alcança. A afirmação que nenhuma fonte sustenta e a que as fontes contradizem saem em listas à parte, em vez de virar texto.
- Agente `verificador-de-fatos`: em contexto novo, lista toda data, nome, número, causa e citação do capítulo pronto, abre a fonte citada de cada uma e marca "confere", "não confere", "falta fonte" ou "não conferido", com o trecho que prova. Aponta também quando o texto contradiz a si mesmo.
- Agente `verificador-de-matematica`: em contexto novo, refaz cada conta do capítulo pronto, segue cada demonstração passo a passo, resolve os exercícios antes de ver o gabarito e compara a figura e o "Em outras palavras" com o que a parte formal prova. Marca "confere", "não confere" ou "não conferido", com a conta certa ou o contraexemplo.
- Agente `revisor-do-livro-inteiro`: antes da leitura final do autor, lê o livro completo na ordem e aponta contradição entre capítulos, repetição, termo que mudou de nome, promessa não cumprida, assunto usado antes de ser explicado e o que a spec pedia e ficou de fora, com o arquivo e a linha dos dois lados. A tarefa de leitura final criada pela `github-criar-spec` começa por ele, e também dá para pedi-lo no meio do livro.
- Figuras de matemática no estilo do livro novo: geometria, reta numérica, gráfico de função, árvore, grafo e algoritmo passo a passo. A regra "só gráfico de barras" passa a valer só para dados.
- O `modelo-livro-quarto.yml` ganha o input `formula-quebrada-reprova` (padrão `false`, então nada muda para quem chama pela tag `v2`): reprova o PR quando o EPUB traz fórmula que o Quarto não converteu, cifrão separado da fórmula por espaço ou elemento fora da lista da Amazon.
- Regra de arquitetura que reprova o PR com skill ou agente que ninguém chama (`conferir-chamadas.sh`).
- Scripts de figura e de referência cruzada no repositório central: o `gerar-figura.sh` gera o PNG de uma figura a partir do SVG, e a conferência `referencias` acusa o número de capítulo ou a letra de apêndice digitados à mão. O livro novo a tem ligada.

### Alterado
- O livro novo nasce com seis conferências de texto ligadas (`termos`, `aspas`, `siglas`, `versoes`, `fontes` e `referencias`), e não só a dos termos. Referência cruzada ou citação que o Quarto não resolve reprova o PR, e as figuras do EPUB saem centralizadas e na largura da tela. Os livros que já existem não mudam; o que for adotado sem um `livro.yml` recebe as conferências ligadas e pode ter de ajustar o texto no primeiro PR.
- O agente `revisor-de-texto` lê também as fontes (`.bib`) e as figuras (`.svg`) que a branch mudou e confere todas as regras do `PADROES.md` do livro.
- Cada skill e cada agente passa a ter um ponto do fluxo que o chama: a `github-criar-tarefa` manda o pedido vago ou grande para a entrevista e o erro para o diagnóstico; a `git-criar-branch` oferece o `implementador` em tarefa `execução: autônoma` e começa o erro pela reprodução; a entrevista oferece o protótipo; a spec e o PR passam o termo novo pelo glossário; e o `CLAUDE.md` global manda oferecer a passagem de contexto. Falta o `revisor-de-texto`, que tem a sua tarefa.
- A `sessao-criar-passagem` abre a sessão seguinte com o sim do usuário: mesma pasta, mesmo nome, modelo e esforço da tarefa e a frase que manda começar pela passagem. A antiga ganha "(até a N)" no nome. A oferta sai ao terminar uma tarefa em conversa já resumida e não se repete depois de um não.
- A `github-mesclar-pr` não mescla PR que muda comportamento sem o plano de QA executado ou a dispensa do usuário, escrita com o motivo.
- O modelo sugerido e o esforço de raciocínio da tarefa passam a valer: a `git-criar-branch` põe a sessão neles antes da primeira edição, ou diz o que escolher em `/model` e `/effort` quando não consegue trocar. O comando novo `tarefa-ler-sugestao` lê a sugestão.
- O `tarefas-executar` escolhe a tarefa da volta por Prioridade e número, antes de abrir o container, e abre o Claude Code com o modelo de linguagem e o esforço de raciocínio que ela sugere. Volta que falha não trava mais a fila: a tarefa é anotada e o loop segue para a próxima.
- O agente `implementador` deixa de rodar sempre no Sonnet e recebe o que a tarefa sugere; o `revisor-de-codigo` passa a rodar sempre no Opus com esforço de raciocínio alto.
- A revisão pelo agente `revisor-de-codigo` passa a ser obrigatória antes de abrir o PR: a `github-criar-pr` a roda sem esperar pedido, e só a mudança mínima, agora definida, a dispensa. O PR ganha a seção "Revisão", com o commit revisado e o destino dos achados ou o motivo da dispensa, e a `github-mesclar-pr` não mescla sem ela. O merge também mostra o que entrou depois do commit revisado e é recusado se a branch andar depois da conferência.
- O `projeto-criar-visualizacoes` põe no Project as colunas dos campos de issue da conta que faltarem, o que atualiza um Project que já existe.
- A skill `github-criar-spec` grava a spec num arquivo de `documentacoes/especificacoes/`, num PR próprio, e a issue-mãe só aponta para ele (ADR015). O PR que muda o comportamento descrito atualiza a spec: a `github-criar-pr`, a `github-mesclar-pr`, o `revisor-de-codigo`, o modelo de PR e o `PADROES.md` dos repositórios novos passam a conferir isso. O `implementador` e o loop autônomo leem a spec no arquivo.
- A skill `github-mesclar-pr` não marca como concluída a tarefa de um PR que só faz parte dela.
- A conferência `apendices` entende a referência cruzada na coluna "Cap." da linha do tempo, como a regra do livro pede, e o `PADROES.md` do livro novo diz quando ligá-la. O número de capítulo digitado deixou de ser aceito. Quem chama o repositório central pela tag `v2` com `conferencias: todas` passa a rodar também a `referencias`, que reprova número digitado e exige `capitulos/`, `apendices/` e `index.qmd`; quem tem a `apendices` ligada precisa trocar o número da coluna "Cap." pela referência cruzada.

### Corrigido
- A verificação do texto do livro tem critério de parada: uma segunda leitura só para quem pediu correção, e o que sobrar vai ao usuário. O `revisor-de-texto` diz o commit que leu.
- A limpeza depois do merge funciona no repositório que já apaga a branch e com a sessão na `main`.
- O comando `checagens-conferir` não acusa mais falha num PR verde quando duas execuções do mesmo workflow nascem no mesmo segundo (dois rótulos postos de uma vez): a mais recente passa a ser a que começou por último, e não a de maior id.
- A skill `github-mesclar-pr` reconhece o último PR da milestone quando ele fecha também a issue-mãe, e não trata mais como último o PR que só faz parte da única tarefa aberta, o que publicaria a versão antes da hora.

## [2.35.4] · Plugin em pasta renomeada - 2026-12-23

### Corrigido
- O `plugin-atualizar` lida com projeto cuja pasta foi renomeada, com um atalho no nome antigo: atualiza a instalação da pasta verdadeira (instalando nela, se não houver), diz qual registro ficou para trás e não termina mais com erro por causa dele.

## [2.35.3] · Sagas dos livros - 2026-12-23

### Alterado
- Os documentos do repositório e a skill `documentacao-criar-diagramas` não tratam mais os livros do C# e do .NET como volumes de uma saga só; o `ROADMAP.md` deixa de listar como próximos os passos que os dois livros já deram.

## [2.35.2] · Regras da retrospectiva da v2.35.1 - 2026-12-22

### Alterado
- A skill `github-mesclar-pr` avisa, antes de mesclar um PR que muda comportamento, quando "Como testar" não diz o que o ensaio ou o teste manual mostrou. No repositório central, o `PADROES.md` exige o ensaio de ponta a ponta para skill que muda repositório.

## [2.35.1] · Adoção sem proteção falsa - 2026-12-22

### Corrigido
- Adoção: com o código fora de `codigos-fontes/`, o `ci.yml` deixava o repositório verde sem testar nada. Agora a skill acha a pasta do projeto e aponta o CI para lá, e o plano bloqueia o `ci.yml` que miraria numa pasta vazia.
- Adoção: o ADR001 não afirma mais uma licença nem o `publicar` que a adoção pode não ter aplicado.
- Adoção: a skill manda ler o comando de teste antes de rodá-lo, considera o `CHANGELOG.md` na versão da milestone e revê o `publicar.yml` quando o CHANGELOG é trocado; a lista de rótulos que faltam não repete nomes.

## [2.35.0] · Diagnóstico de repositório antigo - 2026-12-22

### Adicionado
- Agente `diagnosticador-de-repositorio`: compara um repositório antigo com o `PADROES.md`, o glossário, os ADRs e os diagramas, na área pedida ou no repositório inteiro, e propõe tarefas de refatoração sem alterar nada. A skill `github-adotar-repositorio` passa a oferecê-lo no fim.

## [2.34.1] · Teste do ajuste do EPUB independente da pasta - 2026-12-22

### Corrigido
- O teste do `ajustar-epub.sh` dá o mesmo resultado de qualquer pasta: antes, falhava quando chamado de um livro com partes.

## [2.34.0] · Adoção de repositório existente - 2026-12-22

### Adicionado

- Skill `github-adotar-repositorio`: leva um repositório existente ao padrão. Mostra antes o que falta e o que difere, pergunta arquivo por arquivo (manter, juntar ou substituir), aplica as configurações do GitHub só com confirmação e deixa o `publicar.yml` de fora quando o merge criaria um release de versão antiga.
- `aplicar-rotulos.sh --manter-extras`: cria os rótulos padrão sem remover nenhum.

### Alterado

- A montagem dos arquivos do kit passa para o `montar-kit.sh`, usado pela criação e pela adoção; o repositório criado não muda.

## [2.33.0] · Fluxo de ponta a ponta nos diagramas - 2026-12-22

### Adicionado

- Diagramas do fluxo de ponta a ponta em `documentacoes/diagramas/processos/`: o mapa (repositório novo e existente), os caminhos até a tarefa (entrevista, protótipo, spec, diagnóstico de erro) e o apoio durante a tarefa (agentes, glossário, diagramas, passagem de contexto e hooks).

## [2.32.0] · Partes no índice do EPUB - 2026-12-22

### Adicionado

- O índice do EPUB agrupa os capítulos por parte (`part:` do `_quarto.yml`), como o do PDF; cada parte abre no seu primeiro capítulo, e livro sem partes não muda. A ordem dos capítulos vem do `quarto inspect`, lido com o `jq`. Se o índice não bater com ela (um arquivo com dois títulos de primeiro nível, por exemplo), o `ajustar-epub.sh` falha com mensagem; parte com arquivo `.qmd` próprio não é suportada, e o índice fica sem as partes, com aviso.

## [2.31.0] · Regras da retrospectiva da v2.30.0 - 2026-12-22

### Adicionado

- O `PADROES.md` e a skill `github-criar-pr` pedem, na conferência ou no filtro novo, o caso parecido que não pode pegar.

## [2.30.0] · Referências sem palavra repetida - 2026-12-22

### Adicionado

- O `conferir-citacoes.sh` acusa a palavra repetida antes de referência cruzada ("capítulo @sec-x" sai no livro como "capítulo Capítulo 6") e manda usar `[-@sec-x]`; o achado reprova, salvo nos capítulos com aviso, então um livro com `citacoes` ligada pode passar a falhar. O modelo de livro traz a regra, e capítulo não se cita com o número digitado.

## [2.29.0] · Diagramas conferidos nos livros - 2026-12-22

### Adicionado

- O `modelo-testes-livro.yml` ganha a entrada `diagramas` (desligada por padrão): com `diagramas: true`, um job renderiza com o `mmdc` os diagramas Mermaid do livro e reprova o que o Mermaid não aceita. O `conferir-diagramas.sh` deixa de fora a pasta `.central`, o checkout do central dentro do livro; a entrada exige a versão do central que traz essa exclusão (v2.29.0 ou mais nova), e o livro só a liga depois de a `v2` chegar lá. A regra 38 de arquitetura confere a entrada, o `if` e a versão do `mermaid-cli`, que tem de ser a do `ci.yml`.

## [2.28.0] · Diagramas conferidos no CI - 2026-12-22

### Adicionado

- O CI do repositório central renderiza os diagramas Mermaid com o `mmdc` (`@mermaid-js/mermaid-cli` 12.2.0) e reprova o PR que traz um diagrama que o Mermaid não aceita. O `codigos-fontes/workflows/conferir-diagramas.sh [--exigir] [raiz]` confere os diagramas do projeto e dos modelos de projeto, nomeia o arquivo e o erro, e separa diagrama reprovado (saída 1) de `mmdc` com defeito (saída 2). A regra 37 de arquitetura confere o script, o teste e o passo do CI.

## [2.27.0] · Regras da retrospectiva da v2.26.0 - 2026-12-21

### Alterado

- O `PADROES.md` e a skill `github-criar-pr` mandam rodar o teste de correção como o comando está documentado e prová-lo contra o código antigo (falha antes, passa depois), e a skill `github-criar-tarefa` manda partir da última tag ao numerar a milestone nova. A regra 36 de arquitetura confere as frases.

## [2.26.0] · Regra da capa no CI dos livros - 2026-12-21

### Adicionado

- O `modelo-testes-livro.yml` ganha a entrada `regra-capa` (desligada por padrão): com `regra-capa: true`, a regra 9 confere que a cópia do `gerar-capa.sh` do livro é igual à do central (ADR013). A regra 35 de arquitetura confere a entrada.

## [2.25.1] · Capa de dentro da pasta - 2026-12-21

### Corrigido

- O `gerar-capa.sh` do central volta a rodar de dentro da pasta da capa: `sh gerar-capa.sh volume-2` falhava com "faltou o alvo" porque o volume é um diretório ao lado do script. Com um argumento só, ele é sempre o alvo; a pasta da capa só vale com dois argumentos.

## [2.25.0] · Busca do termo antigo nos textos - 2026-12-21

### Alterado

- A skill `github-criar-pr` e o `PADROES.md` mandam buscar o termo antigo (`grep -rn`) no README, nos diagramas, no ROADMAP e nas descrições de input dos workflows quando uma mudança troca um nome, um gatilho, o número de uma regra ou uma lista. A regra 34 de arquitetura confere as duas frases.

## [2.24.0] · Capa gerada no central - 2026-12-21

### Adicionado

- O `gerar-capa.sh`, que gera a capa do livro (JPEG de 1600 x 2560 px), passa a ter a fonte única no repositório central, em `codigos-fontes/testes-de-livro/`, com teste próprio (com `qlmanage` e `sips` falsos). Ele recebe a pasta da capa como primeiro argumento (sem ele, usa a pasta onde está) e para com mensagem se faltar a fonte ou se o `base64` falhar. A regra 9 de arquitetura de livro confere que a cópia do livro é igual à do central; ela só roda com `REGRA_CAPA=1`, até os livros trocarem a cópia antiga. O modelo `livro/quarto` não traz o script.

### Alterado

- O script `conferir-estrutura-do-projeto.sh`, e com ele o workflow `estrutura` do projeto novo, acusa também o `(definir` esquecido no `ROADMAP.md`, que o modelo traz em três linhas. O `ROADMAP.md` passa a ser arquivo obrigatório na raiz, como o `CLAUDE.md`, o `PADROES.md` e o `README.md`.

## [2.23.0] · Regras da retrospectiva da v2.22.0 - 2026-12-21

### Alterado

- A skill `github-criar-pr` manda conferir, quando entra workflow novo no modelo comum, a lista da skill `github-criar-repositorio` e a tabela de workflows do README, e o `PADROES.md` proíbe texto que promete trabalho futuro. Uma regra de arquitetura confere as duas coisas.

## [2.22.0] · CI do projeto novo - 2026-12-21

### Adicionado

- O projeto novo ganha o workflow `estrutura.yml`, que só chama o `modelo-estrutura.yml@v2` do repositório central e avisa, em todo PR, o marcador `(preencher` esquecido, a raiz fora do padrão e o índice de diagramas sem data. O achado só avisa por padrão; `estrutura-obrigatoria: true` faz o job falhar. O script `conferir-estrutura-do-projeto.sh` ganhou a opção `--aviso`.
- O script `conferir-estrutura-do-projeto.sh`, em `codigos-fontes/workflows/`, acusa o que o projeto novo deixou como estava: o marcador `(preencher` em `CLAUDE.md`, `PADROES.md` e `README.md`, a raiz com algo além de `codigos-fontes/`, `documentacoes/`, `testes/`, arquivos `.md`, licença e dotfiles, e a linha do índice de diagramas sem data (com a regra 8 para o resto). Sai com 0 sem achado, 1 com achado e 2 em erro.

### Alterado

- As regras da retrospectiva da v2.21.0: a `github-criar-pr` manda rodar `git add -A` antes dos testes (arquivo novo ainda não rastreado passa na máquina e cai no CI) e conferir a lista do que mudar e o `CLAUDE.md` do modelo quando o diff toca `modelos/`, e o `PADROES.md` manda conferir na fonte o texto sobre regra de terceiro.

## [2.21.0] · Modelo do livro pronto de fábrica - 2026-12-21

### Adicionado

- O modelo do livro (`livro/quarto`) nasce com quatro diagramas em Mermaid, já no índice com a data: da fonte ao livro, da tarefa ao release (que aponta para o do repositório central), publicar depois do merge e do EPUB ao painel da KDP. A regra 29 do teste de arquitetura exige os arquivos, e a regra 8 passa num livro novo.
- Registro de decisão ADR013: o `gerar-capa.sh` das capas da saga passa a ter a fonte única no repositório central, com uma cópia em cada livro conferida por regra; o desenho e as fontes da capa continuam em cada livro, e o modelo do livro não traz o script.
- O modelo do livro (`livro/quarto`) nasce com a entrada `capa-do-epub` comentada no `livro.yml` e no `publicar.yml` (com o aviso de que a capa vai à parte no painel da KDP e o EPUB com a capa dentro serve só para ler), com o `ajustar-epub.sh` em `codigos-fontes/templates/` ligado por `post-render` e com `documentacoes/publicacao-kdp.md`, que traz as decisões da publicação e a regra de nunca escrever num repositório público nota do painel, ASIN, royalties ou vendas. A regra 28 do teste de arquitetura confere que a cópia do `ajustar-epub.sh` é igual à do central.
- O modelo do livro (`livro/quarto`) nasce com as quatro listas das conferências de texto, vazias (`capitulos-com-aviso.txt`, `termos-ignorados.txt`, `siglas-dispensadas.txt` e `glossario-so-do-projeto.txt`, em `codigos-fontes/scripts/`), com a pasta `codigos-fontes/apendices/`, com o `.gitignore` do Quarto em `codigos-fontes/` e com a conferência dos termos que o glossário manda evitar ligada no `livro.yml` (`conferencias: termos`). O `executar-conferencias.sh` aceita os nomes das conferências que devem rodar (`termos aspas`) ou `todas`, e o nome que não existe é erro.
- O repositório central publica as conferências de texto dos livros: os nove `conferir-*.sh` (termos, aspas, versões, glossário, fontes, citações, siglas, apêndices e status) em `codigos-fontes/testes-de-livro/conferir/`, o `ajustar-epub.sh`, o `renderizar-diagramas.sh` e o `executar-conferencias.sh`, que roda todas na raiz do livro. O `modelo-testes-livro.yml` ganha o job `conferencias`, ligado pela entrada `conferencias` (`todas` ou os nomes das conferências, como `termos aspas`; vazia por padrão, para o livro que ainda não tem os arquivos delas não reprovar). Cada script tem o teste unitário, que reúne os casos dos dois livros da saga, e a regra 26 do teste de arquitetura confere que nenhum fica sem teste. Os livros ainda guardam as suas cópias: apagá-las e ligar o job é a adoção, uma tarefa em cada livro depois do release.

### Alterado

- O modelo do livro (`livro/quarto`) nasce com um `CLAUDE.md` curto, com uma linha por comando e por workflow que ele tem, e a skill `github-criar-repositorio` avisa, ao fim da criação de um livro, que o EPUB e o PDF das releases ficam baixáveis por qualquer pessoa num repositório público e manda conferir as regras atuais da KDP Select e do DRM. A regra 25 do teste de arquitetura confere o `CLAUDE.md` do livro: cabeçalho, seções e nenhuma linha de parágrafo.
- A conferência dos `conferir-*.sh` dos livros mostrou que o repositório central não tem nenhum deles: ficam copiados nos dois livros, idênticos, e só os testes do `ajustar-epub`, do `conferir-apendices` e do `conferir-termos` e o `gerar-capa.sh` derivaram. As tarefas #184 (o central publica os scripts) e #185 (decidir o `gerar-capa.sh`) tratam disso.
- O `PADROES.md` ganha a regra de citar um passo de skill ou de comando pelo nome, nunca pelo número, e a regra 24 do teste de arquitetura (`conferir-passo-por-nome.sh`) reprova "passo N da `skill`" em skills, README e documentação. O glossário ganha o termo "tag principal".
- No repositório central, a skill `github-mesclar-pr` manda atualizar o plugin na máquina logo depois do `publicar` verde, sem pedir confirmação, e dizer o que foi atualizado.

## [2.20.1] · Regras de teste, termos e ajustes de skills - 2026-12-21

### Alterado

- O `PADROES.md` ganha três regras da retrospectiva da v2.20.0: o teste de estrutura limita a busca à seção do arquivo e é provado com uma cópia mudada; o script que monta texto com `$(...)` confere os insumos, e o caso de falha da ferramenta simulada prova a causa; termo novo entra no glossário no mesmo PR, e "modelo" nunca vai sozinho. As duas primeiras e a do glossário também entram no `PADROES.md` dos repositórios novos.
- O ADR008 ganha uma seção "Atualização" dizendo que a tag principal dos workflows é a `v2` e que os arquivos chamados ganharam o prefixo `modelo-` (a decisão original cita `@v1` e `livro-quarto.yml`), para quem segue o link do ADR001 dos repositórios novos.
- A skill `github-criar-pr` ganha o passo "Testes em dia" antes de abrir o PR: rodar o que o `validar` do CI roda (as três pastas de teste, `unitarios`, `integracoes` e `arquiteturas`, neste padrão de repositório) e os scripts também com o dash, com o comando na skill. Quando algo falha, a skill manda rodar o script de novo sem suprimir a saída. Antes, o PR podia abrir com teste de integração por rodar.

### Corrigido

- A skill `github-mesclar-pr` conta como item sem marcar só a linha de checklist de verdade, e não mais o texto `- [ ]` entre crases na descrição do PR ou da tarefa, que dava "sobrou 1" sem item por marcar.

## [2.20.0] · Modelo com diagramas, lista do que mudar e ajustes do widget - 2026-12-21

### Adicionado

- O modelo comum de repositório novo nasce com `documentacoes/diagramas/` (README com o índice por assunto), a seção "Diagramas" no `PADROES.md` e a pasta listada no README do modelo. O modelo do livro continua com as regras próprias, agora numa seção "Diagramas do livro", sem repetir a do modelo comum. A regra 21 do teste de arquitetura exige tudo isso nos modelos.
- O `PADROES.md` do modelo comum de repositório novo traz as seções "Testes", "Scripts" e "Trabalho", com o que as retrospectivas do projeto ensinaram: ferramenta simulada com modo de falha, mudança numa cópia para ver o teste cair, teste do script também no dash, `printf` no lugar de `echo`, uma tarefa por PR e item não feito que vira outra tarefa. "Testes" e "Scripts" dizem que valem só onde o repositório tem testes automatizados ou scripts de shell; sem testes, a régua de qualidade diz como o conteúdo é conferido. O teste de arquitetura do repositório central exige as seções (regra 22).
- A régua de qualidade do `PADROES.md` do modelo comum ganha uma linha para o repositório sem testes automatizados: em vez de "Produção: testado", o `PADROES.md` diz como o conteúdo é conferido, e o PR diz que a conferência foi feita. A regra 22 do teste de arquitetura exige a linha.
- A tarefa inicial de um repositório novo e o fim da skill `github-criar-repositorio` trazem a lista do que o projeto novo precisa mudar, na ordem do que o agente lê primeiro: `CLAUDE.md`, README, glossário, `PADROES.md`, registros de decisão, diagramas, ROADMAP e milestone, mais os itens do tipo (projeto em `codigos-fontes/` no .NET e no Node; título, capa, prefácio e primeiro capítulo no livro) e a conferência de que nenhum `(preencher` nem `(definir` sobrou. A simulação mostra a mesma lista. As listas ficam em `lista-do-que-mudar/` da skill, e a regra 23 do teste de arquitetura exige uma por tipo.
- A skill `github-criar-repositorio` avisa, antes de rodar, que o `README.md` do `--conteudo` vai para `codigos-fontes/` (também o que está dentro da pasta única de um `.zip`) e que a raiz fica com o `README.md` do modelo de repositório. O script repete o aviso e, nesse caso, põe na tarefa inicial e na lista do fim o item de decidir qual README fica na raiz.
- O repositório novo nasce com o `ADR001`, "Adota o kit do repositório central", que registra de onde vêm a licença, os workflows, a publicação e os diagramas, com links para os ADRs 005, 008, 010 e 012 do repositório central. O índice dos ADRs o lista, e os ADRs do projeto começam no `ADR002`.

### Alterado

- O `projeto-atualizar-tarefa` passa a usar a API REST de Projects quando o GraphQL recusa por limite de requisições, e avisa que o fez. Qualquer outro erro do GraphQL continua sendo erro, e a REST também falhando sai com 1. Pela REST, sem `--projeto`, o Project é o do dono com o mesmo nome do repositório, e o status nativo da própria issue, que só existe no GraphQL, fica pendente com um aviso. As skills `github-mesclar-pr` e `git-criar-branch` deixam de mandar refazer o Status depois.

### Corrigido

- O passo "CI verde" do `github-mesclar-pr` não barra mais o merge por uma execução `cancelled` antiga. O novo comando `checagens-conferir` olha só a execução mais recente de cada checagem, por nome: o workflow `changelog` cancela a execução anterior a cada rótulo posto no PR, e os `check-runs` do commit traziam `cancelled` junto dos `success`. Execução mais recente falhando ou cancelada continua barrando.

## [2.19.0] · Regra 20 como erro - 2026-12-21

### Alterado

- A regra 20 do teste de arquitetura passa a reprovar, e não só avisar, quando um teste grava um argumento com `echo`: o `conferir-echo-de-argumentos.sh` sai com 1 e a regra falha. Os dez `echo` dos sete testes antigos que estavam na lista passaram a gravar com `printf '%s\n'`, e todos os testes de `testes/unitarios/` passam com o `sh` e com o dash. Teste novo com `echo` de argumento leva o `printf` no mesmo PR.

## [2.18.1] · Teste de script no dash - 2026-12-21

### Adicionado

- Regra 20 do teste de arquitetura: avisa dos testes que gravam um argumento com `echo` (`conferir-echo-de-argumentos.sh`, com teste próprio), porque o `echo` do dash, o `sh` do CI do Linux, interpreta a barra invertida do texto e o teste passa no `sh` do macOS e reprova no CI. Por enquanto só avisa, e dez linhas de sete testes antigos aparecem na lista; a regra passa a reprovar quando estiverem limpas.

### Alterado

- O `PADROES.md` passa a pedir que o teste de script rode também com o dash antes do PR e que a ferramenta simulada grave o que recebeu com `printf '%s\n'`, nunca com `echo`, quando o texto traz caminho ou entrada livre.

## [2.18.0] · Plugin atualizado após o release - 2026-12-21

### Adicionado

- Comando `plugin-atualizar`: depois do release do repositório central, atualiza o plugin `base` na máquina (o marketplace, o escopo de usuário e cada projeto em que ele está instalado), pula a pasta que não existe mais (worktree apagado) e confere que cada escopo ficou na versão do `plugin.json`, acusando quando o release ainda não chegou. Fora do repositório central, ou sem o `claude` ou o `jq`, avisa e não faz nada. A skill `github-mesclar-pr` o roda depois de conferir o workflow `publicar` e o release; as sessões abertas só pegam a versão nova ao reiniciar.

## [2.17.0] · Regra 19 como erro - 2026-12-20

### Alterado

- A regra 19 do teste de arquitetura passa a reprovar, e não só avisar, quando um passo de workflow com mais de uma condição não tem teste de modelo: o `conferir-passos-de-workflow.sh` sai com 1 e imprime `erro:` no lugar de `aviso:`. Passo novo com lógica leva o teste no mesmo PR. Os três passos que estavam sem teste já foram cobertos na versão 2.16.1.

## [2.16.2] · Regra do stub com falha - 2026-12-20

### Alterado

- O `PADROES.md` passa a pedir que o teste de um passo de workflow prove também a falha: a ferramenta simulada tem um modo de falha, nenhum comando seguinte esconde o resultado, e as entradas ganham caso com espaço, valor vazio e valor inesperado. Antes do PR, o passo é alterado numa cópia para conferir que o teste cai, e o PR lista o que foi tentado.

## [2.16.1] · Testes dos passos de workflow - 2026-12-20

### Alterado

- Os três passos de workflow que o aviso da regra 19 listava ("Gerar formatos", "Publicar a versão" e "Procurar a solução ou o projeto") passam a ter teste de comportamento em `testes/unitarios/`, com as ferramentas simuladas; o aviso deixa de listar passos sem teste.

## [2.16.0] · Teste de hook por forma - 2026-12-20

### Alterado

- O `PADROES.md` passa a dizer que formas de comando o teste de um hook precisa cobrir (prefixos, o que vem depois do último argumento e heredoc) e que a expressão do hook casa por argumento ancorado, com caso de aceite para o mesmo texto em outro lugar.

## [2.15.3] · Guarda da main: formas que faltam - 2026-12-20

### Corrigido

- O hook `bloquear-push-na-main` passa a barrar também o push que aponta a `main` (ou `master`) por `refs/heads/main`, com a branch entre aspas, com `git "push"` ou `"git" push` entre aspas, o push com `--mirror` ou `--all` (que envia todas as branches) e a exclusão pela API do GitHub quando a opção `-X DELETE` vem depois do caminho `refs/heads/main`. Branches de tarefa, como `feature/main/x` e `bugfix/main-menu/3`, e a leitura com `git log origin/main` continuam passando. Seguem fora do alcance do hook, e o `pre-push` local e o ruleset do GitHub cobrem o push real: o nome da branch montado por variável (`${b}`) ou por substituição, o curinga `refs/heads/*:refs/heads/*`, a quebra de linha no meio dos argumentos, `gh api graphql` com `deleteRef` e a exclusão da proteção da branch.

## [2.15.2] · Guarda da main sem brechas de forma - 2026-12-20

### Corrigido

- O hook `bloquear-push-na-main` passa a barrar o push à `main` (ou `master`), o push forçado, a exclusão da branch e a mudança do `core.hooksPath` também quando o comando vem depois de `env`, `if`, `for`, `nohup`, `xargs`, `sh -c`, `$(...)` ou de um caminho como `/usr/bin/git`. Antes, só a chamada no começo da linha era reconhecida. O corpo de um heredoc que só grava um arquivo continua sem ser lido, e um texto entre aspas que traga o comando completo, como `git push origin main`, passa a ser lido como chamada. Por isso as skills `git-criar-commit` e `github-criar-pr` mandam pôr esse texto num heredoc ou em `--body-file`.

## [2.15.1] · Hooks que olham só chamadas reais - 2026-12-20

### Corrigido

- Os hooks `bloquear-co-authored-by`, `bloquear-no-verify`, `bloquear-token-em-commit` e `bloquear-rodape-no-pr` deixam de barrar um comando só porque o corpo de um heredoc que grava um arquivo (um diagrama ou um documento, por exemplo) cita `git commit`, `git push`, `gh pr create` ou a opção que pula verificações. O heredoc lido por um shell (`sh`, `bash`, `eval`) e o que não fecha continuam sendo conferidos, e a mensagem de um commit real, mesmo num heredoc, continua sendo lida inteira. Um `echo` que só cita o comando ainda é barrado.

## [2.15.0] · Diagramas do fluxo do zero - 2026-12-20

### Adicionado

- Quatro diagramas de ponta a ponta do fluxo do zero, em `documentacoes/diagramas/`: do repositório vazio à primeira tarefa (o que a skill `github-criar-repositorio` cria e em que ordem), o ciclo de uma tarefa em sequência, com o Daniel, o Claude Code, as skills, os hooks, os agentes e o GitHub, os hooks por momento, com o que cada um bloqueia, e os agentes e a retrospectiva no fluxo. O diagrama `da-tarefa-ao-release` passa a apontar para eles. Os diagramas ficam só no repositório central; os livros ligam os seus a estes por link, sem copiá-los.

## [2.14.0] · Passos de workflow testáveis - 2026-12-20

### Adicionado

- O `PADROES.md` ganha a regra de que a lógica de um passo de workflow (um `run:` com mais de uma condição) vai para um script testado pela interface ou tem um teste que extrai o passo do YAML e o executa. O novo `conferir-passos-de-workflow.sh` (regra 19 do teste de arquitetura, com teste próprio) avisa dos passos com mais de uma condição que nenhum `testar-*-modelo.sh` exercita; o aviso só vira erro quando esses passos ganharem teste. O termo "passo de workflow" entra no glossário.

## [2.13.0] · EPUB com capa na release - 2026-12-20

### Adicionado

- O `modelo-livro-quarto.yml` ganha o input `capa-do-epub` (caminho da imagem da capa, relativo à pasta do livro; padrão vazio, então nada muda para quem chama pela tag `v2`). Preenchido, o modelo gera também um EPUB com a capa dentro, com `-com-capa` antes de `.epub` no nome, ao lado do EPUB sem capa (o da Amazon KDP, que não muda); o EPUBCheck valida os dois, a conferência de arquivos cobre o EPUB com capa e a release sobe os dois. O render vem do novo `gerar-epub-com-capa.sh` e respeita as conferências de referência e de citação não resolvida. Exige `epub` em `formatos`.

### Alterado

- O EPUBCheck do `modelo-livro-quarto.yml` valida todos os EPUBs da saída, e não só o primeiro.

## [2.12.0] · Retrospectiva com a causa confirmada - 2026-12-19

### Alterado

- A skill `github-fazer-retrospectiva` manda confirmar a causa de cada correção nos dados (corpo do PR, `closingIssuesReferences`, log do CI) antes de propor a tarefa: a lista mostrada ao usuário traz como cada causa foi confirmada, e a causa sem confirmação vai marcada como hipótese e não vira tarefa. Motivo: uma tarefa foi criada com a causa errada e teve de ser reescrita.

## [2.11.0] · Skills e CI mais robustos - 2026-12-19

### Adicionado

- A skill `git-criar-branch` ganha a seção "PR que só faz parte da tarefa": a branch ligada pelo `gh issue develop` fecha a tarefa no merge mesmo com `Refs #N` no corpo do PR (foi o que fechou e reabriu tarefas nos livros do .NET e do C#). A seção traz as saídas (criar a branch sem ligar, desligar com `deleteLinkedBranch`, dividir a tarefa) e a conferência de `closingIssuesReferences`.
- As skills `github-criar-pr` e `github-mesclar-pr` mandam conferir `closingIssuesReferences` antes do merge, e a `github-criar-pr` separa `Closes #N` (PR que conclui a tarefa) de `Refs #N` (PR parcial).

### Corrigido

- A skill `github-criar-pr` e o comando `tarefas-executar` pegam a URL do PR com `gh pr view` em vez de capturar a saída do `gh pr create`, que trazia o aviso "hint: ... gh event listen ..." no lugar da URL e fazia o `gh pr edit` e o `projeto-atualizar-tarefa` seguintes falharem.

### Alterado

- Os modelos reutilizáveis que rodam em PR (`modelo-changelog`, `modelo-ci-dotnet`, `modelo-ci-node`, `modelo-livro-quarto`, `modelo-testes-livro` e `modelo-verificar-links`) e o `ci.yml` do repositório cancelam a execução anterior do mesmo PR quando chega um commit novo, o que poupa a cota de Actions. O cancelamento vale só para `pull_request`; execuções em `push` na `main` continuam completas, e o `publicar` nunca cancela. Quem chama os modelos pela tag `v2` não precisa mudar nada.

## [2.10.0] · Citação não resolvida reprova - 2026-12-19

### Adicionado

- O `modelo-livro-quarto.yml` ganha o input `citacao-nao-resolvida-reprova` (padrão `false`, então nada muda para quem chama pela tag `v2`): com `true`, o passo "Gerar formatos" falha se o `quarto render` acusar citação não resolvida (`[WARNING] Citeproc: citation CHAVE not found`), citando as linhas; o render sai com status 0 mesmo com o aviso, por isso só a conferência do log pega. Vale também para a citação narrativa sem colchete. O `referencia-nao-resolvida-reprova` não muda, e os dois podem estar ligados juntos. O `renderizar-conferindo.sh` ganha a opção `--citacao-reprova`.

## [2.9.0] · Referência não resolvida reprova - 2026-12-19

### Adicionado

- O `modelo-livro-quarto.yml` ganha o input `referencia-nao-resolvida-reprova` (padrão `false`, então nada muda para quem chama pela tag `v2`): com `true`, o passo "Gerar formatos" mostra a saída de cada `quarto render` e falha se ela acusar referência cruzada não resolvida (`Unable to resolve crossref`), citando as linhas; o status do render nunca se perde. A lógica fica no `renderizar-conferindo.sh`, em `codigos-fontes/testes-de-livro/`, que o modelo traz da tag `versao-do-central` (input novo, padrão `v2`). Cada livro liga o input no seu `livro.yml`.

## [2.8.1] · ShellCheck local - 2026-12-19

### Adicionado

- O teste de arquitetura roda o ShellCheck e o actionlint nos mesmos arquivos do CI quando estão instalados e só avisa quando não estão, para o erro aparecer antes do PR (`codigos-fontes/workflows/rodar-linters.sh`, que o `ci.yml` também usa para o ShellCheck). O `CONTRIBUTING.md` e o `PADROES.md` dizem como instalar e rodar.

## [2.8.0] · Milestone obrigatória e merge sem GraphQL - 2026-12-19

### Adicionado

- O `modelo-changelog.yml` ganha o job `milestone`, que confere que o PR e a tarefa que ele fecha (`Closes #N`) têm milestone: aviso por padrão e erro com o parâmetro novo `milestone-obrigatoria: true`, que o `changelog.yml` deste repositório liga. O PADROES.md ganha a seção "GitHub" com a regra.

### Corrigido

- A skill `github-criar-pr` para quando a tarefa não tem milestone e manda anexar uma (propondo criar a milestone, se faltar) antes de abrir o PR, e a `github-criar-tarefa` não cria tarefa sem milestone: tarefa e PR sempre têm milestone.
- A skill `github-mesclar-pr` conta as tarefas abertas da milestone, no passo de fechar a versão, pela API REST (`issues?milestone=`, sem os PRs) em vez de `gh issue list`, que usa o GraphQL; o teste de arquitetura passa a conferir isso. O fluxo de merge inteiro roda sem GraphQL.

## [2.7.1] · Absorvida no milestone-conferir - 2026-12-19

### Corrigido

- O `milestone-conferir` aceita a tarefa absorvida por outra (comentário "Absorvida pela tarefa #N", "dono/repo#N" ou "#N do central", com `--central` para dizer qual é o central): ela deixa de ser acusada só quando a tarefa que a absorveu está fechada com PR, e a saída diz qual foi. A fechada à mão sem motivo continua acusada.

## [2.7.0] · Fluxo de versão sem GraphQL - 2026-12-18

### Adicionado

- Comando `milestone-conferir`: lista as tarefas fechadas de uma milestone sem PR (fechadas à mão, sem `Closes #N` mesclado), que deixariam a versão sem commit para a tag. Usa só a API REST e falha aberto sem o `gh` ou o `jq`. A skill `github-mesclar-pr` o roda no passo de fechar a versão e avisa o usuário antes de fechar.

### Corrigido

- A skill `github-mesclar-pr` espera o CI, mescla, apaga a branch e marca os checklists pela API REST (`gh api`), sem `gh pr checks --watch`, `gh pr merge` nem `gh pr edit`, que usam o GraphQL e travaram o merge quando o limite de requisições estourou. A skill `git-criar-branch` diz o que fazer quando o `gh issue develop` falha por esse limite: criar a branch com `git switch -c`, enviar e ligar à tarefa depois; as duas avisam que o `projeto-atualizar-tarefa` também falha e que o status se refaz depois.
- O `changelog-versao --fechar` põe a seção da versão fechada antes da primeira seção de versão menor que ela, mantendo o CHANGELOG em ordem decrescente (versão menor que todas vai para o fim), em vez de sempre no topo. O `versao-publicar` e os workflows `publicar` leem a primeira seção `## [X.Y.Z]`, que agora é sempre a maior versão: fechar uma versão antiga não a publica no lugar da mais nova.

## [2.6.1] · Correção do verificador de links - 2026-12-18

### Corrigido

- O verificador de links dos livros confirma com `GET` qualquer resposta de erro do `HEAD` antes de dar o link por quebrado (a falha de DNS fica de fora): servidores como o nuget.org respondem 404 ao `HEAD` de páginas que existem e abriam tarefas falsas.

## [2.6.0] · Verificador de links - 2026-12-18

### Adicionado

- Verificador de links dos livros: o `verificar-links.sh` lê as URLs do `referencias.bib`, abre uma tarefa por link quebrado (404, 410 ou falha de DNS) sem repetir a já aberta e deixa os inconclusivos (401, 403, 429, 5xx e tempo esgotado) só no resumo da execução. O `modelo-verificar-links.yml` o roda num workflow reutilizável, e o modelo `livro/quarto` ganha o `verificar-links.yml`, semanal e manual, nunca em PR. Não bloqueia nada.

## [2.5.0] · Diagramas - 2026-12-18

### Adicionado

- Diagramas do central: as sequências do modelo de testes e da publicação da versão, os estados da tarefa e a relação entre milestones, tags e releases (`documentacoes/diagramas/sequencias/`, `estados/` e `dados/`).
- Diagramas do central: contêineres do plugin `base` e dos testes dos livros, e o processo da tarefa ao release (`documentacoes/diagramas/conteineres/` e `processos/`).
- O item "Diagramas conferidos" entra na lista de documentação do PR (skill `github-criar-pr`, modelo de PR e conferência da skill `github-mesclar-pr`) e na revisão do `revisor-de-codigo`.
- O modelo `livro/quarto` nasce com `documentacoes/diagramas/README.md`, a seção "Diagramas" no `PADROES.md` e os termos de diagrama no glossário; o modelo de um tipo pode acrescentar ao `PADROES.md` e ao glossário com os arquivos `padroes.extra` e `glossario.extra`.
- Regra 8 de arquitetura (`regra-08-diagramas.sh`), que confere `documentacoes/diagramas/`: todo diagrama está no índice, toda linha do índice aponta para um arquivo que existe, todo diagrama tem "Última conferência: AAAA-MM-DD" e as pastas são só as dos tipos. Roda nos livros pelo modelo de testes e neste repositório pelo CI; sem a pasta, passa.
- Skill `documentacao-criar-diagramas`: cria, atualiza e confere diagramas de arquitetura em Mermaid, com o modelo de arquivo (pergunta, tipo, assunto, o que descreve, data da última conferência, legenda), o índice e a lista dos diagramas que o diff de um PR toca.
- Diagramas: `documentacoes/diagramas/` nasce com o índice e o diagrama de contexto do repositório central (`contexto/visao-geral.md`).
- Diagramas: o ADR012 registra a decisão de documentar o projeto com diagramas em Mermaid, por tipo, em `documentacoes/diagramas/`; o `PADROES.md` ganha a seção "Diagramas" e o glossário ganha os termos da seção (diagrama de arquitetura, de contexto, de contêineres, de processo, de sequência, de estados, de dados, linha do tempo e "Última conferência").

## [2.4.0] · Testes dos livros - 2026-12-18

### Adicionado

- O `modelo-testes-livro.yml` roda os testes de um livro em três jobs (unitários, de integração e de arquitetura); livro sem testes avisa e passa. As regras de arquitetura (raiz organizada, chaves de citação, capítulos do `_quarto.yml`, exemplos e testes, independência dos exemplos, figuras com descrição em texto e, opcional, marcas de processo) ficam em `codigos-fontes/testes-de-livro/`, com os executores `executar-todos.sh`, `executar-unitarios.sh`, `executar-integracoes.sh` e `executar-arquitetura.sh`, que servem ao CI e à máquina local.

### Alterado

- O `livro.yml` dos livros novos ganha o job `testes`, que chama o `modelo-testes-livro.yml`.

## [2.3.0] · Validação do EPUB - 2026-12-17

### Adicionado

- O `modelo-livro-quarto.yml` valida o EPUB com o EPUBCheck, o validador oficial do formato, e mostra o relatório no resumo do job. O passo roda por padrão em todo livro que chama o modelo pela tag `v2`, mas falha aberto: erro no EPUB, falha de download ou do próprio EPUBCheck viram só um aviso, para não travar PR nem publicação. As entradas novas são `validar-epub` (liga ou desliga o passo), `epubcheck-reprova` (faz o job falhar nesses casos) e `versao-epubcheck` (só dígitos e pontos; a versão padrão, 5.4.0, tem a soma SHA-256 conferida).

### Corrigido

- A skill `github-mesclar-pr` deixa de usar o contador da milestone na API para achar o último PR dela: esse contador inclui os PRs abertos, e a versão deixava de ser fechada no último PR. Agora ela conta só as tarefas abertas da milestone (`gh issue list --milestone`) e considera o PR o último quando a única tarefa aberta é a dele.

## [2.2.0] · Modelos completos - 2026-12-13

### Adicionado

- Repositórios `backend/dotnet` e `frontend/node` nascem com um `ci.yml` fino, que chama o `modelo-ci-dotnet.yml` ou o `modelo-ci-node.yml` em `codigos-fontes/` a cada PR e a cada push na `main`.

### Alterado

- `modelo-ci-dotnet.yml` e `modelo-ci-node.yml` avisam e passam quando ainda não há solução, projeto ou `package.json`, para o CI de um repositório recém-criado não nascer vermelho.
- Os rótulos `área: código` e `área: ci` deixam de ser comuns: vêm do tipo (`backend/dotnet` e `frontend/node` ganham `área: ci`) ou, num repositório sem `--tipo`, do novo conjunto `sem-tipo`. Repositório de livro não recebe mais `área: ci`. Nos repositórios que já existem, rodar de novo `aplicar-rotulos.sh <dono/repositorio> <tipo ou sem-tipo>`.

## [2.1.0] · Publicação automática - 2026-12-13

### Adicionado

- Publicação automática (CD): depois do merge na `main`, o workflow `publicar` lê a última versão fechada no `CHANGELOG.md` e, se ela ainda não tem tag, cria a tag `vX.Y.Z`, o release com as notas da versão e fecha a milestone. Aqui ele também move a tag `v2`. Vale para este repositório e para todo repositório novo (`publicar.yml` no modelo `comum`), e no livro também gera o EPUB e o PDF e os anexa ao release (ADR010).
- Workflow reutilizável `modelo-publicar.yml` e comando `versao-publicar`, que roda também à mão e não repete uma versão já publicada.
- Entrada `tag` no `modelo-livro-quarto.yml`, para anexar os arquivos ao release de uma tag criada no mesmo workflow.

### Alterado

- A skill `github-mesclar-pr` não cria mais tag nem release: depois do merge que fecha a versão, ela confere a execução do workflow `publicar`.
- O `livro.yml` dos repositórios de livro roda só nos PRs; a publicação no release passa para o `publicar.yml`.

## [2.0.0] · Modelos separados - 2026-12-13

### Adicionado

- Modelo de repositório `frontend/node` (projeto Node, como Angular, em `codigos-fontes/`), com `.gitignore`, rótulos e tópicos próprios.
- ADR009: modelos separados do que é do repositório central.

### Alterado

- **Incompatível:** os workflows reutilizáveis ganham o prefixo `modelo-` (`modelo-changelog.yml`, `modelo-livro-quarto.yml`, `modelo-ci-dotnet.yml`, `modelo-ci-node.yml`) e passam a ser chamados pela tag `v2`. Quem chama `@v1` continua funcionando, porque a `v1` fica na 1.15.0. Para migrar, troque o nome do arquivo e a tag no `uses:`.
- Os modelos de repositório saem de dentro da skill e vão para `codigos-fontes/plugins/base/modelos/`, organizados por categoria e tecnologia: `comum/`, `backend/dotnet/`, `frontend/node/` e `livro/quarto/`. Uma linguagem nova entra como mais uma pasta, como `backend/go/`.
- **Incompatível:** o `--tipo` passa a ser `categoria/tecnologia`: `curso-dotnet` vira `backend/dotnet` e `livro-quarto` vira `livro/quarto`. Rótulos e tópicos seguem as mesmas pastas (`rotulos/backend/dotnet.tsv`, `topicos/livro/quarto.txt`); o `aplicar-rotulos.sh` recebe o conjunto no mesmo formato.
- O `--tipo` passa a ser opcional: sem ele, o repositório recebe só o modelo `comum`.
- O `changelog.yml` deste repositório passa a ser um workflow fino que chama o `modelo-changelog.yml`, como nos repositórios gerados.

### Removido

- **Incompatível:** o tipo `generico`, que era uma pasta vazia e dava o mesmo resultado que o `comum`. Use `criar-repositorio.sh` sem `--tipo`. Os rótulos de área dele (`área: código`, `área: ci`, `área: documentação`) passam para os comuns, em todo repositório.

## [1.15.0] · Workflows reutilizáveis - 2026-12-13

### Adicionado

- ADR008: os workflows dos repositórios chamam o repositório central pela tag `v1`, como os templates do Azure Pipelines, e o ADR lista o que o GitHub só aceita copiado.

### Alterado

- Repositório novo nasce com um `changelog.yml` fino, que só chama o `changelog.yml@v1` deste repositório. Uma correção no workflow passa a valer em todos os repositórios quando a tag `v1` é movida. Nos repositórios que já existem, basta trocar o arquivo pelo do modelo `comum`.

### Corrigido

- O build do livro (`livro-quarto.yml`) volta a entregar o EPUB junto com o PDF. Cada formato apagava o anterior, e o artefato e a release saíam só com o PDF. Agora o job falha se algum formato pedido não gerar o seu arquivo.

## [1.14.1] · Calibração do loop autônomo - 2026-12-12

### Alterado

- As instruções do loop autônomo pedem que cada volta rode todos os testes (`for t in testes/*/*.sh`) e as verificações do README antes do commit, e liste o resultado de cada uma no resumo.
- O teste do loop autônomo cobre a opção `--base`: a volta parte de `dev` e o PR é aberto contra `dev`. Foi a primeira tarefa feita pelo próprio loop.

## [1.14.0] · Protótipo, QA e loop autônomo - 2026-12-12

### Adicionado

- Skills `alinhamento-criar-prototipo` (variantes descartáveis para decidir), `github-planejar-qa` (portas sem volta e plano de QA no PR), `sessao-criar-passagem` (passagem de contexto para outra conversa) e `codigo-diagnosticar-erro` (reprodução que vira teste antes da correção).
- Comando `tarefas-executar`: o loop autônomo, que faz as tarefas `execução: autônoma` uma por volta num container Docker (só com o token do Claude), com limite de voltas e de tempo, modo com humano (`--uma-vez`) e entrega por PR em rascunho, nunca na `main`. A branch volta do container num git bundle e é conferida na máquina (ADR007).
- Rótulo `revisão: porta sem volta` e seção "Porta sem volta" no modelo de PR. Nos repositórios que já existem, rodar de novo `aplicar-rotulos.sh`.

### Alterado

- `github-criar-pr` chama a `github-planejar-qa` antes do merge; `github-mesclar-pr` confirma com o Daniel um PR com porta sem volta; o `revisor-de-codigo` aponta porta sem volta sem o rótulo.

## [1.13.1] · Nomes das skills - 2026-12-12

### Alterado

- As skills novas da 1.13.0 ganham o prefixo de área, como as demais: `entrevistar` vira `alinhamento-entrevistar-mudanca`, `glossario` vira `documentacao-manter-glossario`, `spec-para-tarefas` vira `github-criar-spec` e `retro` vira `github-fazer-retrospectiva`. O termo "retro" vira "retrospectiva" no glossário.

## [1.13.0] · Alinhamento e retro - 2026-12-12

### Adicionado

- `PADROES.md` e `documentacoes/glossario.md` no repositório central e em todo repositório novo: a régua de qualidade, as regras e os termos do projeto (ADR006).
- ADR006: alinhar antes de executar e aprender depois do merge, a partir do método "Skills for Real Engineers".
- Skills `entrevistar` (uma pergunta por vez, com a resposta recomendada, antes de qualquer plano), `glossario` (registra e confere termos), `spec-para-tarefas` (issue-mãe com a spec, tarefas verticais, sub-issues e bloqueios) e `retro` (cada correção da milestone vira regra, documento ou skill).
- Rótulos `execução: autônoma` e `execução: com humano` em todo repositório. Nos repositórios que já existem, rodar de novo `aplicar-rotulos.sh <dono/repositorio> <conjunto>` (já aplicado no repositório central).
- Agentes `implementador` (uma tarefa, testes antes, sem decisão fora da tarefa, sem commit) e `revisor-de-texto` (revisão de capítulos de livro).
- Comando `repositorios-listar`: os repositórios filhos, com o tópico `claude-code`, direto do GitHub.

### Alterado

- O `revisor-de-codigo` confere o diff contra o `PADROES.md`, o glossário e a tarefa da branch, e aponta escopo a mais e portas sem volta.
- O CLAUDE.md global manda ler o `PADROES.md` e o glossário do repositório antes de mudar algo.
- `github-mesclar-pr` sugere a skill `retro` ao fechar a milestone, e `github-criar-tarefa` passa as entregas maiores para a `spec-para-tarefas`. `github-criar-pr` fecha a issue-mãe junto com a última sub-issue.

## [1.12.0] · Visibilidade do Project - 2026-12-12

### Adicionado

- `projeto-criar --visibilidade publico|privado`: o Project de cada repositório novo nasce com a mesma visibilidade do repositório, que a skill `github-criar-repositorio` repassa.

### Alterado

- `configurar-conta.sh` cria e atualiza os campos de issue com visibilidade pública; com a restrita, o GitHub não deixa o Project ficar público. Os cinco campos da conta e o Project do repositório central já estão públicos.

### Corrigido

- `projeto-criar` tenta de novo, uma vez, adicionar um campo de issue ao Project quando o GitHub recusa na primeira tentativa.

## [1.11.0] · Licença AGPL-3.0 - 2026-12-12

### Alterado

- O repositório central troca a PolyForm Noncommercial pela AGPL-3.0, com o texto oficial, que o GitHub reconhece (ADR005). Quem distribuir ou oferecer como serviço um derivado tem que abrir o código.
- Repositório público de código nasce com a AGPL-3.0; livro (`livro-quarto`), mesmo público, e repositório privado ficam com "todos os direitos reservados".

### Removido

- As licenças PolyForm Noncommercial e CC BY-NC-SA da skill `github-criar-repositorio`, porque o GitHub não as reconhece.

## [1.10.0] · Licença não comercial - 2026-12-12

### Adicionado

- Licenças PolyForm Noncommercial 1.0.0 (`polyform-nc`, para código) e Creative Commons BY-NC-SA 4.0 (`cc-by-nc-sa`, para conteúdo) na skill `github-criar-repositorio` (ADR004).

### Alterado

- O repositório central troca a MIT pela PolyForm Noncommercial 1.0.0, que não permite uso comercial por terceiros. As versões v1.8.0 e v1.9.0 continuam MIT para quem já as obteve.
- Repositório público novo nasce com licença não comercial: PolyForm Noncommercial no código e CC BY-NC-SA 4.0 no modelo `livro-quarto`. A MIT só com `--licenca mit`.

## [1.9.0] · Visibilidade na criação - 2026-12-12

### Adicionado

- Parâmetro obrigatório `--visibilidade publico|privado` na skill `github-criar-repositorio`, que pergunta a visibilidade quando o pedido não diz. Repositório público nasce com a `main` protegida pelo ruleset "Proteção da main" (0 aprovações), o relato privado de vulnerabilidades ligado e a licença MIT. Repositório privado fica com a guarda local por hooks e a licença "todos os direitos reservados". `--licenca` troca a licença padrão.

### Removido

- A opção `--publico`, substituída por `--visibilidade publico`.

## [1.8.0] · Repositório público - 2026-12-12

### Alterado

- O repositório central passa a usar a licença MIT, no LICENSE e no plugin, para poder ficar público (ADR003). O histórico foi auditado atrás de segredos e dados pessoais. O repositório fica público, e a `main` passa a ser protegida pelo ruleset "Proteção da main" do GitHub.

## [1.7.3] · Dependency graph - 2026-12-12

### Alterado

- Os repositórios novos nascem com o Dependency graph ligado. Pela API ele só liga junto com os alertas do Dependabot, que também ficam ligados.

## [1.7.2] · Repositórios sem discussões - 2026-12-12

### Alterado

- Os repositórios novos nascem com o GitHub Discussions desligado, porque as categorias de discussão não podem ser configuradas pela API.

## [1.7.1] · Leitura do core.hooksPath - 2026-12-12

### Corrigido

- A guarda da main deixa ler o `core.hooksPath` (`git config core.hooksPath`, `--get`, `--list`, `git config get`) e só bloqueia o que muda ou apaga o valor.

## [1.7.0] · Organização das pastas - 2026-12-12

### Alterado

- Na raiz ficam só `codigos-fontes/`, `documentacoes/` e `testes/`: o plugin, o CLAUDE.md global, a configuração da conta e o `instalar.sh` foram para `codigos-fontes/`. Depois do `git pull`, rode `sh codigos-fontes/instalar.sh` de novo para refazer o link do `~/.claude/CLAUDE.md`.
- Os repositórios novos seguem a mesma organização: o curso .NET usa `codigos-fontes/` no lugar de `developments/`, e o livro tem o projeto Quarto em `codigos-fontes/`.

### Adicionado

- Testes separados em `testes/unitarios/`, `testes/integracoes/` (criação de repositório simulada, com conferência do resultado) e `testes/arquiteturas/` (regras de organização do repositório).
- Entrada `pasta` no workflow reutilizável `livro-quarto.yml` (padrão: raiz, como antes).
- ADR002, sobre a organização das pastas.

## [1.6.1] · Patrocínio pela API - 2026-12-12

### Corrigido

- A skill `github-criar-repositorio` liga a opção "Sponsorships" pela API (GraphQL `updateRepository` com `hasSponsorshipsEnabled`), sem passo manual nas configurações.

## [1.6.0] · Patrocínio - 2026-12-12

### Adicionado

- `.github/FUNDING.yml` com o GitHub Sponsors do Daniel neste repositório e em todo repositório novo; o botão "Sponsor" aparece depois de ativar "Sponsorships" nas configurações do repositório.

## [1.5.0] · Documentação junto com as mudanças - 2026-12-12

### Adicionado

- Regra de documentação junto com a mudança nas skills `git-criar-commit`, `github-criar-pr` e `github-mesclar-pr` e no agente `revisor-de-codigo`: cada PR atualiza o CHANGELOG e os documentos afetados.
- Comando `changelog-versao` (`--checar`, `--fechar`, `--notas`): no último PR da milestone, "Não lançado" vira a seção da versão, que serve de notas do release.
- Workflow `changelog` neste repositório e nos repositórios novos: recusa PR sem mudança no CHANGELOG, salvo com o rótulo `sem changelog`, que entra nos rótulos padrão.

### Corrigido

- Data que faltava na versão 1.4.0 deste histórico.

## [1.4.0] · Arquivos de comunidade - 2026-12-12

### Adicionado

- Todo repositório novo nasce com LICENSE, CONTRIBUTING, CODE_OF_CONDUCT, SECURITY, SUPPORT, GOVERNANCE, MAINTAINERS, ROADMAP, CHANGELOG, `documentacoes/registros-de-decisao-de-arquitetura` (índice e modelo), modelos de issue (funcionalidade, erro, tarefa) e de PR, `.editorconfig` e `.gitattributes`.
- Opção `--licenca reservados|mit` na skill `github-criar-repositorio`; o padrão é "todos os direitos reservados".
- `.gitignore` mais completo (editores, segredos como `.env` e chaves, temporários; no livro, saídas do LaTeX e dos exemplos de código).
- Os mesmos arquivos no repositório central, que passa a ter `.gitignore`.

## [1.3.2] · Guarda da main mais precisa - 2026-12-12

### Corrigido

- A guarda da main só analisa as chamadas reais de `git` e `gh`, e não bloqueia mais texto de PR, mensagens de commit ou filtros por branch.

## [1.3.1] · Workflows reutilizáveis - 2026-12-12

### Corrigido

- YAML inválido nos modelos `ci-dotnet.yml` e `ci-node.yml`, que fazia o GitHub registrar uma falha a cada push.

### Alterado

- Os modelos se chamam "modelo reutilizável: ..." e só o "ci do repositório central" roda aqui; o actionlint entrou no CI.

## [1.3.0] · Checklists no merge - 2026-12-11

### Adicionado

- Antes do merge, a skill `github-mesclar-pr` marca os checklists da tarefa e do PR.

## [1.2.0] · Descrição dos hooks - 2026-12-11

### Adicionado

- Nome e mensagem de status em português para cada hook do plugin.

### Alterado

- A proteção do `core.hooksPath` vale só para `git config` e `git -c`.

## [1.1.0] · Identidade do plugin - 2026-12-11

### Adicionado

- Nome de exibição, descrição detalhada e autor do plugin e do marketplace.

## [1.0.0] · Estrutura inicial - 2026-12-11

### Adicionado

- Marketplace `danieldantasdev` com o plugin `base`: skills de tarefa, branch, commit, PR, merge e repositório, agente revisor, hooks e comandos de GitHub Project.
- CLAUDE.md global, workflows reutilizáveis do GitHub Actions e proteção local da `main`.
