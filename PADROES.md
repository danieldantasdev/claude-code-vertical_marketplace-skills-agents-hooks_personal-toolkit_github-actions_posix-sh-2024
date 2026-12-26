# Padrões

As regras que o código deste repositório segue. O agente lê este arquivo antes de mudar algo, e o `revisor-de-codigo` confere o diff contra ele. Uma regra nova entra aqui quando a mesma correção aparece duas vezes (skill `github-fazer-retrospectiva`). Os termos seguem o [glossário](documentacoes/glossario.md).

## Régua de qualidade

| O que | Exigência |
| --- | --- |
| Hook, comando do `bin/` ou script de skill | Produção: teste em `testes/`, ShellCheck limpo (`sh codigos-fontes/workflows/rodar-linters.sh shellcheck`, que o teste de arquitetura também roda), mensagem de erro em português |
| Modelo de repositório (`modelos/`) | Produção: o teste de integração gera um repositório de cada modelo e confere o arquivo |
| Skill ou agente (`SKILL.md`, `agents/`) | Texto curto, com passos e regras; o teste de arquitetura confere o `name` e a `description` do cabeçalho |
| Protótipo ou experimento | Fica fora da `main`; o que sobrar dele vira tarefa |

## Scripts

- POSIX `sh`, começando por `#!/bin/sh`, sem recursos de bash. O `/bin/bash` do macOS é a versão 3.2.
- JSON lido com `jq`. Hook sem a ferramenta de que precisa falha aberto: não bloqueia nada.
- Idempotente: rodar duas vezes deixa o mesmo resultado.
- Nenhum passo manual. O que a API do GitHub não permite fica fora da skill, com o motivo no README.
- Opção nova entra com valor padrão, para não quebrar quem já usa.
- Nunca token, senha ou chave em arquivo, commit ou comando: usar o login do `gh`.
- Comando documentado escreve `${var}` antes de dois-pontos: no zsh, o shell padrão do macOS, `$var:r` é um modificador e muda o valor, mesmo entre aspas (regra 43 de arquitetura)

## Nomes e textos

- Nomes de arquivos, variáveis, funções e mensagens em português, sem acento em nomes de arquivo e de variável.
- O motivo de uma correção vai no commit e no PR, não em comentário. Comentário explica o que o código não deixa claro, como uma limitação da API.
- Documento, diagrama ou skill que cita um passo de outra skill ou de um comando o chama pelo nome ("Testes em dia", "Revisão de código"), nunca pelo número: a renumeração desatualiza a citação, como no diagrama do fluxo (PR 177). Número só vale dentro do arquivo que numera os passos. A regra 24 de arquitetura (`conferir-passo-por-nome.sh`) reprova a citação por número (no singular e no plural, com o nome da skill ou do comando entre crases ou depois da palavra "skill" ou "comando") nos `.md` e `.sh` de skills, modelos, documentação e testes, mais README, ROADMAP e este arquivo; fora dela ficam o CHANGELOG (histórico) e os `.yml`.
- Skill ou agente novo entra, no mesmo PR, na tabela do diagrama [quem chama cada skill e cada agente](documentacoes/diagramas/processos/quem-chama-cada-skill-e-agente.md), com quem o chama ou com a tarefa que o liga. O que ninguém chama não é usado: nas conversas guardadas até 23/12/2026, o `implementador` e a `codigo-diagnosticar-erro` nunca tinham entrado; a `github-planejar-qa`, citada fora dos passos, também não. A regra 45 de arquitetura (`conferir-chamadas.sh`) confere a tabela; se a citação manda mesmo usar, ou só menciona, a leitura diz.
- Texto que descreve regra de terceiro (Amazon, KDP, GitHub) manda conferir a regra atual na fonte, com o link, e não a afirma como fato: a regra muda, e o texto vira informação errada (avisos e diagramas da v2.21.0).
- Mudança que faz um modelo (`modelos/`) trazer algo pronto confere, no mesmo PR, `lista-do-que-mudar/*.txt` e o `CLAUDE.md` do modelo: o que já vem pronto sai da lista e entra no `CLAUDE.md`, senão quem usa o modelo refaz o que já existe (PRs 187 e 192).
- Item de CHANGELOG, README ou comentário de código diz só o que a mudança faz hoje: não promete "na tarefa seguinte" nem "em breve", porque o PR seguinte pode ser o último e a frase fica falsa (PRs 195 e 196).
- Mudança que troca um nome, um gatilho, o número de uma regra ou uma lista busca o termo antigo (`grep -rn`) no README, nos diagramas, no ROADMAP e nas descrições de input dos workflows, e atualiza o que ainda o cita: texto que diz o que valia antes engana quem lê (PRs 196 e 202).
- Exceção ou dispensa nova, ou alargada, numa regra é procurada no repositório inteiro, nos outros textos que dizem a mesma regra (como `PADROES.md`, skills, agentes, modelos de repositório, testes, README, glossário, diagramas e registros de decisão), e o texto que ela contradiz é ajustado no mesmo PR: uma dispensa mais larga que a regra e uma exceção que desmentia outros pontos da skill só apareceram na revisão (PRs 302 e 303). Como conferir: para cada exceção ou dispensa que o diff cria ou alarga, o `revisor-de-codigo` busca no repositório as palavras da regra; a busca não vê o texto que diz a mesma regra com outras palavras.

## GitHub

- Tarefa e PR sempre têm milestone `vX.Y.Z · Tema`. O CI confere (`modelo-changelog.yml`, job `milestone`): neste repositório a falta é erro; nos repositórios gerados, aviso, até a regra apertar.
- Mudança grande tem a spec num arquivo de `documentacoes/especificacoes/` (skill `github-criar-spec`), para o qual a issue-mãe aponta. Mudou o comportamento que uma spec descreve: o mesmo PR atualiza a spec. A regra 41 de arquitetura (`conferir-specs.sh`) confere o cabeçalho e as seções e, na spec `em vigor`, se cada caminho de "Descreve" existe; se o texto ainda é verdade, só a leitura diz.
- O modelo de repositório só passa a um workflow do central uma entrada que a tag principal já tem: o GitHub recusa a entrada desconhecida, e o CI do repositório novo não arranca (PRs 266 e 276). Se a entrada é nova, o PR diz que o repositório novo espera a versão. Como conferir: `git fetch -f --tags origin` e procurar a entrada em `git show v2:.github/workflows/<workflow>.yml`, com a tag principal atual no lugar de `v2`.
- Todo PR passa pelo `revisor-de-codigo` antes de abrir (o do loop autônomo, o do Dependabot e o de quem contribui de fora, antes do merge), salvo mudança mínima, e a seção "Revisão" diz o commit revisado e o destino dos achados, ou a dispensa e o motivo (skill `github-criar-pr`, "Revisão de código"). A revisão do PR 247 achou contradições que os testes e o CI não pegam.

## Skills e agentes

- Toda repetição de verificação ou de revisão escrita em skill ou agente diz quando para: quantas leituras são feitas e quem decide o que sobrar. Sem isso, um capítulo de duas páginas pediu 16 rodadas de agentes (PR 278). Como conferir: o `revisor-de-codigo` lê, em cada "de novo", "outra vez" ou "repetir" do diff, o limite e quem decide.
- Toda condição "ligar quando X", em modelo de repositório, skill ou `PADROES.md` de modelo, tem um teste que cria X e mostra a conferência passando: condição escrita sem o teste reprovava quem a seguia (PR 265). Como conferir: o caso de `testes/integracoes/testar-criar-repositorio.sh` que segue o "quando ligar" ao pé da letra, e o mesmo para condição nova.

## Testes

- Comportamento novo ou corrigido ganha um caso de teste na pasta certa: `unitarios/` (uma parte isolada, com entrada simulada), `integracoes/` (partes juntas) ou `arquiteturas/` (regras de organização).
- O teste prova o comportamento pela interface (opções e saída do comando), não repete o código.
- Lógica de passo de workflow (um `run:` com mais de uma condição: `if`, `elif`, `while`, `case`, `&&` ou `||`) não fica só no YAML, testada por `grep`: vai para um script em `codigos-fontes/` testado pela interface, ou tem um teste que extrai o passo do YAML e o executa com as ferramentas simuladas, como `testar-conferencia-formatos-modelo.sh` e `testar-epubcheck-modelo.sh`.
- A regra 19 de arquitetura (`conferir-passos-de-workflow.sh`) reprova o passo com mais de uma condição que nenhum `testar-*-modelo.sh` exercita; passo novo com lógica leva o teste no mesmo PR.
- Hook que reconhece um comando (como `bloquear-push-na-main.sh`) leva, em `testes/unitarios/testar-hooks.sh`, um caso de bloqueio e um de aceite para cada família de forma, e não só para a forma que motivou a correção: (1) prefixos antes do comando (`env`, `sudo`, `if`, `for`, `$(...)`, `sh -c`, `xargs`, caminho absoluto); (2) o que vem depois do último argumento (`;`, `|`, `&&`, `||`, aspas, parêntese); (3) heredoc, que só grava texto e não vale como chamada, a menos que um shell o leia. O teste do defeito é escrito antes da correção e falha no hook antigo.
- A expressão do hook casa por argumento ancorado (separador ou início antes, separador ou fim depois), e não por pedaço solto do comando inteiro. O caso de aceite traz o mesmo texto em outro lugar (`gh api ... --jq .deleted` ao lado de `DELETE`; `--push-option="main page"` ao lado de `main`). O texto entre aspas que traga o comando completo é um limite conhecido, documentado na legenda do diagrama `hooks-por-momento`.
- Teste de passo de workflow que simula ferramentas prova também a falha: cada ferramenta simulada tem um modo de falha, e o caso de defeito mostra que o passo falha por causa dela, sem que um comando seguinte (como o `cp` depois do `quarto`) esconda o resultado. As entradas do passo ganham caso de caminho com espaço, de valor vazio e de valor que não é o esperado (`talvez` no lugar de `true`), como em `testar-gerar-formatos-modelo.sh`. A regra das formas de comando, acima, cobre o texto que o hook lê; esta cobre o resultado das ferramentas.
- Teste que simula um registro ou uma entrada do Claude Code (linha da conversa guardada, entrada de hook) copia a forma de um real, com o conteúdo trocado por um exemplo neutro, e o PR diz em "Como testar" de onde ela veio e a versão do Claude Code. Forma inventada aprova o código errado: o teste do `avisar-skill-nao-chamada` passava, e o hook não reconhecia a skill chamada com a barra (PR 312). Como conferir: o `revisor-de-codigo` compara a forma simulada com um registro real da máquina e, sem um, diz que não conferiu.
- Antes do PR, muda-se numa cópia o que foi mudado (tirar uma aspa, trocar `|| exit 1` por `|| true`, trocar uma opção) e confere-se que o teste cai, com pelo menos uma mudança para cada condição, filtro e saída de erro; o que não cai é caso que falta, como o `revisor-de-codigo` fez nos testes da v2.16.1 (PR 137). Escolhidas sem esse critério, elas deixaram passar testes que aprovavam o código errado (PRs 291, 292 e 293). Cada alternativa (`a|b`, `[bB]`) e cada parte opcional (`-?`) de uma expressão regular, e cada padrão de um `case`, conta como uma condição. Sem isso, dez delas passaram até a hora do merge (PR 312). Em texto que alguém segue (instrução de skill ou de agente, ou regra), as mudanças saem da instrução, e não da lista de frases que o teste procura: cada condição, ressalva e exceção é negada ou retirada numa cópia, mesmo que o teste não a procure. Escolhidas pelas frases do teste, deixaram passar o que ele não cobria (PRs 302 e 303). O PR lista as mudanças tentadas e o que cada uma mostrou. Como conferir: antes do merge, quem mescla compara essa lista, em "Como testar", com as condições, os filtros e as saídas de erro do diff, com a opção, o valor ou a frase que um teste confere e, em texto, com as da instrução.
- Teste de correção ou de regra nova roda o comando como está documentado (do mesmo diretório e com os mesmos argumentos do README e do `CLAUDE.md`) e se prova contra o código antigo: falha antes da correção e passa depois (`git show HEAD:arquivo` numa cópia). Teste que passa com o código quebrado não protege nada: o teste do `gerar-capa.sh` rodava só de outro diretório e deixou passar o defeito da v2.24.0 (PRs 201, 202 e 206).
- Conferência ou filtro novo leva, além do caso que pega, o caso parecido que não pode pegar (a referência certa ao lado da errada, o caminho que só se parece com o excluído): sem ele, o teste passa com a condição larga demais.
- Teste de script roda também com o dash, o `sh` do CI do Linux, antes do PR: `dash testes/unitarios/testar-x.sh`, e com o dash no lugar do `sh` no PATH para o script que o teste chama. O `echo` do dash interpreta a barra invertida do texto (`\t`, `\n`, `\\`), e o teste que só passou no `sh` do macOS reprovou no CI do PR 143 (caminho com tab, aspas e barra invertida). A ferramenta simulada grava o que recebeu com `printf '%s\n'`, nunca com `echo`, quando o texto traz caminho ou entrada livre. A regra 20 de arquitetura (`conferir-echo-de-argumentos.sh`) reprova o teste que grava argumento com `echo`.
- Teste de arquitetura com `awk` ou `grep` que interpreta YAML ganha um script próprio com caso de teste de acerto e de defeito em `testes/unitarios/`, como `testar-conferir-passos-de-workflow.sh`.
- Teste de estrutura que confere uma linha ou frase limita a busca à seção do arquivo que a deve conter (por `sed -n` entre dois títulos), e não ao arquivo inteiro. As mudanças tentadas (a regra acima) incluem a linha em outra tabela, a coluna vazia e a frase revertida; sem elas o teste passa com a linha no lugar errado, como nos PRs 163 e 168.
- Script que monta texto com `$(...)` confere os insumos (arquivos lidos, ferramentas) antes de criar qualquer coisa, e a falha de leitura não vira texto vazio. O caso de falha de uma ferramenta simulada prova a causa (a ferramenta foi chamada e nada de sucesso foi impresso), e não só o código de saída.
- Skill que muda repositório (arquivos, histórico ou configurações do GitHub), quando é nova ou muda o que faz, é ensaiada de ponta a ponta num repositório descartável antes do merge, e o PR diz em "Como testar" o que o ensaio mostrou. Teste com ferramenta simulada não substitui o ensaio: a adoção passou nos testes (PR 224) e o ensaio achou cinco falhas depois do merge. Mudança só de texto, sem efeito no que a skill faz, dispensa o ensaio, com o motivo no PR.
- Teste com `set -e` guarda o código de saída na mesma linha do comando (`s=0; comando || s=$?`, ou `comando && s=0 || s=$?`): com `$?` na linha seguinte, ou depois de `;`, o comando que falha derruba o teste antes de ele dizer o que falhou (PR 290). Como conferir: a regra 59 de arquitetura (`conferir-codigo-de-saida-e-passos.sh`) reprova o `$?` fora de `|| nome=$?` com `set -e` ativo; o que ela não vê está no cabeçalho do script.
- Teste que lê um passo de skill o acha pelo nome, e não pelo número (`sed -n '/^[0-9]*\. \*\*Nome\*\*/,/^[0-9]*\. /p'`): um passo novo no meio renumera os seguintes e obrigou a mudar 15 linhas de teste (PR 291). O nome tem de ser único na skill. Como conferir: a mesma regra 59 reprova o passo achado pelo número, com o mesmo limite; a função `exige` do teste de arquitetura reprova o nome que casa com mais de uma linha; o trecho lido direto com `sed` não passa por ela, e ali quem confere é a leitura.
- Texto que cita um teste, uma regra de arquitetura ou um script como conferência diz também o que essa conferência não vê, ou aponta onde isso está escrito: sem o limite, o texto promete mais do que ela faz (PR 293). Como conferir: o `revisor-de-codigo` olha no diff cada citação nova ou mudada, procura o limite e o confere no teste ou no script.

## Termos

- Termo novo em texto de modelo de repositório, skill ou CHANGELOG entra no `documentacoes/glossario.md` no mesmo PR, e uma ideia nunca tem dois nomes.
- "Modelo" nunca vai sozinho: diga "modelo de repositório" ou "modelo de linguagem". O glossário lista "modelo (sozinho)" como termo a evitar, e o `revisor-de-codigo` confere o diff contra ele.

## Diagramas

| Regra | Como conferir |
| --- | --- |
| O diagrama de arquitetura do projeto é Mermaid, em arquivo `.md` de `documentacoes/diagramas/<tipo>/`; as figuras do miolo dos livros seguem a seção "Estilo das figuras" do `PADROES.md` de cada livro (nos dois primeiros, o ADR002 deles) e ficam fora desta regra | `ls documentacoes/diagramas`: só as pastas de tipo (`contexto`, `conteineres`, `processos`, `sequencias`, `estados`, `dados`, `linhas-do-tempo`) e o `README.md` |
| Cada arquivo traz o título, a pergunta que o diagrama responde, o bloco Mermaid, a legenda e a linha "Última conferência: AAAA-MM-DD"; os rótulos seguem o glossário e ficam em português | A regra 8 de arquitetura (`testes-de-livro/regra-08-diagramas.sh`) confere a linha da data e o índice; ler os rótulos contra o glossário |
| Todo diagrama está no `README.md` de `documentacoes/diagramas/`, na tabela por assunto | A regra 8 de arquitetura |
| Todo bloco Mermaid renderiza na CLI do Mermaid (`mmdc`) | O passo "Diagramas Mermaid renderizam (mmdc)" do `ci.yml`, que roda `codigos-fontes/workflows/conferir-diagramas.sh`, e o job `diagramas` do `modelo-testes-livro.yml` (entrada `diagramas: true`, nos livros); rodar à mão: `sh codigos-fontes/workflows/conferir-diagramas.sh --exigir .` |
| Mudou a arquitetura ou o processo que um diagrama mostra: o mesmo PR atualiza o diagrama e a data | O item "Diagramas conferidos" do corpo do PR; o `revisor-de-codigo` lê o diff contra a lista de diagramas |

## Portas sem volta

Mudanças que não se desfazem com um revert pedem revisão atenta do Daniel e são marcadas no PR, com o rótulo `revisão: porta sem volta` e a seção "Porta sem volta". Os tipos (dados, fora do repositório, segurança e histórico) estão numa lista só, na tabela da skill `github-planejar-qa`; aqui ficam só os exemplos deste repositório: visibilidade de repositório ou de Project, licença, exclusão de dados no GitHub, tags e releases já publicados, o histórico do git e o comando `tarefas-executar` rodando de verdade.
