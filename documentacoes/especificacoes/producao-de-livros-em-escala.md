# Produção de livros em escala

- **Issue-mãe:** [#237](https://github.com/danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024/issues/237)
- **Situação:** em vigor
- **Descreve:** `documentacoes/livros/`, `codigos-fontes/plugins/base/skills/sessao-organizar-saga/`, `codigos-fontes/plugins/base/skills/livro-planejar-volume/`, `codigos-fontes/plugins/base/skills/livro-escrever-matematica/`, `codigos-fontes/plugins/base/agents/pesquisador-de-fontes.md`, `codigos-fontes/plugins/base/agents/verificador-de-fatos.md`, `codigos-fontes/plugins/base/agents/verificador-de-matematica.md`, `codigos-fontes/plugins/base/agents/revisor-do-livro-inteiro.md`, `codigos-fontes/plugins/base/modelos/livro/quarto/`, `codigos-fontes/testes-de-livro/modelo-da-capa.svg`

O desenho está no diagrama [produção de livros por dentro](../diagramas/conteineres/producao-de-livros.md), e a decisão, no [ADR014](../registros-de-decisao-de-arquitetura/ADR014-producao-de-livros-por-saga.md).

## Problema
Planejar, pesquisar, escrever e conferir um livro depende hoje de decisões guardadas em conversas. Com vários livros em sequência, cada sessão nova recomeça do zero e o erro de fato se multiplica.

## Solução
O plugin `base` passa a trazer o caminho de um livro, do tema ao EPUB: spec do livro aprovada pelo autor, fontes levantadas antes da escrita, uma tarefa por capítulo e tarefas próprias para as páginas iniciais, a capa, os apêndices, a leitura final, o rascunho na KDP e a publicação, verificação de fatos em contexto limpo e sessões organizadas por coleção, por saga e por volume.

## Histórias de uso
1. Como autor, quero aprovar a spec do livro antes de qualquer capítulo.
2. Como autor, quero saber o que cada fonte sustenta e o que ninguém leu.
3. Como autor, quero uma conferência de fatos feita por quem não escreveu o texto.
4. Como autor, quero uma sessão por coleção que coordene as das sagas, e uma por saga que coordene as dos volumes.
5. Como autor, quero que a matemática siga sempre o mesmo roteiro e que alguém refaça as contas e as demonstrações; e que quem não domina a parte formal acompanhe o livro pelas imagens e pelos exemplos.
6. Como autor, quero que alguém leia o livro inteiro antes de mim e aponte contradição e repetição.
7. Como autor, quero que o livro novo nasça com as regras que os anteriores aprenderam.
8. Como autor, quero que as regras fiquem versionadas, e não na memória de uma conversa.
9. Como autor, quero as sagas reunidas em coleções e a ordem dos volumes conferida antes de começar a escrever uma coleção.

## Decisões
- Skills: `sessao-organizar-saga`, `livro-planejar-volume` e `livro-escrever-matematica`.
- Agentes: `pesquisador-de-fontes` (`opus`, esforço `high`), `verificador-de-fatos` (`fable`, esforço `high`), `verificador-de-matematica` (`fable`, esforço `high`) e `revisor-do-livro-inteiro` (`fable`, esforço `high`), separados.
- O `pesquisador-de-fontes` copia o trecho que prova cada fato e o confere no texto da página, porque a ferramenta de leitura da internet passa a página por outro modelo de linguagem. A fonte sai como lida, lida em parte ou "não li", o trecho que não deu para conferir sai marcado, e a afirmação sem fonte ou contrariada sai em lista à parte. A ressalva do autor não sai do trecho nem do fato, e o achado ou a sugestão que muda fato, autoria ou alcance só entra no texto depois de procurar o nome e o assunto na fonte inteira, ou no que dela abre; a redação sugerida que afirma um fato diz o que foi olhado.
- O achado da segunda leitura dos agentes de revisão é corrigido pela sessão e contado no pedido do PR; só o que bloqueia o PR e o que a fonte ou a conta não resolve para e vai ao autor.
- O `verificador-de-fatos` abre de novo as fontes citadas, sem confiar no relatório da pesquisa, e só marca "confere" com o trecho visto. "Não confere" é a fonte dizer outra coisa ou não dizer aquilo, ou o capítulo contradizer a si mesmo; "falta fonte", a afirmação sem citação que a cubra; "não conferido", a fonte que não abriu, a que só foi lida em parte e o trecho que não apareceu na página, que ficam com o autor. O valor deduzido confere quando os dados e a conta conferem.
- O `verificador-de-matematica` parte dos dados e refaz: a conta por programa, com valor exato, a demonstração passo a passo e o exercício antes de abrir o gabarito. "Não confere" pede a conta certa, o contraexemplo ou o motivo; "não conferido" é o que ele não conseguiu refazer nem derrubar. A demonstração e o enunciado têm marcas separadas: um passo que não decorre não torna o enunciado falso, e o passo verdadeiro a que falta um motivo sai como "falta o motivo". O erro que o texto mostra como erro confere. A figura e o "Em outras palavras" não podem afirmar mais do que a parte formal.
- O `revisor-do-livro-inteiro` lê todos os arquivos na ordem de leitura e grava uma ficha por arquivo (fatos, termos, promessas, histórias e posições) antes de abrir o seguinte, porque o livro é grande demais para comparar de memória. Só compara depois da última ficha, e abre de novo os dois trechos antes de apontar. Na contradição, não escolhe o lado. O relatório traz todas as promessas, com onde foram cumpridas, e o que não foi lido. O achado que impede a publicação ou deveria ser corrigido vira tarefa e PR próprios, que bloqueiam a leitura final, salvo o que o autor decidir manter. Depois ele roda mais uma vez, só sobre o que mudou, e o que ainda sobrar é decisão do autor. Na mesma tarefa, e antes de gerar as peças do livro impresso, o autor olha o EPUB na tela do Kindle Previewer.
- A `livro-planejar-volume` pergunta na ordem em que uma resposta limita a seguinte e grava cada resposta no arquivo na hora. O `pesquisador-de-fontes` roda uma vez por capítulo, com a lista já fixada, e o que ele não prova volta ao autor. Nada é criado no GitHub antes da aprovação, que fica registrada com a data no arquivo; a sessão da saga recebe a spec antes do merge, para conferir as fronteiras. Como a entrevista dura muitos turnos, quem garante o modelo de linguagem é a sessão do volume, em Opus com esforço alto.
- O livro novo traz o modelo de especificação em `documentacoes/especificacoes/especificacao-do-livro.md`, com o nível de matemática e, em cada capítulo, o que ganha imagem.
- O livro novo traz também o sumário das milestones, já com a divisão padrão das entregas (capa e páginas iniciais, uma milestone por parte, ou uma só de capítulos no livro curto, apêndices, leitura final, rascunho na KDP e publicação em produção), o plano das figuras, que detalha cada imagem antes do desenho, e o plano de lançamento.
- A issue-mãe do livro fica na milestone da leitura final e fecha com ela. As tarefas do rascunho na KDP e da publicação nascem com as outras, em milestone própria e fora da issue-mãe, para a loja não segurar a vaga do próximo volume. Enviar os arquivos e publicar são atos do autor.
- O livro novo traz a página da coleção, que a `livro-planejar-volume` preenche a partir da lista, com o número da coleção e o da saga iguais aos da capa. O título de cada parte é "Parte I · Nome", e a regra 3 dos livros reprova a parte sem o número ou fora da ordem; os limites estão no cabeçalho do script. Traz também o "Sobre o autor" já escrito, só com a saga por preencher; os agradecimentos, com a parte fixa escrita; e o prefácio em roteiro. O CI avisa do que falta preencher nessas páginas e, sem reprovar, do "Sobre o autor" que ficou diferente do modelo de repositório, fora a frase da saga. A capa de todo volume tem o mesmo desenho, descrito na seção "Capa" da lista, com a cor da coleção e um desenho próprio de cada livro, que a sessão dele faz e o autor aprova. A contracapa fecha o EPUB e o PDF, e as peças do livro impresso saem dos mesmos dados. A capa sai na estrutura inicial, em tarefa própria, e a leitura final só a refaz se um dado dela mudou ou se o número do volume foi confirmado e ainda não está nela. As cinco peças do livro impresso saem na leitura final, quando o número de páginas é conhecido. O livro novo já traz o que as gera: o script, os modelos, a fonte e os dados por preencher. O número do volume só aparece na página, na capa e na KDP depois do sim do autor para aquele livro.
- As figuras, os títulos, os links e as tabelas do livro usam os cinco tons da coleção dele, que ficam na seção "Tons da coleção" da lista, com o contraste conferido. O livro nasce com os da coleção 4, e a `livro-planejar-volume` os troca pelos da coleção certa; em livro fora das sagas, a tarefa da capa os escolhe com ela.
- As tarefas do livro são `execução: com humano`, para não irem ao `implementador`, que não conhece a conversa do volume.
- A matemática tem três partes: o formato e as regras no modelo de livro, o roteiro de escrita na skill e a conferência no agente. A fórmula sai como texto, e todo conceito se escreve em duas leituras (ADR016). O roteiro tem oito passos, da pergunta ao exercício com resolução, e diz que figura serve a cada caso e quando ela engana.
- O modelo de linguagem definido numa skill só vale quando o usuário a chama pelo nome; quando o próprio Claude a chama, muda só o esforço de raciocínio. Os dois duram um turno: no seguinte, voltam os da sessão (documentação do Claude Code e teste na versão 2.1.352, dezembro de 2026). Por isso, quem garante o modelo de linguagem é a sugestão da tarefa, que a `git-criar-branch` aplica.
- A lista tem três níveis: coleção › saga › volume. O plano aprovado em 27/12/2026 tem 19 coleções, e a escrita segue a ordem delas. O volume pode entrar com o marco "a conferir", mas nenhum se abre numa coleção que ainda tem um assim: a sessão da coleção não abre a da saga, salvo a que já tem volume aberto, escrito ou publicado, a da saga para antes de escolher, e o `conferir-sagas.sh` acusa. A conferência dos anos é uma tarefa por coleção, e nela a página ligada a cada marco tem de trazer o acontecimento e a data. "Sem fonte" é o ano procurado e não confirmado, e não impede.
- A lista das sagas, com as coleções, o marco de cada volume, as fronteiras, os assuntos sem volume próprio e os termos comuns, fica em `documentacoes/livros/` do repositório central, com uma pasta por coleção e um arquivo por saga, e no máximo 2 volumes ficam abertos ao mesmo tempo.
- As sessões têm os mesmos três níveis da lista. A da coleção cuida dos anos, da ordem das sagas, dos termos, dos assuntos sem volume próprio e das fronteiras entre sagas; a da saga, dos volumes dela; a do volume escreve. O andamento sobe um nível por vez, e a coleção de uma saga só tem as mesmas sessões das outras. No aplicativo, a do volume fica aninhada na da saga, a da saga na da coleção, e a da coleção na `livros-central`, que recebe os pedidos sobre os livros: cada uma é aberta pela do nível de cima, com o pedido do autor escrito nela.
- Na máquina do autor, as pastas dos livros têm a mesma divisão: uma por coleção, com uma por saga dentro dela e os repositórios dos volumes na da saga. A sessão da coleção e a da saga pedem acesso à pasta do nível delas.
- As regras gerais dos livros do C# e do .NET vão para o modelo de livro.
- O autor aprova em dois pontos: a spec do livro e a versão final.
- A arquitetura é desenhada e aprovada antes da implementação.

## Testes
Cada peça nova tem as conferências de arquitetura do repositório; o primeiro livro feito por este caminho é o teste de uso, e o que falhar vira tarefa.

## Fora do escopo
Escrever os livros e criar os repositórios dos volumes.

## Perguntas abertas
Nenhuma.
