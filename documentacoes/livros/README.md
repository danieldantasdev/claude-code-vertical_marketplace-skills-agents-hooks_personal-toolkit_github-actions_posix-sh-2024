# Livros

A lista dos livros planejados, por coleção e por saga, com o que fica em cada volume e os termos comuns a mais de um. Cada volume é escrito numa sessão separada, que não sabe o que a outra decidiu: por isso a sessão do volume lê esta pasta antes de planejar, e a sessão da coleção e a da saga decidem o que muda nos volumes, nas fronteiras e nos termos, cada uma na sua parte, com o que os volumes devolvem; quem grava, por PR, é a sessão do repositório central (skill `sessao-organizar-saga`).

**Ao todo:** 19 coleções, 127 sagas e 5.880 volumes.

- **Volumes abertos ao mesmo tempo:** no máximo 2, somando todas as coleções. O gargalo é a revisão do Daniel, e só ele muda esse número.
- **Ordem dos volumes:** a da primeira versão ou publicação documentada do assunto, com o mês como desempate; sem mês conhecido, o volume vai para o fim do ano. A coluna "Marco" traz o acontecimento, com o endereço da fonte. A página ligada tem de trazer o acontecimento e a data que o marco afirma. Se ela traz outra data, rever primeiro o ano e a posição do volume. Se o ano fica, ou se a página não abre ou não traz os dois, procurar outra que traga. Sem outra, a nota no arquivo da saga diz o que a página traz e de onde vem o ano, com o endereço; se nenhuma página sustenta o acontecimento e o ano, o marco vira "sem fonte; ...". O mês só entra quando a fonte o diz sem dúvida. Sem fonte conferida, a coluna diz "a conferir", e o ano e a posição são provisórios; "sem fonte; ..." marca o ano que foi procurado e não se confirmou, com o que se sabe depois do ponto e vírgula e a explicação no arquivo da saga. O volume de introdução de uma saga diz "introdução da saga".
- **Anos antes da escrita:** nenhum volume se abre numa coleção que ainda tem ano "a conferir". A conferência é feita por coleção, quando chega a vez dela. Com um volume já aberto, a coleção não recebe volume novo com o marco "a conferir".
- **Número do volume:** é provisório enquanto a coleção tiver ano "a conferir", e mesmo depois um volume novo pode deslocar os seguintes. O número só vai para capa ou painel com o sim do Daniel. Exceção, decidida pelo Daniel em 28/12/2026: o 94 (C#, saga 21) e o 28 (.NET, saga 23) são definitivos e não mudam, mesmo que a lista mude em volta deles. Mudança na lista que deslocaria um deles vai ao Daniel antes.

## Coleções

A coleção reúne as sagas de um mesmo assunto: coleção › saga › volume. O plano, com 19 coleções, foi aprovado pelo Daniel em 27/12/2026.

Clique numa coleção para ver as sagas dela. Cada coleção tem uma pasta em `colecoes/`, com um README e um arquivo por saga.

O número da coluna "Saga" vale na lista e nas fronteiras. O da coluna "Na capa" é o que o leitor vê, na capa e na página da coleção: a posição da saga dentro da coleção, a partir do 1 em cada uma (decisão do Daniel em 30/12/2026). Saga nova entra no fim da coleção, para não mudar o número das que já têm capa. Trocar a ordem das sagas também muda esse número: em coleção com capa pronta, só com o sim do Daniel.

<details>
<summary><strong>Coleção 1 · A origem</strong> (1 saga, 95 volumes)</summary>

[README da coleção](colecoes/01-a-origem/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 1 | [Histórias da Computação](colecoes/01-a-origem/historias-da-computacao.md) | 95 | 1 |

</details>

<details>
<summary><strong>Coleção 2 · A teoria e os algoritmos</strong> (4 sagas, 165 volumes)</summary>

[README da coleção](colecoes/02-a-teoria-e-os-algoritmos/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 2 | [Histórias da Teoria da Computação](colecoes/02-a-teoria-e-os-algoritmos/historias-da-teoria-da-computacao.md) | 37 | 1 |
| 3 | [Histórias dos Algoritmos](colecoes/02-a-teoria-e-os-algoritmos/historias-dos-algoritmos.md) | 53 | 2 |
| 4 | [Histórias das Estruturas de Dados](colecoes/02-a-teoria-e-os-algoritmos/historias-das-estruturas-de-dados.md) | 36 | 3 |
| 5 | [Histórias dos Métodos Formais](colecoes/02-a-teoria-e-os-algoritmos/historias-dos-metodos-formais.md) | 39 | 4 |

</details>

<details>
<summary><strong>Coleção 3 · A máquina</strong> (13 sagas, 474 volumes)</summary>

[README da coleção](colecoes/03-a-maquina/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 6 | [Histórias das Calculadoras](colecoes/03-a-maquina/historias-das-calculadoras.md) | 30 | 1 |
| 7 | [Histórias dos Computadores](colecoes/03-a-maquina/historias-dos-computadores.md) | 48 | 2 |
| 8 | [Histórias dos Supercomputadores](colecoes/03-a-maquina/historias-dos-supercomputadores.md) | 34 | 3 |
| 9 | [Histórias dos Computadores Pessoais](colecoes/03-a-maquina/historias-dos-computadores-pessoais.md) | 47 | 4 |
| 10 | [Histórias da Fabricação de Chips](colecoes/03-a-maquina/historias-da-fabricacao-de-chips.md) | 27 | 5 |
| 11 | [Histórias do Projeto de Circuitos](colecoes/03-a-maquina/historias-do-projeto-de-circuitos.md) | 37 | 6 |
| 12 | [Histórias dos Processadores](colecoes/03-a-maquina/historias-dos-processadores.md) | 62 | 7 |
| 13 | [Histórias das Placas de Vídeo](colecoes/03-a-maquina/historias-das-placas-de-video.md) | 20 | 8 |
| 14 | [Histórias da Memória e do Armazenamento](colecoes/03-a-maquina/historias-da-memoria-e-do-armazenamento.md) | 37 | 9 |
| 15 | [Histórias dos Barramentos e Conectores](colecoes/03-a-maquina/historias-dos-barramentos-e-conectores.md) | 24 | 10 |
| 16 | [Histórias dos Periféricos](colecoes/03-a-maquina/historias-dos-perifericos.md) | 31 | 11 |
| 17 | [Histórias dos Sistemas Embarcados](colecoes/03-a-maquina/historias-dos-sistemas-embarcados.md) | 57 | 12 |
| 18 | [Histórias dos Computadores Quânticos](colecoes/03-a-maquina/historias-dos-computadores-quanticos.md) | 20 | 13 |

</details>

<details>
<summary><strong>Coleção 4 · O sistema e as linguagens</strong> (5 sagas, 373 volumes)</summary>

[README da coleção](colecoes/04-o-sistema-e-as-linguagens/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 19 | [Histórias dos Sistemas Operacionais](colecoes/04-o-sistema-e-as-linguagens/historias-dos-sistemas-operacionais.md) | 87 | 1 |
| 20 | [Histórias dos Sistemas de Arquivos](colecoes/04-o-sistema-e-as-linguagens/historias-dos-sistemas-de-arquivos.md) | 32 | 2 |
| 21 | [Histórias das Linguagens de Programação](colecoes/04-o-sistema-e-as-linguagens/historias-das-linguagens-de-programacao.md) | 122 | 3 |
| 22 | [Histórias dos Compiladores](colecoes/04-o-sistema-e-as-linguagens/historias-dos-compiladores.md) | 64 | 4 |
| 23 | [Histórias dos Ambientes de Execução](colecoes/04-o-sistema-e-as-linguagens/historias-dos-ambientes-de-execucao.md) | 68 | 5 |

</details>

<details>
<summary><strong>Coleção 5 · As ferramentas de quem programa</strong> (10 sagas, 541 volumes)</summary>

[README da coleção](colecoes/05-as-ferramentas-de-quem-programa/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 24 | [Histórias dos Editores e Ambientes de Desenvolvimento](colecoes/05-as-ferramentas-de-quem-programa/historias-dos-editores-e-ambientes-de-desenvolvimento.md) | 81 | 1 |
| 25 | [Histórias da Depuração e Análise de Desempenho](colecoes/05-as-ferramentas-de-quem-programa/historias-da-depuracao-e-analise-de-desempenho.md) | 69 | 2 |
| 26 | [Histórias da Análise de Código](colecoes/05-as-ferramentas-de-quem-programa/historias-da-analise-de-codigo.md) | 82 | 3 |
| 27 | [Histórias dos Testes de Software](colecoes/05-as-ferramentas-de-quem-programa/historias-dos-testes-de-software.md) | 69 | 4 |
| 28 | [Histórias das Ferramentas de Construção de Software](colecoes/05-as-ferramentas-de-quem-programa/historias-das-ferramentas-de-construcao-de-software.md) | 51 | 5 |
| 29 | [Histórias dos Gerenciadores de Pacotes](colecoes/05-as-ferramentas-de-quem-programa/historias-dos-gerenciadores-de-pacotes.md) | 63 | 6 |
| 30 | [Histórias do Controle de Versão](colecoes/05-as-ferramentas-de-quem-programa/historias-do-controle-de-versao.md) | 36 | 7 |
| 31 | [Histórias da Hospedagem de Código](colecoes/05-as-ferramentas-de-quem-programa/historias-da-hospedagem-de-codigo.md) | 26 | 8 |
| 32 | [Histórias da Integração e Entrega Contínuas](colecoes/05-as-ferramentas-de-quem-programa/historias-da-integracao-e-entrega-continuas.md) | 42 | 9 |
| 33 | [Histórias da Documentação de Software](colecoes/05-as-ferramentas-de-quem-programa/historias-da-documentacao-de-software.md) | 22 | 10 |

</details>

<details>
<summary><strong>Coleção 6 · O projeto de software</strong> (6 sagas, 303 volumes)</summary>

[README da coleção](colecoes/06-o-projeto-de-software/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 34 | [Histórias dos Princípios de Projeto](colecoes/06-o-projeto-de-software/historias-dos-principios-de-projeto.md) | 44 | 1 |
| 35 | [Histórias dos Padrões de Projeto](colecoes/06-o-projeto-de-software/historias-dos-padroes-de-projeto.md) | 72 | 2 |
| 36 | [Histórias da Arquitetura de Software](colecoes/06-o-projeto-de-software/historias-da-arquitetura-de-software.md) | 41 | 3 |
| 37 | [Histórias da Modelagem de Software](colecoes/06-o-projeto-de-software/historias-da-modelagem-de-software.md) | 59 | 4 |
| 38 | [Histórias dos Métodos de Desenvolvimento](colecoes/06-o-projeto-de-software/historias-dos-metodos-de-desenvolvimento.md) | 48 | 5 |
| 39 | [Histórias do Acompanhamento de Tarefas e Chamados](colecoes/06-o-projeto-de-software/historias-do-acompanhamento-de-tarefas-e-chamados.md) | 39 | 6 |

</details>

<details>
<summary><strong>Coleção 7 · Os dados e os formatos</strong> (5 sagas, 284 volumes)</summary>

[README da coleção](colecoes/07-os-dados-e-os-formatos/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 40 | [Histórias dos Bancos de Dados](colecoes/07-os-dados-e-os-formatos/historias-dos-bancos-de-dados.md) | 72 | 1 |
| 41 | [Histórias dos Formatos de Dados](colecoes/07-os-dados-e-os-formatos/historias-dos-formatos-de-dados.md) | 59 | 2 |
| 42 | [Histórias dos Formatos de Documentos](colecoes/07-os-dados-e-os-formatos/historias-dos-formatos-de-documentos.md) | 41 | 3 |
| 43 | [Histórias dos Formatos de Mídia](colecoes/07-os-dados-e-os-formatos/historias-dos-formatos-de-midia.md) | 74 | 4 |
| 44 | [Histórias dos Formatos de Compactação](colecoes/07-os-dados-e-os-formatos/historias-dos-formatos-de-compactacao.md) | 38 | 5 |

</details>

<details>
<summary><strong>Coleção 8 · As redes e a internet</strong> (14 sagas, 461 volumes)</summary>

[README da coleção](colecoes/08-as-redes-e-a-internet/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 45 | [Histórias das Telecomunicações](colecoes/08-as-redes-e-a-internet/historias-das-telecomunicacoes.md) | 36 | 1 |
| 46 | [Histórias das Redes de Computadores](colecoes/08-as-redes-e-a-internet/historias-das-redes-de-computadores.md) | 34 | 2 |
| 47 | [Histórias dos Protocolos da Internet](colecoes/08-as-redes-e-a-internet/historias-dos-protocolos-da-internet.md) | 82 | 3 |
| 48 | [Histórias dos Serviços Online antes da Web](colecoes/08-as-redes-e-a-internet/historias-dos-servicos-online-antes-da-web.md) | 18 | 4 |
| 49 | [Histórias da Web](colecoes/08-as-redes-e-a-internet/historias-da-web.md) | 27 | 5 |
| 50 | [Histórias dos Navegadores](colecoes/08-as-redes-e-a-internet/historias-dos-navegadores.md) | 26 | 6 |
| 51 | [Histórias dos Servidores Web](colecoes/08-as-redes-e-a-internet/historias-dos-servidores-web.md) | 13 | 7 |
| 52 | [Histórias dos Blogs e dos Gerenciadores de Conteúdo](colecoes/08-as-redes-e-a-internet/historias-dos-blogs-e-dos-gerenciadores-de-conteudo.md) | 21 | 8 |
| 53 | [Histórias das APIs](colecoes/08-as-redes-e-a-internet/historias-das-apis.md) | 41 | 9 |
| 54 | [Histórias da Mensageria](colecoes/08-as-redes-e-a-internet/historias-da-mensageria.md) | 37 | 10 |
| 55 | [Histórias dos Buscadores](colecoes/08-as-redes-e-a-internet/historias-dos-buscadores.md) | 28 | 11 |
| 56 | [Histórias da Comunicação pela Internet](colecoes/08-as-redes-e-a-internet/historias-da-comunicacao-pela-internet.md) | 31 | 12 |
| 57 | [Histórias das Redes Sociais](colecoes/08-as-redes-e-a-internet/historias-das-redes-sociais.md) | 36 | 13 |
| 58 | [Histórias da Mídia pela Internet](colecoes/08-as-redes-e-a-internet/historias-da-midia-pela-internet.md) | 31 | 14 |

</details>

<details>
<summary><strong>Coleção 9 · Os frameworks</strong> (3 sagas, 137 volumes)</summary>

[README da coleção](colecoes/09-os-frameworks/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 59 | [Histórias dos Frameworks de Interface](colecoes/09-os-frameworks/historias-dos-frameworks-de-interface.md) | 39 | 1 |
| 60 | [Histórias dos Frameworks de Servidor](colecoes/09-os-frameworks/historias-dos-frameworks-de-servidor.md) | 53 | 2 |
| 61 | [Histórias dos Frameworks de Navegador](colecoes/09-os-frameworks/historias-dos-frameworks-de-navegador.md) | 45 | 3 |

</details>

<details>
<summary><strong>Coleção 10 · A nuvem e a operação</strong> (6 sagas, 233 volumes)</summary>

[README da coleção](colecoes/10-a-nuvem-e-a-operacao/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 62 | [Histórias dos Sistemas Distribuídos](colecoes/10-a-nuvem-e-a-operacao/historias-dos-sistemas-distribuidos.md) | 35 | 1 |
| 63 | [Histórias da Virtualização](colecoes/10-a-nuvem-e-a-operacao/historias-da-virtualizacao.md) | 36 | 2 |
| 64 | [Histórias dos Contêineres](colecoes/10-a-nuvem-e-a-operacao/historias-dos-conteineres.md) | 42 | 3 |
| 65 | [Histórias da Computação em Nuvem](colecoes/10-a-nuvem-e-a-operacao/historias-da-computacao-em-nuvem.md) | 49 | 4 |
| 66 | [Histórias da Infraestrutura como Código](colecoes/10-a-nuvem-e-a-operacao/historias-da-infraestrutura-como-codigo.md) | 32 | 5 |
| 67 | [Histórias do Monitoramento de Sistemas](colecoes/10-a-nuvem-e-a-operacao/historias-do-monitoramento-de-sistemas.md) | 39 | 6 |

</details>

<details>
<summary><strong>Coleção 11 · A segurança</strong> (4 sagas, 149 volumes)</summary>

[README da coleção](colecoes/11-a-seguranca/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 68 | [Histórias da Criptografia](colecoes/11-a-seguranca/historias-da-criptografia.md) | 49 | 1 |
| 69 | [Histórias da Segurança da Informação](colecoes/11-a-seguranca/historias-da-seguranca-da-informacao.md) | 36 | 2 |
| 70 | [Histórias das Pragas Digitais](colecoes/11-a-seguranca/historias-das-pragas-digitais.md) | 31 | 3 |
| 71 | [Histórias dos Ataques e Vazamentos](colecoes/11-a-seguranca/historias-dos-ataques-e-vazamentos.md) | 33 | 4 |

</details>

<details>
<summary><strong>Coleção 12 · A inteligência artificial e os robôs</strong> (7 sagas, 344 volumes)</summary>

[README da coleção](colecoes/12-a-inteligencia-artificial-e-os-robos/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 72 | [Histórias da Ciência de Dados](colecoes/12-a-inteligencia-artificial-e-os-robos/historias-da-ciencia-de-dados.md) | 70 | 1 |
| 73 | [Histórias da Inteligência Artificial](colecoes/12-a-inteligencia-artificial-e-os-robos/historias-da-inteligencia-artificial.md) | 68 | 2 |
| 74 | [Histórias dos Modelos de Linguagem](colecoes/12-a-inteligencia-artificial-e-os-robos/historias-dos-modelos-de-linguagem.md) | 29 | 3 |
| 75 | [Histórias das Ferramentas de Aprendizado de Máquina](colecoes/12-a-inteligencia-artificial-e-os-robos/historias-das-ferramentas-de-aprendizado-de-maquina.md) | 84 | 4 |
| 76 | [Histórias da Língua e da Fala no Computador](colecoes/12-a-inteligencia-artificial-e-os-robos/historias-da-lingua-e-da-fala-no-computador.md) | 29 | 5 |
| 77 | [Histórias dos Robôs](colecoes/12-a-inteligencia-artificial-e-os-robos/historias-dos-robos.md) | 36 | 6 |
| 78 | [Histórias dos Jogos de Tabuleiro no Computador](colecoes/12-a-inteligencia-artificial-e-os-robos/historias-dos-jogos-de-tabuleiro-no-computador.md) | 28 | 7 |

</details>

<details>
<summary><strong>Coleção 13 · A pessoa e o computador</strong> (5 sagas, 136 volumes)</summary>

[README da coleção](colecoes/13-a-pessoa-e-o-computador/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 79 | [Histórias das Interfaces](colecoes/13-a-pessoa-e-o-computador/historias-das-interfaces.md) | 34 | 1 |
| 80 | [Histórias do Hipertexto](colecoes/13-a-pessoa-e-o-computador/historias-do-hipertexto.md) | 18 | 2 |
| 81 | [Histórias dos Ambientes Gráficos](colecoes/13-a-pessoa-e-o-computador/historias-dos-ambientes-graficos.md) | 25 | 3 |
| 82 | [Histórias da Tipografia Digital](colecoes/13-a-pessoa-e-o-computador/historias-da-tipografia-digital.md) | 25 | 4 |
| 83 | [Histórias da Acessibilidade](colecoes/13-a-pessoa-e-o-computador/historias-da-acessibilidade.md) | 34 | 5 |

</details>

<details>
<summary><strong>Coleção 14 · A imagem, o som e os jogos</strong> (15 sagas, 959 volumes)</summary>

[README da coleção](colecoes/14-a-imagem-o-som-e-os-jogos/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 84 | [Histórias da Computação Gráfica](colecoes/14-a-imagem-o-som-e-os-jogos/historias-da-computacao-grafica.md) | 54 | 1 |
| 85 | [Histórias das APIs Gráficas](colecoes/14-a-imagem-o-som-e-os-jogos/historias-das-apis-graficas.md) | 17 | 2 |
| 86 | [Histórias da Modelagem e Animação 3D](colecoes/14-a-imagem-o-som-e-os-jogos/historias-da-modelagem-e-animacao-3d.md) | 68 | 3 |
| 87 | [Histórias do Projeto Assistido por Computador](colecoes/14-a-imagem-o-som-e-os-jogos/historias-do-projeto-assistido-por-computador.md) | 60 | 4 |
| 88 | [Histórias dos Efeitos Visuais e da Animação no Cinema](colecoes/14-a-imagem-o-som-e-os-jogos/historias-dos-efeitos-visuais-e-da-animacao-no-cinema.md) | 72 | 5 |
| 89 | [Histórias dos Programas Gráficos](colecoes/14-a-imagem-o-som-e-os-jogos/historias-dos-programas-graficos.md) | 33 | 6 |
| 90 | [Histórias da Edição de Vídeo](colecoes/14-a-imagem-o-som-e-os-jogos/historias-da-edicao-de-video.md) | 24 | 7 |
| 91 | [Histórias da Arte por Computador](colecoes/14-a-imagem-o-som-e-os-jogos/historias-da-arte-por-computador.md) | 20 | 8 |
| 92 | [Histórias dos Instrumentos Musicais Digitais](colecoes/14-a-imagem-o-som-e-os-jogos/historias-dos-instrumentos-musicais-digitais.md) | 28 | 9 |
| 93 | [Histórias dos Programas de Música](colecoes/14-a-imagem-o-som-e-os-jogos/historias-dos-programas-de-musica.md) | 29 | 10 |
| 94 | [Histórias da Realidade Virtual e Aumentada](colecoes/14-a-imagem-o-som-e-os-jogos/historias-da-realidade-virtual-e-aumentada.md) | 26 | 11 |
| 95 | [Histórias dos Consoles de Videogame](colecoes/14-a-imagem-o-som-e-os-jogos/historias-dos-consoles-de-videogame.md) | 99 | 12 |
| 96 | [Histórias dos Jogos Eletrônicos](colecoes/14-a-imagem-o-som-e-os-jogos/historias-dos-jogos-eletronicos.md) | 261 | 13 |
| 97 | [Histórias do 3D nos Jogos](colecoes/14-a-imagem-o-som-e-os-jogos/historias-do-3d-nos-jogos.md) | 71 | 14 |
| 98 | [Histórias dos Motores de Jogos](colecoes/14-a-imagem-o-som-e-os-jogos/historias-dos-motores-de-jogos.md) | 97 | 15 |

</details>

<details>
<summary><strong>Coleção 15 · Os negócios</strong> (6 sagas, 209 volumes)</summary>

[README da coleção](colecoes/15-os-negocios/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 99 | [Histórias dos Programas de Escritório](colecoes/15-os-negocios/historias-dos-programas-de-escritorio.md) | 39 | 1 |
| 100 | [Histórias dos Sistemas de Gestão](colecoes/15-os-negocios/historias-dos-sistemas-de-gestao.md) | 28 | 2 |
| 101 | [Histórias da Computação nas Finanças](colecoes/15-os-negocios/historias-da-computacao-nas-financas.md) | 48 | 3 |
| 102 | [Histórias das Moedas Digitais](colecoes/15-os-negocios/historias-das-moedas-digitais.md) | 48 | 4 |
| 103 | [Histórias da Automação Comercial](colecoes/15-os-negocios/historias-da-automacao-comercial.md) | 18 | 5 |
| 104 | [Histórias do Comércio Eletrônico](colecoes/15-os-negocios/historias-do-comercio-eletronico.md) | 28 | 6 |

</details>

<details>
<summary><strong>Coleção 16 · A indústria, o governo e a saúde</strong> (6 sagas, 148 volumes)</summary>

[README da coleção](colecoes/16-a-industria-o-governo-e-a-saude/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 105 | [Histórias da Automação Industrial](colecoes/16-a-industria-o-governo-e-a-saude/historias-da-automacao-industrial.md) | 23 | 1 |
| 106 | [Histórias da Computação nos Transportes](colecoes/16-a-industria-o-governo-e-a-saude/historias-da-computacao-nos-transportes.md) | 28 | 2 |
| 107 | [Histórias da Computação no Espaço](colecoes/16-a-industria-o-governo-e-a-saude/historias-da-computacao-no-espaco.md) | 17 | 3 |
| 108 | [Histórias da Computação Militar](colecoes/16-a-industria-o-governo-e-a-saude/historias-da-computacao-militar.md) | 20 | 4 |
| 109 | [Histórias da Computação no Governo](colecoes/16-a-industria-o-governo-e-a-saude/historias-da-computacao-no-governo.md) | 30 | 5 |
| 110 | [Histórias da Computação na Saúde](colecoes/16-a-industria-o-governo-e-a-saude/historias-da-computacao-na-saude.md) | 30 | 6 |

</details>

<details>
<summary><strong>Coleção 17 · A ciência e o ensino</strong> (5 sagas, 183 volumes)</summary>

[README da coleção](colecoes/17-a-ciencia-e-o-ensino/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 111 | [Histórias do Software Científico](colecoes/17-a-ciencia-e-o-ensino/historias-do-software-cientifico.md) | 40 | 1 |
| 112 | [Histórias da Computação na Ciência](colecoes/17-a-ciencia-e-o-ensino/historias-da-computacao-na-ciencia.md) | 37 | 2 |
| 113 | [Histórias da Bioinformática](colecoes/17-a-ciencia-e-o-ensino/historias-da-bioinformatica.md) | 38 | 3 |
| 114 | [Histórias do Computador na Educação](colecoes/17-a-ciencia-e-o-ensino/historias-do-computador-na-educacao.md) | 34 | 4 |
| 115 | [Histórias do Ensino da Computação](colecoes/17-a-ciencia-e-o-ensino/historias-do-ensino-da-computacao.md) | 34 | 5 |

</details>

<details>
<summary><strong>Coleção 18 · O dia a dia</strong> (3 sagas, 122 volumes)</summary>

[README da coleção](colecoes/18-o-dia-a-dia/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 116 | [Histórias dos Dispositivos Móveis](colecoes/18-o-dia-a-dia/historias-dos-dispositivos-moveis.md) | 53 | 1 |
| 117 | [Histórias dos Aparelhos Digitais de Casa](colecoes/18-o-dia-a-dia/historias-dos-aparelhos-digitais-de-casa.md) | 37 | 2 |
| 118 | [Histórias dos Mapas Digitais](colecoes/18-o-dia-a-dia/historias-dos-mapas-digitais.md) | 32 | 3 |

</details>

<details>
<summary><strong>Coleção 19 · A sociedade e os lugares</strong> (9 sagas, 564 volumes)</summary>

[README da coleção](colecoes/19-a-sociedade-e-os-lugares/README.md)

| Saga | Nome | Volumes | Na capa |
| --- | --- | --- | --- |
| 119 | [Histórias do Software Livre](colecoes/19-a-sociedade-e-os-lugares/historias-do-software-livre.md) | 54 | 1 |
| 120 | [Histórias do Direito da Computação](colecoes/19-a-sociedade-e-os-lugares/historias-do-direito-da-computacao.md) | 40 | 2 |
| 121 | [Histórias das Falhas de Software](colecoes/19-a-sociedade-e-os-lugares/historias-das-falhas-de-software.md) | 31 | 3 |
| 122 | [Histórias da Imprensa de Computação](colecoes/19-a-sociedade-e-os-lugares/historias-da-imprensa-de-computacao.md) | 28 | 4 |
| 123 | [Histórias da Computação pelo Mundo](colecoes/19-a-sociedade-e-os-lugares/historias-da-computacao-pelo-mundo.md) | 33 | 5 |
| 124 | [Histórias das Empresas de Computação](colecoes/19-a-sociedade-e-os-lugares/historias-das-empresas-de-computacao.md) | 101 | 6 |
| 125 | [Histórias dos Laboratórios de Computação](colecoes/19-a-sociedade-e-os-lugares/historias-dos-laboratorios-de-computacao.md) | 56 | 7 |
| 126 | [Histórias das Pessoas da Computação](colecoes/19-a-sociedade-e-os-lugares/historias-das-pessoas-da-computacao.md) | 164 | 8 |
| 127 | [Histórias da Computação no Brasil](colecoes/19-a-sociedade-e-os-lugares/historias-da-computacao-no-brasil.md) | 57 | 9 |

</details>

## Situações

| Situação | Quer dizer |
| --- | --- |
| Ideia | Está na lista; nada começou |
| Aberto | Tem repositório e sessão do volume; conta no limite |
| Escrito | O Daniel aprovou a versão final |
| Publicado | Está à venda |

## Fronteiras

O que cada volume conta e o que só cita. Assunto que dois volumes disputam ganha uma linha aqui antes de qualquer um dos dois o escrever. Cada volume é citado pelo número e pelo tema, para a conferência (`conferir-sagas.sh`) acusar a fronteira que ficou para trás quando a lista mudar de ordem. O volume da saga 1 conta a ideia e como ela nasceu; a saga do assunto conta cada caso. Volume novo sobre assunto que já está numa fronteira pede reler a divisão da linha, e não só o número.

| Assunto | Um volume trata de | O outro trata de |
| --- | --- | --- |
| Nuvem | Saga 65, vol. 1 (A ideia da nuvem): a ideia de computação em nuvem; os fornecedores e os seus serviços ficam no resto da saga | Saga 1, vol. 92 (A ideia de sistema distribuído): a ideia de sistema distribuído |
| Contêineres | Saga 64, vol. 13 (Docker): a imagem e o contêiner | Saga 64, vol. 22 (Kubernetes) e vol. 28 (GKE e o Kubernetes gerenciado): a orquestração, no primeiro, e o serviço gerenciado, no segundo |
| Dados | Saga 1, vol. 80 (A ideia de banco de dados): a ideia e os modelos de dados | Saga 21, vol. 40 (SQL): a linguagem SQL |
| Bancos de dados | Saga 1, vol. 80 (A ideia de banco de dados): a ideia e os modelos de dados | Saga 40: cada banco de dados e cada modelo em detalhe |
| Objetos e tabelas | Saga 60, vol. 14 (Hibernate): o mapeamento entre objetos e tabelas | Saga 1, vol. 80 (A ideia de banco de dados): só cita esse mapeamento |
| Algoritmos e estruturas de dados | Saga 1, vol. 59 (Algoritmos): as técnicas e o custo de cada uma | Saga 1, vol. 66 (Estruturas de dados): como os dados são organizados na memória |
| Cada algoritmo | Saga 1, vol. 59 (Algoritmos): a visão geral das técnicas | Saga 3: cada algoritmo em detalhe |
| Cada estrutura de dados | Saga 1, vol. 66 (Estruturas de dados): a visão geral | Saga 4: cada estrutura em detalhe |
| O que se pode calcular | Saga 1, vol. 51 (A máquina de Turing) e vol. 52 (O problema da parada): o que uma máquina consegue ou não calcular | Saga 2, vol. 17 (A pergunta P contra NP): quanto custa calcular |
| Compiladores | Saga 1, vol. 64 (Compiladores): como se traduz um programa | Saga 21: cada linguagem só cita o seu, salvo o vol. 94 (C#), que mostra o Roslyn (linha "Roslyn") |
| Cada compilador | Saga 1, vol. 64 (Compiladores): como se traduz um programa | Saga 22: a história de cada compilador |
| Comutação de pacotes e ARPANET | Saga 1, vol. 74 (A ideia de rede): a ideia da comutação de pacotes | Saga 46, vol. 2 (ARPANET): a rede construída com ela |
| ARPANET e internet | Saga 46, vol. 2 (ARPANET): a rede até a chegada do TCP/IP | Saga 1, vol. 90 (A internet): a internet como um todo, do TCP/IP em diante |
| Internet e TCP/IP | Saga 1, vol. 90 (A internet): só apresenta o TCP/IP | Saga 47, vol. 5 (TCP) e vol. 12 (A virada para o TCP/IP): o protocolo, no primeiro, e a troca de protocolo da ARPANET, no segundo |
| Invenção da web | Saga 49, vol. 1 (A invenção da web): Berners-Lee e a proposta da web; o HTTP, o HTML e os navegadores são contados à parte | Saga 1, vol. 90 (A internet): só cita a web como o uso que popularizou a rede |
| Primeiros computadores | Saga 1, vol. 56 (Os primeiros computadores): como surgiram, vistos em conjunto, e quem os construiu | Saga 1, vol. 57 (Arquitetura de computadores): o modelo do programa guardado na memória e o que veio dele |
| Cada computador | Saga 1, vol. 56 (Os primeiros computadores): como surgiram, vistos em conjunto, e quem os construiu | Saga 7: cada máquina em detalhe |
| Arquitetura e máquinas | Saga 1, vol. 57 (Arquitetura de computadores): a arquitetura | Saga 7, vol. 39 (System/360): a máquina como plataforma |
| Processador e máquinas | Saga 1, vol. 88 (A ideia de microprocessador): o processador | Saga 9, vol. 18 (IBM PC) e vol. 29 (Macintosh): cada máquina como plataforma |
| Sistemas | Saga 1, vol. 68 (A ideia de sistema operacional): como um sistema operacional funciona | Saga 19, vol. 14 (Unix), vol. 28 (Mac OS clássico), vol. 29 (Windows 1.0) e vol. 41 (Linux): a história de cada sistema |
| C e Unix | Saga 21, vol. 36 (C): a linguagem | Saga 19, vol. 14 (Unix): o sistema e a sua reescrita em C |
| Shell e Unix | Saga 21, vol. 35 (O shell de Thompson): a linguagem de comandos do primeiro Unix | Saga 19, vol. 14 (Unix): só cita o shell como parte do sistema |
| Inteligência artificial | Saga 1, vol. 67 (A ideia de inteligência artificial): a ideia e o nascimento da área | Saga 73: a área inteira, técnica por técnica |
| IA generativa | Saga 73: as técnicas, com a geração de imagem | Saga 74: os modelos de linguagem |
| Ferramentas de inteligência artificial | Saga 73: a técnica | Saga 75, vol. 32 (TensorFlow) e vol. 33 (PyTorch): a ferramenta |
| Interface como produto | Saga 1, vol. 73 (Interação humano-computador): a interação | Saga 9, vol. 29 (Macintosh): a interface gráfica como produto |
| Imagem e motor de jogos | Saga 1, vol. 79 (Computação gráfica): a imagem | Saga 98, vol. 55 (Unity): o motor de jogos |
| Smalltalk e MVC | Saga 21, vol. 37 (Smalltalk): a linguagem e os objetos como modo de programar | Saga 35, vol. 3 (MVC): o padrão, do Smalltalk à web |
| Interface gráfica da Xerox | Saga 1, vol. 89 (A interface gráfica): a invenção da interface gráfica no Xerox PARC | Saga 21, vol. 37 (Smalltalk): só cita a interface em que a linguagem nasceu |
| JavaScript | Saga 21, vol. 89 (JavaScript): a linguagem | Saga 23, vol. 44 (V8) e vol. 47 (Node.js): o motor, no primeiro, e o servidor, no segundo |
| JavaScript e navegador | Saga 21, vol. 89 (JavaScript): a linguagem | Saga 50, vol. 6 (Netscape): o navegador em que ela nasceu |
| Linguagens de celular | Saga 21, vol. 61 (Objective-C), vol. 110 (Kotlin) e vol. 118 (Swift): a linguagem | Saga 19, vol. 78 (iOS) e vol. 79 (Android): a plataforma que a adotou |
| Computação ubíqua e móvel | Saga 1, vol. 94 (A computação ubíqua): a ideia do computador que some no ambiente | Saga 116: os aparelhos móveis, do Dynabook em diante |
| Ruby e Rails | Saga 21, vol. 90 (Ruby): a linguagem | Saga 60, vol. 20 (Ruby on Rails): o framework que a adotou |
| Dart e Flutter | Saga 21, vol. 111 (Dart): a linguagem | Saga 59, vol. 34 (Flutter): o framework que a adotou |
| Java | Saga 21, vol. 87 (Java): a linguagem | Saga 23, vol. 16 (Plataforma Java): a plataforma |
| C# e .NET | Saga 21, vol. 94 (C#): a linguagem | Saga 23, vol. 28 (.NET): a plataforma |
| Roslyn | Saga 21, vol. 94 (C#): o compilador por dentro | Saga 22, vol. 56 (Roslyn): a história do projeto; o funcionamento, só cita |
| Roslyn e .NET | Saga 22, vol. 56 (Roslyn): a história do projeto | Saga 23, vol. 28 (.NET): só como marco da abertura do .NET |
| CLR e DLR | Saga 23, vol. 28 (.NET): como funcionam | Saga 21, vol. 94 (C#): só remissão |
| Git | Saga 30, vol. 24 (Git): a ferramenta | Saga 1, vol. 84 (Engenharia de software): o controle de versão como prática |
| Git e GitHub | Saga 30, vol. 24 (Git): a ferramenta | Saga 31, vol. 16 (GitHub): o serviço |
| Git e Linux | Saga 30, vol. 24 (Git): como o Git nasceu e cresceu | Saga 19, vol. 41 (Linux): só cita que ele nasceu para o kernel |
| Purdue | Saga 1, vol. 76 (A ciência da computação como disciplina): como a área virou disciplina | Saga 115, vol. 5 (O primeiro departamento de ciência da computação): a história do departamento |
| Contagem e ábaco | Saga 1, vol. 1 (Contagem e sistemas de numeração): como se conta e se escreve o número | Saga 1, vol. 2 (O ábaco): o instrumento e o cálculo com ele |
| Zero | Saga 1, vol. 1 (Contagem e sistemas de numeração): só o cita, como parte do sistema posicional | Saga 1, vol. 6 (O zero): do sinal de casa vazia ao número |
| Algarismos indo-arábicos | Saga 1, vol. 1 (Contagem e sistemas de numeração): como nasceram na Índia | Saga 1, vol. 9 (Os algarismos indo-arábicos na Europa: o "Liber Abaci", de Fibonacci): a chegada à Europa |
| Algarismos indianos no mundo islâmico | Saga 1, vol. 7 (Al-Khwarizmi e a álgebra): como chegaram ao mundo islâmico e foram usados nele | Saga 1, vol. 1 (Contagem e sistemas de numeração) e vol. 9 (Os algarismos indo-arábicos na Europa: o "Liber Abaci", de Fibonacci): só citam a passagem; o primeiro termina na Índia, e o segundo começa na chegada à Europa |
| Binário | Saga 1, vol. 1 (Contagem e sistemas de numeração): a ideia de base; só cita o binário | Saga 1, vol. 17 (O sistema binário de Leibniz): o sistema binário |

## Assuntos sem volume próprio

Assunto grande que não ganha livro: diz em que volume ele entra, para a sessão desse volume o planejar.

| Assunto | Onde entra |
| --- | --- |

Nenhum por enquanto.

## Capa

A capa de todo volume segue o mesmo desenho, que o Daniel escolheu em 30/12/2026 (#431): fundo na cor da coleção, título grande, um desenho do assunto e o selo com o número do volume. O C# e o .NET também passam para ele, cada um por uma tarefa do seu repositório.

| Parte | Como é |
| --- | --- |
| Fundo | A cor da coleção, igual em todos os livros dela e em todas as peças |
| Coleção | No alto: "COLEÇÃO", o número, dois-pontos e o nome, como em "COLEÇÃO 1: A ORIGEM"; o nome longo sai em duas linhas, que o próprio script separa |
| Título e subtítulo | Iguais aos da especificação aprovada, que os dados da KDP repetem depois. O subtítulo é próprio de cada livro e diz de onde a história parte e aonde chega, na forma "Do... ao..." |
| Desenho | No centro, próprio de cada livro e ligado ao assunto dele |
| Selo | À direita, acima do desenho, com "VOL." e o número do volume. Fica de fora até o Daniel confirmar o número daquele livro |
| Saga | Embaixo, acima do nome do autor: "SAGA", o número da coluna "Na capa", dois-pontos e o nome da saga |

**As sete peças,** que o `gerar-capa.sh` grava na pasta do volume, as cinco do livro impresso só depois de o número de páginas ser conhecido:

| Peça | Arquivo | Para que serve |
| --- | --- | --- |
| Capa digital | `capa.jpg` | Vai ao painel da KDP e abre o PDF |
| Contracapa digital | `contracapa.jpg` | Última página do EPUB e do PDF |
| Frente impressa | `impressa-frente.jpg` | Mostrar como fica a frente, já cortada |
| Lombada | `impressa-lombada.jpg` | Mostrar como fica a lombada |
| Contracapa impressa | `impressa-contracapa.jpg` | Mostrar como fica a contracapa, com o lugar do código de barras |
| Capa aberta | `impressa-aberta.pdf` | O arquivo que vai à KDP para o livro impresso: contracapa, lombada e frente numa folha só, com a sangria |
| Capa aberta com as linhas | `impressa-aberta-linhas.jpg` | Só para conferir: as dobras em azul, o corte em vermelho e o lugar do código de barras, com o nome escrito nele. Nunca vai à KDP |

**A cor de cada coleção,** aprovada pelo Daniel em 30/12/2026, vai no `FUNDO` do `dados.env`. Cor de coleção nova tem contraste de pelo menos 4,5 para 1 com o texto claro da capa, `#f1e3bd`, e entra também na imagem, `paleta-das-colecoes.svg`:

![Paleta das 19 coleções: um quadro para cada uma, na cor dela, com o número, o nome e o código da cor, os mesmos da tabela abaixo](paleta-das-colecoes.svg)

| Coleção | Nome | Cor |
| --- | --- | --- |
| 1 | A origem | `#17120b` |
| 2 | A teoria e os algoritmos | `#546a4c` |
| 3 | A máquina | `#7e5a48` |
| 4 | O sistema e as linguagens | `#43256b` |
| 5 | As ferramentas de quem programa | `#485418` |
| 6 | O projeto de software | `#003030` |
| 7 | Os dados e os formatos | `#343438` |
| 8 | As redes e a internet | `#3c609c` |
| 9 | Os frameworks | `#540c18` |
| 10 | A nuvem e a operação | `#006c78` |
| 11 | A segurança | `#a82418` |
| 12 | A inteligência artificial e os robôs | `#0c6c54` |
| 13 | A pessoa e o computador | `#9e4c00` |
| 14 | A imagem, o som e os jogos | `#6c1c4c` |
| 15 | Os negócios | `#182400` |
| 16 | A indústria, o governo e a saúde | `#666666` |
| 17 | A ciência e o ensino | `#002448` |
| 18 | O dia a dia | `#786024` |
| 19 | A sociedade e os lugares | `#3c2400` |

**O desenho:** quem desenha é a sessão do livro, e o Daniel aprova antes de a capa valer (decisão dele em 30/12/2026). Ele vai no `desenho.svg` da pasta do volume, só com os elementos, sem a marca `<svg>`, numa área de 1000 de largura por 800 de altura, que o modelo põe no lugar em todas as peças. Para o traço ser o mesmo em todos os livros:

- formas simples e poucas, que se reconhecem na miniatura da loja, sem sombra, degradê nem textura;
- contorno de 14 de espessura, de 6 a 10 no detalhe e até 48 na peça principal. A espessura vai escrita em cada elemento; as pontas arredondadas o modelo já dá;
- a cor clara `#f1e3bd` no que é principal, `#cdb37c` no que é secundário e `#2a2013` no que fica por cima das duas; nenhuma outra;
- objeto da época e do jeito que o livro conta. Letra só quando ela é o próprio assunto, como o nome de um produto escrito no aparelho.

A sessão mostra ao Daniel a capa inteira, também em miniatura, e não só o desenho.

**Gerar:** o livro novo já traz, em `codigos-fontes/capa/`, o `gerar-capa.sh`, os três modelos (`modelo.svg`, `modelo-da-contracapa.svg` e `modelo-da-capa-aberta.svg`), a fonte Source Serif 4 com a licença, em `fontes/`, e a pasta `volume-N/`, com um `dados.env` por preencher. Trocar o N da pasta pelo número do volume na lista, mesmo sem confirmação, preencher o `dados.env`, pôr o `desenho.svg` ao lado dele e rodar `sh codigos-fontes/capa/gerar-capa.sh volume-N`, que só funciona no macOS. No livro que nasceu antes da v2.47.0, copiar esses arquivos da mesma pasta do modelo de livro, `codigos-fontes/plugins/base/modelos/livro/quarto/`. O `dados.env` traz uma linha para cada dado, como `FUNDO="#17120b"`:

| Dado | O que é |
| --- | --- |
| `COLECAO_NUMERO` e `LINHA_TOPO` | O número e o nome da coleção, este em maiúsculas |
| `SAGA_NUMERO` e `SAGA` | O número da coluna "Na capa" e o nome da saga, este em maiúsculas |
| `VOLUME` | Só o número do volume, ou um espaço até ele ser confirmado |
| `TITULO_1` e `TITULO_2` | As duas linhas do título; o de uma linha vai em `TITULO_2` |
| `APOIO` e `APOIO_2` | As duas linhas do subtítulo, com até 33 letras cada uma |
| `AUTOR` e `FUNDO` | O nome do autor em maiúsculas e a cor da coleção |
| `CONTRA_TITULO_1` e `CONTRA_TITULO_2` | A chamada da contracapa, com até 29 letras em cada linha |
| `CONTRA_TEXTO_1` e `CONTRA_TEXTO_2` | Os dois parágrafos da contracapa, cada um numa linha só: o script quebra as linhas e recusa mais de 10 ao todo |
| `PAGINAS` | O número de páginas do livro impresso, que é o do PDF menos a da capa e a da contracapa, ou um espaço até ele ser conhecido |
| `TAMANHO_TITULO` e `TAMANHO_SAGA` | O tamanho das letras, pela tabela abaixo |

O dado que sobra leva um espaço (`" "`), como a segunda linha do subtítulo curto. Todo livro tem título e subtítulo, e o script recusa a capa sem um dos dois. O texto da contracapa só afirma o que está no livro.

| Letras na linha mais longa, contando os espaços | Tamanho |
| --- | --- |
| Título: até 10 | `TAMANHO_TITULO="240"` |
| Título: de 11 a 13 | `TAMANHO_TITULO="200"` |
| Título: de 14 a 17 | `TAMANHO_TITULO="150"` |
| Título: de 18 a 22 | `TAMANHO_TITULO="125"` |
| Título: de 23 a 26 | `TAMANHO_TITULO="105"` |
| Saga: até 40 | `TAMANHO_SAGA="42"` |
| Saga: de 41 a 48 | `TAMANHO_SAGA="34"` |
| Saga: de 49 a 56 | `TAMANHO_SAGA="28"` |

A largura muda de letra para letra, e a tabela é o ponto de partida: abrir a imagem gerada, também em miniatura, e, se um texto chegar a menos de 100 pixels da borda, usar o tamanho seguinte da tabela; se o título deixar mais de 300 pixels livres de cada lado, tentar o anterior. Na saga, contar só o nome, sem "SAGA" nem o número. Título com linha de mais de 26 letras é dividido de outro jeito entre as duas linhas; se ainda não couber, mostrar ao Daniel. Conferir também, na capa digital e na frente impressa, que o selo não encosta no subtítulo nem no desenho, que o desenho não encosta no nome da saga e que o acento da primeira linha do título não encosta no fio de cima.

**No livro impresso:** as peças são em A5 (14,8 por 21 cm), em papel creme (decisão do Daniel em 30/12/2026), e só saem com o `PAGINAS` preenchido. A largura da lombada sai dele: mudou o número de páginas, gerar de novo. O título e o autor só entram na lombada quando cabem com a folga e o tamanho de letra que a KDP pede, o que acontece a partir de 94 páginas; o selo da lombada, a partir de 190, e só com o número do volume confirmado. O retângulo branco da contracapa fica vazio, porque é a KDP que põe o código de barras nele. As medidas são as da ajuda da KDP em 30/12/2026, em [criar a capa](https://kdp.amazon.com/en_US/help/topic/G201953020), [regras do envio](https://kdp.amazon.com/en_US/help/topic/G201857950) e [código de barras](https://kdp.amazon.com/en_US/help/topic/G5HDYGP4BXLX4RUW): conferi-las antes de enviar. O A5 só está na lista de tamanhos do site do Japão; nos outros, ele entra como [tamanho personalizado](https://kdp.amazon.com/en_US/help/topic/G201834180).

**No PDF e no EPUB:** o `_quarto.yml` do modelo de livro já abre o PDF com a capa em página inteira, antes da folha de rosto, e termina o PDF e o EPUB com a contracapa. Em cada livro, trocar nele os caminhos `capa/volume-N/capa.jpg` e `capa/volume-N/contracapa.jpg`, este em dois lugares, e a cor `fundocapa`, que é a da coleção, escrita sem o `#`: a página A5 é mais larga que a capa, e essa cor cobre as sobras dos lados. Sem o arquivo, o livro sai sem a capa ou sem a contracapa, e um caminho errado não dá aviso: abrir os dois e conferir a primeira e a última página. A contracapa digital é mais larga que a capa (1920 × 2560), na proporção da tela do Kindle E-reader, para enchê-la (no Tablet e no Phone sobra uma faixa branca embaixo, o que é esperado); no PDF, a página A5 corta quase 5 mm do fundo liso de cada lado. O EPUB que vai à KDP continua sem a capa dentro, mas com a contracapa. O outro, com a capa e só para ler, sai de dentro de `codigos-fontes/` do livro, com `sh <clone-do-central>/codigos-fontes/testes-de-livro/gerar-epub-com-capa.sh capa/volume-N/capa.jpg _book`.

## Tons da coleção

As figuras, os títulos, os links e as tabelas de um livro usam os cinco tons da coleção dele, da família da cor da capa e aprovados pelo Daniel em 01/01/2027 (#461). O texto corrido continua preto. O livro novo nasce com os da coleção 4, e a skill `livro-planejar-volume` os troca pelos da coleção certa. Onde cada tom entra está na tabela "Tons do livro" do `PADROES.md` do livro.

| Coleção | Nome | Texto | Rótulo | Desenho | Apoio | Fundo |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | A origem | `#17120b` | `#5c4010` | `#946a24` | `#cdb37c` | `#fbf5e6` |
| 2 | A teoria e os algoritmos | `#121810` | `#374c2f` | `#5f7b54` | `#acc3a3` | `#f2f8f0` |
| 3 | A máquina | `#1d140f` | `#5d3c2b` | `#93654e` | `#d7b19e` | `#fdf3ef` |
| 4 | O sistema e as linguagens | `#1f1535` | `#5b3bb0` | `#5b3bb0` | `#b794f6` | `#f5f1fd` |
| 5 | As ferramentas de quem programa | `#14180a` | `#404b0d` | `#6a7a2c` | `#b4c289` | `#f4f8ea` |
| 6 | O projeto de software | `#071a19` | `#025050` | `#0a8282` | `#7fcac9` | `#e9faf9` |
| 7 | Os dados e os formatos | `#161617` | `#444449` | `#717177` | `#bababf` | `#f5f6f7` |
| 8 | As redes e a internet | `#0d1625` | `#21437c` | `#4170bd` | `#96bcfa` | `#f1f6fe` |
| 9 | Os frameworks | `#201112` | `#6a3134` | `#a5575b` | `#e8a7a8` | `#fef3f3` |
| 10 | A nuvem e a operação | `#06191c` | `#044e57` | `#01808e` | `#7bc9d5` | `#e8fafc` |
| 11 | A segurança | `#250e0b` | `#7b1f16` | `#bd4334` | `#fe9c8d` | `#fef3f1` |
| 12 | A inteligência artificial e os robôs | `#071a14` | `#02523f` | `#098568` | `#81cdb2` | `#e9fbf4` |
| 13 | A pessoa e o computador | `#241004` | `#6c3302` | `#af5502` | `#f7a470` | `#fef3ed` |
| 14 | A imagem, o som e os jogos | `#230e19` | `#712151` | `#af4481` | `#f29bc8` | `#fff2f8` |
| 15 | Os negócios | `#13180b` | `#3a4c18` | `#637c37` | `#aec48f` | `#f3f8eb` |
| 16 | A indústria, o governo e a saúde | `#161616` | `#454545` | `#717171` | `#bababa` | `#f6f6f6` |
| 17 | A ciência e o ensino | `#0e1721` | `#22476e` | `#4474aa` | `#98beea` | `#f0f6fe` |
| 18 | O dia a dia | `#1b1508` | `#574101` | `#8c6d18` | `#d0b880` | `#fbf5e8` |
| 19 | A sociedade e os lugares | `#1d1409` | `#5f3d06` | `#956725` | `#d9b385` | `#fef4e9` |

- **De onde vieram:** os da coleção 1 são os que o livro da contagem testou nas figuras dele. Os da 4 são o roxo que os livros do C# e do .NET já usavam, com um fundo claro novo, só para os próximos livros: os dois ficam como estão (decisão do Daniel em 01/01/2027). Os outros saem da cor da capa, do escuro ao claro. Capas parecidas dão tons parecidos, como na 7 e na 16 ou na 1 e na 19.
- **Contraste:** texto e rótulo têm pelo menos 4,5 para 1 sobre o branco e sobre o fundo dos quadros. O desenho tem pelo menos 4,5 para 1 sobre o branco, porque leva número branco dentro, e 3 para 1 sobre o fundo dos quadros e sobre o preto da página escura, salvo na coleção 4, que tem 2,7 no preto. O apoio é claro demais para letra. Em toda coleção, os tons vão do escuro ao claro, na ordem da tabela; só na 4 o rótulo e o desenho são iguais. Coleção nova segue a mesma conta. A regra 91 de arquitetura confere os números e a ordem, mas não se o tom é da família da cor da capa nem se um livro trocou os dele.
- **No EPUB,** os títulos e os links usam o desenho, e não o rótulo do PDF, porque o rótulo some na página escura, e um tom claro só para o modo escuro some na branca (decisão do Daniel em 01/01/2027). O roxo da coleção 4, o de menor contraste no preto, ele já tinha conferido no modo escuro do Kindle.
- **Mudar um tom** depois de um livro da coleção ser publicado obriga a refazer as figuras dele: só com o sim do Daniel.

## Termos

Os termos que aparecem em mais de um volume. O glossário de cada livro segue as tabelas desta seção que valem para ele e acrescenta os termos que são só dele. A primeira tabela vale para todos os volumes; a de uma subseção, para os que o texto dela nomeia. "A decidir" marca o termo que dois livros já traduzem de jeitos diferentes: quem decide é o Daniel.

| Termo | Tradução ou grafia | Evitar |
| --- | --- | --- |
| SDK (*software development kit*) | kit de desenvolvimento de software | |
| DLR (*Dynamic Language Runtime*) | ambiente de execução de linguagens dinâmicas | |
| Ecma (*Ecma International*) | "Ecma" para a organização; "ECMA" só no número do padrão, como ECMA-334 | ECMA para a organização |
| CLR (*Common Language Runtime*) | ambiente comum de execução de linguagens | ambiente de execução comum de linguagens |
| COM (*Component Object Model*) | modelo de objetos componentes | modelo de objetos de componentes |

### Escrita dos números

Valem nos volumes da saga 1 que tratam da escrita dos números: "Contagem e sistemas de numeração", "O ábaco", "O zero", "Al-Khwarizmi e a álgebra", "Os algarismos indo-arábicos na Europa" e "O sistema binário de Leibniz". Em outro assunto, as mesmas palavras seguem o sentido de lá, como a cifra da criptografia.

| Termo | Sentido | Evitar |
| --- | --- | --- |
| Número | a quantidade, seja qual for a escrita | |
| Sinal | cada marca usada para escrever um número, em qualquer sistema de numeração | símbolo (para a marca que escreve um número) |
| Algarismo | cada sinal de 0 a 9 e as formas indianas de que eles vieram | dígito, cifra |
| Sistema de numeração | as regras para escrever os números | sistema numérico |
| Base | o tamanho do grupo com que se conta, seja com as próprias coisas, na fala ou na escrita; é um número inteiro de 2 em diante | base dez |
| Casa | cada lugar em que se escreve uma quantidade, num sistema posicional ou numa coluna maia; o valor da casa é quanto ali vale uma unidade, como 60 na segunda casa dos números babilônicos | |
| Valor da posição | quanto vale um sinal na casa em que está: o que ele vale sozinho multiplicado pelo valor da casa | valor posicional, valor relativo |
| Sistema aditivo | sistema de numeração em que o valor do número escrito é a soma dos valores dos seus sinais, e cada sinal vale sempre o mesmo, esteja onde estiver | |
| Sistema multiplicativo | sistema de numeração em que se escreve quantos há de cada grupo ao lado do sinal do grupo, com as unidades sozinhas, e se somam os valores das partes, como no chinês. O grupo de que não há nenhum não precisa ser escrito, e a quantidade 1 pode faltar ao lado do sinal do grupo | sistema híbrido |
| Sistema posicional | sistema de numeração em que o número se escreve em casas, cada casa tem um valor, e o valor de um sinal depende da casa em que ele está | notação posicional |
| Resto | o que não completa um grupo | resíduo, sobra (o substantivo; o verbo "sobrar" vale) |
| Correspondência um a um | ligação entre as coisas de dois conjuntos em que cada uma, de um lado e do outro, fica com uma, e só uma, do outro lado; o verbo é "combinar um a um" | bijeção, correspondência biunívoca |

O tamanho da base se escreve com algarismos ("base 10", "base 2"), e não por extenso.
