# Sagas

A lista dos livros planejados, por coleção e por saga, com o que fica em cada volume e os termos que valem em todos. Cada volume é escrito numa sessão separada, que não sabe o que a outra decidiu: por isso a sessão do volume lê esta pasta antes de planejar, e a sessão da saga a atualiza por PR com o que os volumes devolvem (skill `sessao-organizar-saga`).

- **Volumes abertos ao mesmo tempo:** no máximo 2, somando as sagas. O gargalo é a revisão do Daniel, e só ele muda esse número.
- **Ordem dos volumes:** a da primeira versão ou publicação documentada do assunto, com o mês como desempate; sem mês conhecido, o volume vai para o fim do ano. A coluna "Marco" traz o acontecimento, com o endereço da fonte. Sem fonte conferida, ela diz "a conferir", e o ano e a posição são provisórios; "sem fonte; ..." marca o ano que foi procurado e não se confirmou, com o que se sabe depois do ponto e vírgula e a explicação no arquivo da saga. O volume de introdução de uma saga diz "introdução da saga".
- **Anos antes da escrita:** nenhum volume se abre numa coleção que ainda tem ano "a conferir". A conferência é feita por coleção, quando chega a vez dela. Com um volume já aberto, a coleção não recebe volume novo com o marco "a conferir".
- **Número do volume:** os anos foram conferidos em 25/12/2026, menos o de Objective-C, que deixa provisórios os números 18 a 20 da saga 2. Um volume novo ainda pode deslocar os seguintes. O número só vai para capa ou painel com o sim do Daniel.

| Saga | Nome | Volumes | Coleção |
| --- | --- | --- | --- |
| 1 | [Histórias da Computação](historias-da-computacao.md) | 24 | 1 |
| 2 | [Histórias das Linguagens de Programação](historias-das-linguagens-de-programacao.md) | 44 | 4 |
| 3 | [Histórias das Plataformas e Frameworks](historias-das-plataformas-e-frameworks.md) | 31 | 9 |

## Coleções

A coleção reúne as sagas de um mesmo assunto: coleção › saga › volume. O número segue o plano de 19 coleções aprovado pelo Daniel em 27/12/2026; a tabela traz as que já têm saga nesta pasta.

| Coleção | Nome |
| --- | --- |
| 1 | A origem |
| 4 | O sistema e as linguagens |
| 9 | Os frameworks |

## Situações

| Situação | Quer dizer |
| --- | --- |
| Ideia | Está na lista; nada começou |
| Aberto | Tem repositório e sessão do volume; conta no limite |
| Escrito | O Daniel aprovou a versão final |
| Publicado | Está à venda |

## Fronteiras

O que cada volume conta e o que só cita. Assunto que dois volumes disputam ganha uma linha aqui antes de qualquer um dos dois o escrever. Cada volume é citado pelo número e pelo tema, para a conferência (`conferir-sagas.sh`) acusar a fronteira que ficou para trás quando a lista mudar de ordem.

| Assunto | Um volume trata de | O outro trata de |
| --- | --- | --- |
| Nuvem | Saga 1, vol. 23 (Sistemas distribuídos e nuvem): a ideia de sistema distribuído e a de computação em nuvem | Saga 3, vol. 20 (Plataformas de nuvem): os fornecedores e os seus serviços |
| Contêineres | Saga 3, vol. 26 (Docker): a imagem e o contêiner | Saga 3, vol. 29 (Kubernetes) e vol. 20 (Plataformas de nuvem): a orquestração, no primeiro, e o serviço gerenciado, no segundo |
| Dados | Saga 1, vol. 18 (Bancos de dados): modelos e bancos de dados | Saga 2, vol. 15 (SQL): a linguagem SQL |
| Objetos e tabelas | Saga 3, vol. 11 (Hibernate): o mapeamento entre objetos e tabelas | Saga 1, vol. 18 (Bancos de dados): só cita esse mapeamento |
| Algoritmos e estruturas de dados | Saga 1, vol. 8 (Algoritmos): as técnicas e o custo de cada uma | Saga 1, vol. 12 (Estruturas de dados): como os dados são organizados na memória |
| O que se pode calcular | Saga 1, vol. 5 (Computabilidade: Gödel, Church e Turing): o que uma máquina consegue ou não calcular | Saga 1, vol. 8 (Algoritmos): quanto custa calcular, com P e NP |
| Compiladores | Saga 1, vol. 11 (Compiladores): como se traduz um programa | Saga 2: cada linguagem só cita o seu, salvo o vol. 33 (C#), que conta o Roslyn (linha "Roslyn") |
| ARPANET e internet | Saga 1, vol. 16 (Redes): a comutação de pacotes e a ARPANET | Saga 1, vol. 21 (A internet): do TCP/IP em diante |
| Invenção da web | Saga 3, vol. 7 (A plataforma web): Berners-Lee, o HTTP, o HTML e o navegador como plataforma | Saga 1, vol. 21 (A internet): só cita a web como o uso que popularizou a rede |
| Primeiros computadores | Saga 1, vol. 6 (Os primeiros computadores): as máquinas e quem as construiu | Saga 1, vol. 7 (Arquitetura de computadores): o modelo do programa guardado na memória e o que veio dele |
| Máquinas | Saga 1, vol. 7 (Arquitetura de computadores) e vol. 9 (Do transistor ao microprocessador): arquitetura e processador | Saga 3, vol. 1 (System/360), vol. 4 (IBM PC) e vol. 5 (Macintosh): cada máquina como plataforma |
| Sistemas | Saga 1, vol. 14 (Sistemas operacionais): como um sistema operacional funciona | Saga 3, vol. 2 (Unix), vol. 5 (Macintosh), vol. 6 (Windows) e vol. 8 (Linux): a história de cada sistema |
| C e Unix | Saga 2, vol. 12 (C): a linguagem | Saga 3, vol. 2 (Unix): o sistema e a sua reescrita em C |
| Shell e Unix | Saga 2, vol. 11 (Shell): a linguagem de comandos, do primeiro Unix aos shells de hoje | Saga 3, vol. 2 (Unix): só cita o shell como parte do sistema |
| Inteligência artificial | Saga 1, vol. 13 (Inteligência artificial): a área inteira, até as redes profundas e a IA generativa | Saga 3, vol. 30 (TensorFlow e PyTorch): as ferramentas |
| Interface | Saga 1, vol. 15 (Interação humano-computador) e vol. 17 (Computação gráfica): a interação, no primeiro, e a imagem, no segundo | Saga 3, vol. 5 (Macintosh) e vol. 17 (Unity): a interface gráfica como produto e o motor de jogos |
| Smalltalk e MVC | Saga 2, vol. 13 (Smalltalk): a linguagem e os objetos como modo de programar | Saga 3, vol. 3 (MVC): o padrão, do Smalltalk à web |
| Interface gráfica da Xerox | Saga 1, vol. 15 (Interação humano-computador): a invenção da interface gráfica no Xerox PARC | Saga 2, vol. 13 (Smalltalk): só cita a interface em que a linguagem nasceu |
| JavaScript | Saga 2, vol. 31 (JavaScript): a linguagem | Saga 3, vol. 7 (A plataforma web) e vol. 23 (Node.js): o navegador, no primeiro, e o servidor com o V8, no segundo |
| Linguagem e plataforma | Saga 2, vol. 18 (Objective-C), vol. 32 (Ruby), vol. 39 (Kotlin), vol. 40 (Dart) e vol. 44 (Swift): a linguagem | Saga 3, vol. 15 (Ruby on Rails), vol. 21 (iOS), vol. 22 (Android) e vol. 31 (Flutter): a plataforma que a adotou |
| Java | Saga 2, vol. 29 (Java): a linguagem | Saga 3, vol. 10 (Plataforma Java): a plataforma |
| C# e .NET | Saga 2, vol. 33 (C#): a linguagem | Saga 3, vol. 12 (.NET): a plataforma |
| Roslyn | Saga 2, vol. 33 (C#): o compilador por dentro | Saga 3, vol. 12 (.NET): só como marco da abertura do .NET |
| CLR e DLR | Saga 3, vol. 12 (.NET): como funcionam | Saga 2, vol. 33 (C#): só remissão |
| Git | Saga 3, vol. 16 (Git e GitHub): a ferramenta e o serviço | Saga 1, vol. 19 (Engenharia de software): o controle de versão como prática |
| Git e Linux | Saga 3, vol. 16 (Git e GitHub): como o Git nasceu e cresceu | Saga 3, vol. 8 (Linux): só cita que ele nasceu para o kernel |

## Assuntos sem volume próprio

Assunto grande que não ganha livro: diz em que volume ele entra, para a sessão desse volume o planejar.

| Assunto | Onde entra |
| --- | --- |
| Análise de sistemas | Saga 1, vol. 19 (Engenharia de software): um capítulo, da análise estruturada à UML |
| Computação em nuvem | Saga 1, vol. 23 (Sistemas distribuídos e nuvem): um capítulo sobre a ideia; os serviços ficam com a fronteira "Nuvem" |
| Redes profundas e IA generativa | Saga 1, vol. 13 (Inteligência artificial): os capítulos finais |
| Software livre | Saga 3, vol. 8 (Linux): um capítulo, do projeto GNU às licenças |
| MacApp | Saga 3, vol. 5 (Macintosh): um capítulo sobre programar para o Macintosh |

## Termos

Os termos que aparecem em mais de um volume. O glossário de cada livro segue esta tabela e acrescenta os que são só dele. "A decidir" marca o termo que dois livros já traduzem de jeitos diferentes: quem decide é o Daniel.

| Termo | Tradução ou grafia | Evitar |
| --- | --- | --- |
| SDK (*software development kit*) | kit de desenvolvimento de software | |
| DLR (*Dynamic Language Runtime*) | ambiente de execução de linguagens dinâmicas | |
| Ecma (*Ecma International*) | "Ecma" para a organização; "ECMA" só no número do padrão, como ECMA-334 | ECMA para a organização |
| CLR (*Common Language Runtime*) | A decidir: "ambiente de execução comum de linguagens" (C#) ou "ambiente comum de execução de linguagens" (.NET) | |
| COM (*Component Object Model*) | A decidir: "modelo de objetos de componentes" (C#) ou "modelo de objetos componentes" (.NET) | |
