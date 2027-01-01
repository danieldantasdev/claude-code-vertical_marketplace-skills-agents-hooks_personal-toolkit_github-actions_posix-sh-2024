---
name: github-criar-spec
description: Transforma uma conversa já decidida (em geral, depois da skill alinhamento-entrevistar-mudanca) numa spec, gravada em documentacoes/especificacoes/ e acompanhada por uma issue-mãe, e a corta em tarefas verticais, cada uma marcada como autônoma ou com humano e ligada às que a bloqueiam. Use quando uma mudança for grande demais para uma tarefa ou quando o usuário pedir uma spec ou para quebrar o trabalho em tarefas.
---

# Spec e tarefas verticais

A spec descreve o destino, não o caminho: como tudo fica quando a mudança termina. Ela é um arquivo do repositório, que qualquer conversa futura pode ler sem precisar da conversa de hoje e que muda junto com o comportamento que descreve (ADR015 do repositório central). A issue-mãe aponta para o arquivo e acompanha o andamento. As tarefas saem da spec em fatias verticais pequenas, para que cada uma caiba numa conversa nova.

## 1. Escrever a spec

Sem entrevistar de novo: usar o que já foi decidido. Se faltar decisão, voltar para a skill `alinhamento-entrevistar-mudanca`. O arquivo é `documentacoes/especificacoes/{resumo}.md` (minúsculas, sem acento, com hífen; a pasta nasce com a primeira spec). Se já houver uma spec do mesmo assunto, atualizar a que existe: a issue-mãe do cabeçalho passa a ser a nova, e a "Situação" volta a `em andamento`. Cabeçalho:

```markdown
# Título da mudança

- **Issue-mãe:** [#N](https://github.com/dono/repositorio/issues/N)
- **Situação:** em andamento
- **Descreve:** `caminho/um/`, `caminho/dois.sh`
```

"Descreve" traz os caminhos do repositório que a spec explica, inclusive os que ainda vão nascer, só o caminho entre crases, separados por vírgula: é por essa linha que um PR futuro descobre que precisa atualizá-la. Seções, nesta ordem:

- `## Problema`: o que dói e para quem.
- `## Solução`: o estado final, em poucas frases.
- `## Histórias de uso`: numeradas, uma por comportamento ("Como ..., quero ... para ...").
- `## Decisões`: módulos, formatos, nomes (do glossário) e o que foi descartado.
- `## Testes`: como cada comportamento é provado.
- `## Fora do escopo`
- `## Perguntas abertas`: a que for respondida sai daqui e vira decisão.
- `## Portas sem volta`: o que um revert não desfaz, se houver.

Conferir cada nome que a spec cria ou usa contra o `documentacoes/glossario.md`. O termo que não está lá passa pela skill `documentacao-manter-glossario` agora, antes de existir tarefa que o repita, e a linha nova vai no PR da spec.

Mostrar a spec ao usuário e esperar a aprovação antes de criar qualquer coisa no GitHub. Repositório público: conferir com ele se algo da spec não pode ficar visível.

## 2. Gravar a spec e criar a issue-mãe

1. **Issue-mãe**, pela skill `github-criar-tarefa` em tudo (responsável, tipo de issue, campos, milestone, Status; o modelo sugerido e o esforço de raciocínio são os de cortar a spec em tarefas), com o título na mesma regra das tarefas, por exemplo `feature: exporta o livro em EPUB`. O corpo não repete a spec:
   - `## Objetivo`: uma frase e o link do arquivo na branch padrão (`https://github.com/dono/repositorio/blob/main/documentacoes/especificacoes/{resumo}.md`), que abre depois do merge;
   - `## O que fazer`: preenchida em "Criar as tarefas", com um `- [ ] #N` por tarefa;
   - `## Critério de pronto`: todas as sub-issues fechadas e o critério de pronto da solução.
2. **Arquivo**, com o número da issue-mãe no cabeçalho, numa branch `docs/spec-{resumo}/{issue-mãe}` criada **sem ligar** à issue (skill `git-criar-branch`, "PR que só faz parte da tarefa"): ligada, ela fecharia a issue-mãe no merge.
3. **PR só com a spec** (e as linhas novas do glossário, se houver), pelas skills `git-criar-commit` e `github-criar-pr`, com `Refs #N` no lugar de `Closes #N` e o rótulo `sem changelog`. A issue-mãe fica em "Em andamento", e não em "Em revisão" nem em "Concluído".
4. **Esperar o merge**, que só o usuário pede. As tarefas nascem depois dele, para que quem as pegar, inclusive o loop autônomo, encontre a spec na branch padrão.

## 3. Propor as tarefas

Cada tarefa é uma **tarefa vertical**: um comportamento atravessando todas as camadas, que dá para demonstrar sozinho. Nunca cortar por camada ("primeiro o esquema, depois a API, depois a tela"). A primeira tarefa é a mais fina que passa por tudo, e o trabalho arriscado (arquitetura, integração, o que ninguém sabe ainda) vem antes do acabamento.

Para cada tarefa, propor:

| Item | Conteúdo |
| --- | --- |
| Título | `{tipo}: resumo no presente, 3ª pessoa` |
| Execução | `execução: autônoma` (um agente termina sem perguntar) ou `execução: com humano` (precisa de decisão ou conferência no meio) |
| Modelo sugerido e esforço de raciocínio | Os dois valores e o motivo em uma frase, pela tabela de "Modelo sugerido e esforço de raciocínio" da skill `github-criar-tarefa` |
| Corpo | Objetivo; histórias da spec que cobre; decisões já tomadas; fora do escopo; "O que fazer" em `- [ ]`; critério de pronto com o teste que prova; bloqueada por |

Mostrar a lista inteira ao usuário, com a ordem e os bloqueios, e esperar a confirmação.

## 4. Criar as tarefas

Na ordem das dependências, para que cada bloqueio já exista. Os comandos usam o repositório e os números assim:

```sh
repo=$(gh repo view --json nameWithOwner --jq .nameWithOwner)
mae=<número da issue-mãe>; numero=<número da tarefa>; bloqueadora=<número da tarefa que a bloqueia>
```

1. Criar cada tarefa pela skill `github-criar-tarefa`, com o rótulo de execução, o modelo sugerido e o esforço de raciocínio confirmados na lista (no campo e no descritivo), a mesma milestone da spec e Status "A fazer".
2. Ligar à issue-mãe como sub-issue:
   ```sh
   id=$(gh api "repos/$repo/issues/$numero" --jq .id)
   gh api -X POST "repos/$repo/issues/$mae/sub_issues" -F sub_issue_id="$id" >/dev/null
   ```
3. Registrar cada bloqueio ("bloqueada por"):
   ```sh
   id_bloqueadora=$(gh api "repos/$repo/issues/$bloqueadora" --jq .id)
   gh api -X POST "repos/$repo/issues/$numero/dependencies/blocked_by" -F issue_id="$id_bloqueadora" >/dev/null
   ```

4. Pôr na seção `## O que fazer` da issue-mãe um `- [ ] #N` por tarefa. Partir do corpo que está no GitHub, e não do rascunho, que não tem a linha do modelo sugerido: baixar com `gh api "repos/$repo/issues/$mae" --jq .body`, mudar só a seção e devolver com `gh issue edit "$mae" --body-file ...`.

Devolver a lista com número, título, execução, modelo sugerido, esforço de raciocínio e bloqueios. As tarefas sem bloqueio são as que podem começar já.

## Num livro

A spec de um volume é o arquivo `documentacoes/especificacoes/especificacao-do-livro.md`, que nasce em branco com o livro. Ela chega aqui **já preenchida e aprovada** pelo autor (o cabeçalho traz "Aprovada pelo autor em" com a data, e não "(preencher a data)"): não escrever outra, não mudar o formato e não pedir a aprovação de novo. Sem a aprovação, parar e pedi-la antes de criar qualquer coisa no GitHub.

1. **Issue-mãe e PR com o arquivo,** como em "Gravar a spec e criar a issue-mãe", com o número da issue-mãe no cabeçalho dele. O título é `docs: escreve o livro {título}`, do tipo de issue Documentação, e a branch é `docs/spec-do-livro/{issue-mãe}`. A issue-mãe fica na milestone da leitura final, a do `documentacoes/sumario.md` em que ela fecha, e não na última, que é a da publicação. Com o sumário ainda por preencher (sobrou `(preencher`), parar e preenchê-lo com o autor; as milestones dele que faltam no GitHub, todas, são criadas como na skill `github-criar-tarefa`, e a que já existe fica com a descrição e a data do sumário.
   - O PR não leva só a spec: leva também o item no `CHANGELOG.md` (e por isso não o rótulo `sem changelog`), o sumário, o que o planejamento mudou no livro (o título, os tons da coleção e a página da coleção, preenchida ou apagada) e o que a linha `status` da seção "Conferências de texto" do `PADROES.md` do livro pede junto (a conferência ligada, a tabela de versões no `README.md` e o "Agora" do `ROADMAP.md` na primeira milestone do sumário que ainda está aberta, que é a "em andamento" da tabela).
2. **A tarefa das páginas iniciais,** `docs: escreve as páginas iniciais do livro`, na primeira milestone do sumário, com `execução: com humano`, ligada à issue-mãe. O "O que fazer" traz:
   - perguntar ao autor o que só ele sabe: por que escreveu o livro e a quem agradece;
   - a primeira versão do prefácio (`codigos-fontes/index.qmd`), só com o que a especificação já garante, os agradecimentos, menos o que cita capítulo, e a conferência da página da coleção, se houver, e do "Sobre o autor";
   - "Antes do PR, a `github-criar-pr` roda o `verificador-de-fatos` e o `revisor-de-texto`, nesta ordem".

   Se a tarefa de configuração inicial já entregou essas páginas, esta não é criada. A lista mostrada ao usuário diz qual dos dois casos é.
3. **A tarefa da capa,** `feature: cria a capa do livro`, na primeira milestone do sumário, com `execução: com humano`, ligada à issue-mãe. O "O que fazer" traz:
   - trocar o N da pasta `codigos-fontes/capa/volume-N/` pelo número do volume na lista das sagas, mesmo sem confirmação, ou por 1 em livro fora delas;
   - fazer o desenho da capa (`desenho.svg`, nessa pasta), em volume de saga como na seção "Capa" do `documentacoes/livros/README.md` do repositório central e, em livro fora das sagas, com o desenho e as cores que o autor aprovar, tirando dos três modelos da pasta da capa toda linha com `colecao` ou `saga`, inclusive no estilo. O fio do alto fica, e os dados da coleção e da saga ficam vazios no `dados.env`;
   - em livro fora das sagas, trocar também os cinco tons do livro por tons da cor da capa, aprovados pelo autor junto com ela e com o contraste da seção "Tons da coleção" daquele `README.md`, na tabela "Tons do livro" do `PADROES.md`, no `codigos-fontes/_quarto.yml`, no `codigos-fontes/templates/epub.css` e nas figuras já feitas. O livro de saga já os recebeu no planejamento;
   - preencher o `dados.env` dessa pasta com o título e o subtítulo da especificação, a cor e o texto da contracapa, que só afirma o que a especificação garante. O `VOLUME` fica com um espaço até o autor confirmar o número, e o `PAGINAS`, até a leitura final;
   - gerar a capa digital (`capa.jpg`) e a contracapa digital (`contracapa.jpg`) com `sh codigos-fontes/capa/gerar-capa.sh volume-N`, no macOS, e mostrar as duas ao autor, também em miniatura: a capa só vale com a aprovação dele;
   - não gerar aqui as cinco peças do livro impresso: elas esperam o número de páginas e saem na tarefa de leitura final;
   - trocar no `codigos-fontes/_quarto.yml` os caminhos da capa e da contracapa e a cor da capa do PDF e descomentar a entrada `capa-do-epub` no `livro.yml` e no `publicar.yml`, com o caminho dela;
   - abrir com o autor a capa em miniatura, o PDF, o EPUB que vai à KDP e o EPUB com a capa dentro, conferindo em cada um a primeira e a última página.

   Se a tarefa de configuração inicial já entregou a capa, esta não é criada. A lista mostrada ao usuário diz qual dos dois casos é.
4. **Uma tarefa por capítulo,** na ordem de leitura, na milestone do `documentacoes/sumario.md` que o entrega, todas com `execução: com humano`, ligadas à issue-mãe. O corpo de cada uma traz:
   - o objetivo, as fontes e o exemplo ou figura do capítulo, como estão na especificação;
   - em capítulo com matemática, "Escrever a matemática com a skill `livro-escrever-matematica`";
   - "Antes do PR, a `github-criar-pr` roda o `verificador-de-fatos`, o `verificador-de-matematica` (se o capítulo tem matemática ou frase que diz o que vale para todos os casos de um objeto matemático, como todo número, toda lista, toda base ou todo sistema) e o `revisor-de-texto`, nesta ordem";
   - o critério de pronto: os objetivos do capítulo cumpridos e as verificações que se aplicam sem achado aberto. A spec do livro não tem histórias de uso: no lugar delas, o corpo traz o que de "O que o leitor aprende" o capítulo cobre.
5. **A tarefa dos apêndices e do prefácio final,** `docs: escreve os apêndices e a versão final do prefácio`, na milestone dos apêndices, com `execução: com humano`, ligada à issue-mãe e bloqueada por todas as de capítulo e pela das páginas iniciais, se ela existir. O "O que fazer" traz:
   - a linha do tempo (`codigos-fontes/apendices/a-linha-do-tempo.qmd`), o glossário para o leitor (`c-glossario.qmd`), a lista de fontes (`d-fontes.qmd`) e os outros apêndices que a especificação pedir, todos no `codigos-fontes/_quarto.yml`;
   - a versão final do prefácio, só com o que está nos capítulos, e o que faltava nos agradecimentos;
   - ligar no `livro.yml` as conferências `glossario` e `apendices`, como na seção "Conferências de texto" do `PADROES.md` do livro;
   - "Antes do PR, a `github-criar-pr` roda o `verificador-de-fatos`, o `verificador-de-matematica` (se houver matemática ou frase que diz o que vale para todos os casos de um objeto matemático, como todo número, toda lista, toda base ou todo sistema) e o `revisor-de-texto`, nesta ordem".
6. **A tarefa de leitura final,** `docs: faz a leitura final do livro`, a última da milestone da leitura final, ligada à issue-mãe e bloqueada por todas as outras sub-issues, com `execução: com humano`. Ela é a última sub-issue, e o PR dela fecha a issue-mãe. O "O que fazer" traz, nesta ordem:
   - rodar o agente `revisor-do-livro-inteiro` na branch padrão atualizada, com todos os capítulos e os apêndices mesclados e antes de criar a branch desta tarefa, sem lhe contar o que se espera que ache. Relatório que diz que o livro não coube: rodar outra vez com a pasta das fichas que ele devolveu, até a leitura ficar completa, antes de levar os achados ao autor; isso ainda é a primeira leitura;
   - mostrar os achados ao autor e criar tarefa e PR próprios para o que "impede a publicação" ou "deveria corrigir", juntando os do mesmo assunto, na mesma milestone, com `execução: com humano`, como sub-issues que bloqueiam esta e entram no "O que fazer" da issue-mãe; o que ele decidir não corrigir fica num comentário aqui, com o motivo;
   - com esses PRs mesclados, rodar o agente de novo, com o commit que ele leu, a pasta das fichas, a lista dos achados e o que o autor decidiu não corrigir, só sobre o que mudou. Se ainda sobrar achado desses dois tipos, o autor decide; não rodar uma terceira vez sem ele pedir;
   - conferir o índice do EPUB e do PDF contra os capítulos;
   - conferir se a capa traz o título, o subtítulo, a coleção e a saga finais e, se algum mudou ou se o número do volume foi confirmado e ainda não está nela, gerá-la de novo com a mesma arte, no PR desta tarefa, e mostrá-la ao autor; em livro que chegou aqui sem capa, criar a tarefa dela como em "A tarefa da capa", na mesma milestone, como sub-issue que bloqueia esta e entra no "O que fazer" da issue-mãe;
   - o autor olhar na tela do Kindle Previewer o EPUB que vai à KDP, gerado depois das correções: os apêndices, os capítulos com sinais ou tabelas, o índice, a contracapa e o modo escuro. A conversão pela linha de comando não vale no lugar dele. O problema que ele achar é corrigido no PR desta tarefa, e ele olha outra vez só o que mudou, até dizer que está certo. Se a leitura dele, que vem depois, mudar um desses pontos, ele olha de novo só esse;
   - com o texto fechado e a capa conferida, pôr no `PAGINAS` do `dados.env` o número de páginas do PDF, menos a da capa e a da contracapa, rodar o `gerar-capa.sh` e mostrar ao autor as cinco peças do livro impresso: a frente (`impressa-frente.jpg`), a lombada (`impressa-lombada.jpg`), a contracapa impressa (`impressa-contracapa.jpg`), a capa aberta (`impressa-aberta.pdf`) e a capa aberta com as linhas (`impressa-aberta-linhas.jpg`). Se o número de páginas mudar depois, inclusive pela leitura do autor, gerar as cinco de novo e mostrá-las outra vez;
   - a leitura do autor, do livro completo, e o fechamento da versão no PR desta tarefa.
7. **A tarefa do rascunho na KDP,** `docs: prepara o rascunho do livro na KDP`, na milestone do rascunho, com `execução: com humano`, fora da issue-mãe e bloqueada pela de leitura final, porque usa o texto e a capa finais. O "O que fazer" traz:
   - conferir na fonte, pelos links do `documentacoes/publicacao-kdp.md` e do `documentacoes/plano-de-lancamento.md`, as regras atuais da KDP: capa, título e subtítulo, palavras-chave, categorias, preço, DRM, KDP Select e declaração de IA;
   - em livro de saga com o número do volume ainda por confirmar, pedir ao autor o sim para ele e, com o sim, pô-lo nos lugares que o plano de lançamento diz; sem o sim, o número fica de fora;
   - conferir se o número de páginas do PDF final ainda é o do `PAGINAS` do `dados.env`; se ele ou a capa mudou, acertar o `PAGINAS`, gerar de novo as cinco peças do livro impresso e mostrá-las ao autor;
   - preencher com o autor o `documentacoes/publicacao-kdp.md`, uma decisão por pergunta, sem nada do que ele manda não escrever, e os campos do plano de lançamento ainda em aberto;
   - conferir em "Antes de enviar o livro", no plano de lançamento, o que as tarefas anteriores entregaram, sem repetir a leitura final;
   - o autor, e só ele, envia no painel o EPUB sem a capa dentro e a capa, gerados na branch desta tarefa depois dos itens acima, confere a prévia e salva como rascunho.
8. **A tarefa da publicação,** `docs: publica o livro na KDP`, na milestone da publicação, com `execução: com humano`, fora da issue-mãe e bloqueada pela do rascunho na KDP. O "O que fazer" traz:
   - com o repositório público e a decisão de entrar no KDP Select, conferir a regra de exclusividade na página do KDP Select que o plano de lançamento traz e, antes do envio, perguntar ao autor se o repositório volta a privado ou se os EPUBs e o PDF saem de todas as releases, inclusive da que o PR desta tarefa gera;
   - o autor, e só ele, envia o livro para revisão no painel;
   - seguir "No dia da publicação", "Divulgação" e "Página do autor e avisos aos leitores" do `documentacoes/plano-de-lancamento.md`; "Depois do lançamento" não segura esta tarefa, e o que ele achar vira tarefa própria;
   - quando o autor disser que o livro está à venda, avisar a sessão da saga, em livro de saga, para a situação passar a "Publicado".

As duas tarefas da KDP nascem com as outras, mas não são sub-issues nem entram no "O que fazer" da issue-mãe: ela é a de escrever o livro e fecha na leitura final, sem esperar a loja (ADR014 do repositório central).

**A tarefa de configuração inicial,** se ainda estiver aberta, deixa de pedir o que outra tarefa entrega: a página da coleção, os agradecimentos, o "Sobre o autor" e o prefácio, para a das páginas iniciais; o primeiro capítulo, com a troca do exemplo que vem no modelo de repositório e as fontes dele no `referencias.bib`, para a dele; o plano das figuras, para a de cada capítulo; a conferência `citacoes`, para a que traz a primeira fonte; as conferências `glossario` e `apendices`, para a dos apêndices; a capa, para a dela, e com ela os tons, em livro fora das sagas; o `documentacoes/publicacao-kdp.md` e o `documentacoes/plano-de-lancamento.md`, para a do rascunho na KDP. Cada parte entra no "O que fazer" da tarefa que a recebe, se ainda não estiver lá. Do item que junta outra coisa sai só essa parte: a troca do título do livro continua lá. Saem também, sem passar a outra tarefa, o pedido de dar à milestone inicial o tema do projeto, porque ela fica com o título do sumário, e o de trocar os tons, em livro de saga, porque o PR da especificação já os trouxe; a conferência da data de entrega continua. A seção "Fora do escopo" dela, criada se faltar, diz o número da tarefa que ficou com cada parte, ou só o nome da que ainda não existe, e o item que procura `(preencher` e `(definir` passa a valer só para o que ela ainda cobre. A lista mostrada ao usuário traz também essa mudança.

A lista das tarefas é mostrada ao usuário antes de criar, como em "Propor as tarefas", e criada como em "Criar as tarefas": sub-issues, bloqueios e um `- [ ] #N` por tarefa no "O que fazer" da issue-mãe. As duas da KDP recebem só o bloqueio. Para mudar um capítulo só, sem abrir um volume, a tarefa vertical é uma seção completa (texto, exemplo testado em `codigos-fontes/codigo/`, figura e exercício), não "todo o texto primeiro, todos os exemplos depois".

## Regras

- Nenhuma tarefa sem a spec aprovada e mesclada, e nenhuma criada sem a lista confirmada.
- Tarefa grande demais para uma conversa vira duas.
- A issue-mãe fecha pelo PR da última sub-issue aberta, que leva também `Closes #<mãe>` (skill `github-criar-pr`). Sem isso, a milestone não fecha.
- Mudou o comportamento que a spec descreve: o mesmo PR atualiza a spec, para não enganar conversas futuras. Comportamento que deixou de existir sai do arquivo, e spec que não descreve mais nada é apagada: o histórico do git a guarda.
- O PR que fecha a issue-mãe troca a "Situação" para `em vigor`.
- Issue-mãe antiga, com a spec no corpo, continua valendo: ela só vira arquivo quando o que descreve mudar.
- Tarefa `execução: autônoma` pode ser feita pelo loop autônomo (comando `tarefas-executar`, ADR007); por isso precisa de critério de pronto com teste e nenhuma decisão aberta.
- Bloqueio entre tarefas usa a ligação "bloqueada por"; o rótulo `situação: bloqueada` fica para dependência de algo de fora do repositório.
- Tudo em português.
