# Do capítulo ao livro publicado

- **Pergunta que responde:** que passos levam a tarefa de um capítulo até o livro publicado, e onde o Daniel decide?
- **Tipo:** processo
- **Assunto:** produção de livros
- **Descreve:** `codigos-fontes/plugins/base/skills/github-criar-pr/`, `codigos-fontes/plugins/base/skills/github-mesclar-pr/`, `codigos-fontes/plugins/base/skills/livro-escrever-matematica/`, `codigos-fontes/plugins/base/agents/`, `codigos-fontes/testes-de-livro/`
- **Última conferência:** 2027-01-02

É a segunda metade do caminho; a primeira está em [do tema às tarefas do livro](do-tema-as-tarefas-do-livro.md). Tudo acontece na sessão do volume. O ciclo de cada tarefa (branch, commit, PR e merge) está em [da tarefa ao release](da-tarefa-ao-release.md) e aqui aparece resumido.

```mermaid
flowchart TD
    tarefa(["Tarefa do capítulo"]) --> texto["Escrita do capítulo na sessão do volume<br/>com matemática: livro-escrever-matematica"]
    texto --> forma["Testes de livro na máquina<br/>executar-todos.sh"]
    forma --> fatos["Fatos contra as fontes e, se houver, matemática refeita<br/>verificador-de-fatos<br/>verificador-de-matematica"]
    fatos --> clareza["Texto, padrões e tarefa<br/>revisor-de-texto<br/>revisor-de-codigo"]
    clareza --> pendente{"Algo a corrigir?"}
    pendente -->|sim| correcao["Correção e segunda leitura,<br/>uma só, por quem pediu"]
    correcao --> sobrou{"A segunda leitura achou algo<br/>que bloqueia o PR ou que<br/>a fonte ou a conta não resolve?"}
    sobrou -->|sim| decide{{"Daniel decide"}}
    sobrou -->|"não: a sessão corrige o resto<br/>e conta no pedido do PR"| pr
    decide --> pr
    pendente -->|não| pr["Pull request e CI do livro<br/>github-criar-pr"]
    pr --> merge{{"Daniel pede o merge"}}
    merge --> ultimo{"Falta capítulo?"}
    ultimo -->|sim| tarefa
    ultimo -->|"não: apêndices e prefácio final,<br/>depois a leitura final"| inteiro["Livro completo, um capítulo contra o outro<br/>revisor-do-livro-inteiro"]
    inteiro -->|"1ª leitura: o que achou vira tarefa"| tarefa
    inteiro -->|"nada a corrigir, ou 2ª leitura feita"| final{{"Daniel lê a versão final<br/>última tarefa da issue-mãe"}}
    final -->|pede correção| texto
    final -->|aprova e pede o merge| publica["Release com EPUB e PDF"]
    publica --> rascunho{{"Rascunho na KDP<br/>Daniel envia os arquivos e confere a prévia"}}
    rascunho --> kdp{{"Publicação em produção<br/>Daniel envia para revisão"}}
    kdp --> retro["Retrospectiva<br/>e andamento à sessão da saga"]

    classDef humano stroke-dasharray: 5 5
    class decide,merge,final,rascunho,kdp humano
```

**Legenda:** hexágono tracejado é o ponto em que só o Daniel decide; losango é decisão da sessão. As revisões valem para todo PR que muda o texto (`.qmd`), uma figura ou o `referencias.bib` do livro, não só o de capítulo; mudança mínima, que só acerta a escrita sem mudar o que o texto afirma, as dispensa, mas mudança em fórmula, conta ou demonstração nunca é mínima. O verificador de fatos trabalha em contexto novo e não é quem levantou as fontes; o que ele não consegue abrir sai no relatório como "não conferido" e fica com o Daniel. Antes de corrigir o que muda um fato, a sessão procura o nome e o assunto na fonte. O que ela corrige depois da segunda leitura nenhum dos três agentes do texto lê de novo: por isso o pedido de aprovação do PR diz o que o texto dizia, o que passou a dizer e a fonte ou a conta que o sustenta. O verificador de matemática só entra quando o PR muda matemática, o que inclui a frase que diz o que vale para todos os casos de um objeto matemático: refaz as contas e segue as demonstrações, porque conta errada não aparece em fonte. As páginas iniciais e os apêndices com o prefácio final são tarefas próprias e seguem as mesmas revisões. A capa também é uma tarefa própria, na estrutura inicial; as peças do livro impresso saem na leitura final, com o número de páginas. A leitura final também é uma tarefa própria, a última da issue-mãe. O primeiro item dela chama o `revisor-do-livro-inteiro`, que compara os capítulos entre si e aponta contradição, repetição e promessa não cumprida. O que impede a publicação ou deveria ser corrigido vira tarefa e PR próprios, e depois o agente confere, uma vez, só o que mudou; o que ainda sobrar vai ao Daniel, que decide. Com isso resolvido, o Daniel olha o EPUB na tela do Kindle Previewer e lê o livro: a versão é fechada na branch dela e o merge dispara o release, de modo que o livro não sai antes de o Daniel lê-lo. O rascunho na KDP e a publicação são tarefas próprias, em milestones seguintes e fora da issue-mãe; o andamento volta à sessão da saga já na leitura final, quando o livro passa a "Escrito", e de novo quando está à venda. A retrospectiva cria cada correção no repositório certo, o do livro ou o central.
