# Padrões

As regras que este repositório segue. O agente lê este arquivo antes de mudar algo, e o `revisor-de-codigo` confere o diff contra ele. Uma regra nova entra aqui quando a mesma correção aparece duas vezes (skill `github-fazer-retrospectiva`). Os termos seguem o [glossário](documentacoes/glossario.md).

## Régua de qualidade

| O que | Exigência |
| --- | --- |
| Código ou conteúdo que vai para a `main`, com testes automatizados | Produção: testado, revisado e coerente com o glossário |
| Código ou conteúdo que vai para a `main`, sem testes automatizados | Produção: revisado, coerente com o glossário e conferido do jeito dito na seção Regras (por exemplo, ler o texto contra o glossário ou abrir o aplicativo e percorrer o fluxo); na seção "Como testar" do PR, diz-se que a conferência foi feita |
| Protótipo ou experimento | Fica fora da `main`, numa branch própria; a decisão que ele tomou vira tarefa ou ADR, e o resto é apagado |

## Regras

(preencher: as regras de código ou de texto deste repositório e, sem testes automatizados, como o conteúdo é conferido, uma por linha, por exemplo "Todo exemplo de código roda como está escrito")

## Testes

Estas regras valem onde o repositório tem testes automatizados. Sem eles, a régua de qualidade diz como o conteúdo é conferido, e o `revisor-de-codigo` confere o diff contra essa linha.

- Comportamento novo ou corrigido ganha um caso de teste. O teste de um erro é escrito antes da correção e falha sem ela.
- O teste prova o comportamento pela interface (opções, entrada e saída), não repete o código.
- Ferramenta externa simulada no teste (como o `gh`, uma API ou o relógio) tem um modo de falha, e há um caso em que ela falha: a falha de uma ferramenta nunca vira sucesso. A entrada ganha casos de valor vazio, de caminho com espaço e de valor que não é o esperado.
- Antes do PR, muda-se o código numa cópia (tirar uma condição, trocar um erro por sucesso, trocar uma opção) e confere-se que o teste cai; o que não cai é caso que falta. Há pelo menos uma mudança tentada para cada condição, filtro e saída de erro do que foi mudado. Cada alternativa (`a|b`, `[bB]`) e cada parte opcional (`-?`) de uma expressão regular, e cada padrão de um `case`, conta como uma condição. Contam também cada opção que muda o resultado de um filtro (o `-x` e o `-F` do `grep`, o `-n 1` do `head`) e cada repetição de uma expressão regular (`+`, `*`, `{2,}`); trocar o texto procurado não vale pela opção. O PR lista as mudanças tentadas e o que cada uma mostrou. Quem tenta é o `mudancas-tentar --base origin/<branch padrão> --lista <arquivo>`, comando do plugin `base`, que também mostra as linhas de script de shell que nenhuma mudança toca; ele não vê a segunda condição de uma linha já tocada nem a condição em outra linguagem, que se procura no diff.
- Teste que confere uma linha ou frase de um arquivo limita a busca à seção que a deve conter (por `sed -n` entre dois títulos), e não ao arquivo inteiro; na cópia mudada, a linha em outra seção ou a coluna vazia faz o teste cair. A busca que prova a ausência de uma frase olha o arquivo inteiro.
- Script que monta texto com `$(...)` confere os insumos antes de criar qualquer coisa, e a falha de leitura não vira texto vazio. O caso de falha de uma ferramenta simulada prova a causa (a ferramenta foi chamada e nada de sucesso foi impresso), e não só o código de saída.

## Scripts

Estas regras valem onde o repositório tem scripts de shell.

- POSIX `sh`, começando por `#!/bin/sh`, sem recursos de bash. O `/bin/bash` do macOS é a versão 3.2.
- JSON lido com `jq`. Script de hook sem a ferramenta de que precisa falha aberto: não bloqueia nada.
- Se o script tem teste, ele roda também com o dash, o `sh` do CI do Linux, antes do PR (`dash testes/unitarios/testar-x.sh`). O `echo` do dash interpreta a barra invertida do texto, então o teste grava o que recebeu com `printf '%s\n'`, nunca com `echo`.
- Nunca token, senha ou chave em arquivo, commit ou comando: usar o login do `gh`.

## Trabalho

- Uma tarefa, um PR. Item da tarefa que não foi feito sai da tarefa e vira outra tarefa; o PR que a conclui leva `Closes #N`.
- Tarefa e PR sempre têm milestone `vX.Y.Z · Tema`.
- Todo PR passa pelo agente `revisor-de-codigo` antes de abrir (o do loop autônomo, o do Dependabot e o de quem contribui de fora, antes do merge), salvo mudança mínima, e a seção "Revisão" diz o commit revisado e o destino dos achados, ou a dispensa e o motivo (skill `github-criar-pr`, "Revisão de código").
- O mesmo PR atualiza o `CHANGELOG.md` (seção "Não lançado") e os documentos que a mudança afeta.
- Mudança grande tem a spec num arquivo de `documentacoes/especificacoes/` (skill `github-criar-spec`), para o qual a issue-mãe aponta. Mudou o comportamento que uma spec descreve: o mesmo PR atualiza a spec.
- O motivo de uma correção vai no commit e no PR, não em comentário no código. Comentário explica o que o código não deixa claro.
- Termo novo em texto, skill ou CHANGELOG entra no `documentacoes/glossario.md` no mesmo PR, e uma ideia nunca tem dois nomes.
- Documento, diagrama ou skill que cita um passo de outra skill ou de um comando o chama pelo nome, nunca pelo número: a renumeração desatualiza a citação. Número só vale dentro do arquivo que numera os passos.

## Diagramas

| Regra | Como conferir |
| --- | --- |
| O diagrama de arquitetura é Mermaid, em arquivo `.md` de `documentacoes/diagramas/<tipo>/`; só as pastas de tipo ficam ali (`contexto`, `conteineres`, `processos`, `sequencias`, `estados`, `dados`, `linhas-do-tempo`) | `ls documentacoes/diagramas` |
| Cada arquivo traz o título, a pergunta que o diagrama responde, o bloco Mermaid, a legenda e a linha "Última conferência: AAAA-MM-DD"; os rótulos seguem o glossário e ficam em português | A skill `documentacao-criar-diagramas` cria no formato; o `revisor-de-codigo` confere o diff |
| Todo diagrama está na tabela do `README.md` de `documentacoes/diagramas/`, por assunto | O `revisor-de-codigo` |
| Mudou a arquitetura ou o processo que um diagrama mostra: o mesmo PR atualiza o diagrama e a data | O `diagramas-listar --base origin/<branch padrão>`, comando do plugin `base`, lista os diagramas tocados, e o item "Diagramas conferidos" do corpo do PR traz o nome de cada um. A lista não vê o diagrama que mostra o que mudou e não cita o caminho na linha "Descreve:", nem se o desenho está certo |

## Portas sem volta

Mudanças que não se desfazem com um revert pedem revisão atenta e são marcadas no PR, com o rótulo `revisão: porta sem volta` e a seção "Porta sem volta". Os tipos estão na tabela da skill `github-planejar-qa`; aqui ficam só os exemplos deste repositório (preencher; por exemplo: migração de dados, publicação de uma versão ou de um livro). A publicação da versão que o fechamento dispara é marcada nele, pela skill `github-mesclar-pr`, e o pedido de merge dado sabendo que publica vale como a leitura.
