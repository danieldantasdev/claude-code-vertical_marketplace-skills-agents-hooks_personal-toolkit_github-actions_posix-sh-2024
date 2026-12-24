---
name: livro-escrever-matematica
description: Escreve um trecho de matemática de um livro (definição, teorema ou método de cálculo) sempre no mesmo roteiro de oito passos, com a parte formal completa e, em volta dela, a pergunta, a imagem, o exemplo com números e a explicação em frases simples, para ser entendido também por quem pula a parte formal. Use quando a tarefa de um capítulo tiver matemática para escrever ou reescrever, ou quando o usuário pedir para explicar um conceito, uma demonstração ou uma conta no texto do livro.
model: opus
effort: high
---

# Escrever matemática num livro

O livro é técnico e traz a matemática formal, e quem não a domina também o acompanha. Esta skill dá a ordem de trabalho e o que decidir em cada passo; as regras de forma (blocos, fórmulas, símbolos, conferência) estão na seção "Matemática" do `PADROES.md` do livro e não se repetem aqui.

Um trecho por conceito: cada definição, teorema ou método de cálculo passa sozinho pelo roteiro. Dois conceitos no mesmo trecho viram dois.

## Antes de escrever

1. Ler, no livro: as seções "Matemática", "Figuras", "Estilo das figuras", "Estrutura do capítulo" e "Fontes e afirmações" do `PADROES.md`, o `documentacoes/glossario.md` e, na especificação do livro, o nível de matemática e a linha do conceito no capítulo. Sem a seção "Matemática" (livro mais antigo que ela), usar a do modelo, em `${CLAUDE_PLUGIN_ROOT}/modelos/livro/quarto/padroes.extra`, e avisar o usuário de que ela falta no livro.
2. Ler o que os capítulos anteriores já explicaram: conceito usado e ainda não explicado entra antes, com o seu próprio trecho, ou é citado com `@sec-...`.
3. **Resolver a matemática primeiro**, fora do capítulo: o enunciado com todas as hipóteses, a demonstração inteira e as contas. Só depois escrever. Texto começado sem a demonstração pronta costuma prometer o que ela não prova.
4. Juntar as fontes de quem fez a pergunta, da notação da época e da demonstração. O que não tiver fonte consultada não vira afirmação.

Chamada pelo próprio Claude, a skill muda o esforço de raciocínio, mas a sessão continua no modelo de linguagem em que está: conferir que é o sugerido na tarefa (skill `git-criar-branch`, "Usar o modelo sugerido").

## O roteiro

1. **A pergunta.** O problema concreto que o conceito resolve, quem o enfrentou e quando, com a fonte. Se nenhuma fonte diz quem foi, o texto diz isso. O leitor termina o passo querendo a resposta.
2. **A imagem da ideia**, antes de qualquer símbolo: a figura, uma comparação com algo conhecido ou as duas. O texto diz o que olhar na figura e o que ela não mostra. Escolher pela tabela de "A figura certa".
3. **O exemplo com números**, antes da forma geral: um caso pequeno, com a conta à mostra até a resposta. De preferência, o mesmo caso da figura. Até aqui o texto só usa palavras do dia a dia: "ao quadrado", "raiz" e "por contradição" também são linguagem formal, e a conta aparece escrita (`7 · 7 = 49`).
4. **O enunciado preciso.** Antes dele, cada símbolo em palavras e com um número, um por item de lista quando são mais de dois; o que só a demonstração usa é explicado lá, no passo em que aparece. Conceito auxiliar que cabe numa frase, como "fração irredutível", entra aqui ou na demonstração, sem roteiro próprio. Depois, a definição ou o teorema com todas as hipóteses.
5. **A demonstração**, passo a passo, com o motivo de cada um. Abrir com uma frase que diz o caminho ("supomos o contrário e chegamos a uma contradição"). O passo que o leitor estranharia ganha uma frase a mais, e nunca "é fácil ver que" nem "obviamente".
6. **"Em outras palavras".** Uma ou duas frases simples, sem símbolo, que respondem à pergunta do passo 1 e dizem a ideia que faz a demonstração funcionar, e não só a conclusão. Não prometem mais do que a parte formal provou.
7. **As duas notações.** Como a época escrevia e como se escreve hoje, lado a lado, dizendo qual é qual. Se a época não tinha símbolo, mostrar como ela dizia aquilo em palavras. Autor antigo lido em tradução: dizer qual e de que ano, porque a citação traz o ano da tradução, e não o da obra. Conceito que já nasceu com a notação de hoje: dizer numa frase, com a fonte, e seguir.
8. **O exercício com resolução.** Pede para aplicar a ideia num caso diferente do exemplo, e a resolução mostra o caminho. O exercício fica na seção "Exercícios" do capítulo e a resolução no gabarito, e não no meio do trecho.

O passo 5 muda com o que se escreve:

| O que é | Passo 4 | Passo 5 |
| --- | --- | --- |
| Teorema | O enunciado, com as hipóteses | A demonstração |
| Definição | A definição | Não há o que demonstrar: mostrar um caso que cabe nela e um que não cabe, com o motivo, e dizer por que ela foi feita assim |
| Método de cálculo | Os passos do método, com a entrada e o resultado | Por que ele dá sempre o resultado certo e por que termina |

## A figura certa

| O conceito é sobre | Figura | Quando ela engana |
| --- | --- | --- |
| Um processo que muda a cada passo | Algoritmo passo a passo, com o estado em cada um | O caso desenhado é o fácil, e o leitor o toma pelo pior |
| Forma, área ou medida | Figura geométrica | O desenho tem uma coincidência que o enunciado não pede (ângulo que parece reto, lados iguais), ou a diferença é pequena demais para ver |
| Ordem, intervalo ou aproximação | Reta numérica | A linha cheia esconde que entre dois números quaisquer há outros, de tipos diferentes |
| Uma grandeza que depende de outra | Gráfico de função | O trecho mostrado é curto e a curva que perde no começo ganha depois, ou a linha liga pontos que não existem entre os inteiros |
| Escolhas, casos ou partes dentro de partes | Árvore | A árvore pequena e equilibrada parece a regra |
| Coisas ligadas entre si | Grafo | A distância e o cruzamento das linhas parecem dizer algo, e não dizem |

- A figura que engana é trocada, ou o texto avisa ao lado dela o que não concluir.
- **Sem figura** quando o desenho afirmaria o que é falso ou não mostraria nada: um objeto que a demonstração prova que não existe, algo infinito, mais de três dimensões, uma diferença que nenhum desenho revela. Nesses casos, a imagem do passo 2 é uma comparação em palavras, ou a figura mostra só o problema, e não a conclusão.
- **A imagem ajuda a entender e não prova.** Ela mostra um caso; o teorema fala de todos. O texto nunca usa "como se vê na figura" no lugar de um motivo.

## Demonstração que fica de fora

Fica de fora a que passa do nível de matemática da especificação do livro ou que precisa de uma ferramenta que ele não ensina. Nunca some em silêncio: no lugar dela, o texto diz que o resultado está provado, que o livro não traz a prova, por quê, e em que fonte ela está. Se ajudar, dar a ideia central, dita como ideia e não como demonstração. O passo 6 continua obrigatório.

## Conferir

1. **Ler só os passos 1, 2, 3 e 6, por quem não escreveu.** Copiar os quatro, com a figura, para um arquivo temporário e passar a um subagente em contexto novo, no papel de um leitor curioso que não lembra a matemática do conceito. Ele responde, só com o que leu: qual é a pergunta e qual é a resposta; o que a figura mostra; o que o exemplo não prova; que palavra ou frase não entendeu; e que frase afirma mais do que o trecho sustenta. Corrigir e repetir até ele responder certo às três primeiras e o que sobrar nas outras ter motivo. Sem subagente, pedir a leitura ao usuário: quem escreveu não vê o que pulou.
2. **Ler só os passos 4 e 5.** O enunciado e a demonstração se sustentam sem a figura.
3. Passar pelas regras da seção "Matemática" do `PADROES.md`, uma a uma, com a conferência que cada linha traz, inclusive refazer as contas.
4. Renderizar o EPUB e o PDF, olhar cada fórmula e cada figura e rodar as conferências do livro (seção "Comandos" e "Onde cada coisa roda" do `CLAUDE.md` do livro).

## Regras

- Os oito passos sempre, nesta ordem. Passo que não se aplica é dito ao usuário e no PR, com o motivo; não é pulado em silêncio.
- Nada de passo de demonstração que não se conseguiu justificar: dizer ao usuário qual é e parar ali.
- Os nomes dos passos são o roteiro de quem escreve, e não títulos do capítulo: o texto corre em prosa, e só "Em outras palavras" aparece escrito.
- O texto sai em português, no tom do livro, com os termos do glossário dele.
