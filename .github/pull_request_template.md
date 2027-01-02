## O que mudou

-

## Tarefa

Closes #

- (item da tarefa resolvido sem mudança de arquivo: o que foi conferido, como e o resultado; apagar se não houver)
- (decisão do usuário: a pergunta, se houve, a resposta, o que foi escolhido e a data; apagar se não houver)
- (item da tarefa que só se confere depois de abrir o PR: o que falta, quando e por quem; apagar se não houver)
- (conferência que fica para outra tarefa: o que falta olhar e o número dela, que já a pede no "O que fazer"; apagar se não houver)

## Como testar

-
- (o plano de QA, skill `github-planejar-qa`, e o que ele mostrou; ou `Plano de QA dispensado: motivo`, que só o mantenedor decide; ou `Plano de QA não se aplica: motivo`, se o PR não muda comportamento)
- (os casos reais a que a regra nova foi aplicada, com o esperado e o que deu, e quantos dos últimos PRs cabem, se o alcance é por tipo de arquivo ou de PR, e de qual deles saiu o ensaio, se houve um; ou que não há caso real, onde se procurou e o inventado que ficou no lugar; apagar se o diff não cria regra nem muda o que uma alcança ou manda)
- (mudanças tentadas numa cópia e o que cada uma mostrou; ou que o diff não tem condição, ressalva, exceção, filtro, saída de erro nem nada que um teste confira)
- (o ensaio que o `PADROES.md` pede e o que ele mostrou, ou a dispensa com o motivo; apagar se ele não pede)

## Revisão

- (revisão de código até o commit `...`: o que foi corrigido e, do que não foi, o porquê; ou "dispensada", com o motivo; ou "ainda não feita", e o mantenedor a faz antes do merge)

## Porta sem volta

- (o que um revert não desfaz, pelos tipos da skill `github-planejar-qa` e os exemplos do `PADROES.md`; com algo aqui, rótulo `revisão: porta sem volta`; apagar a seção se não houver)

## Checklist

- [ ] Cada item da tarefa conferido contra o diff
- [ ] A branch segue `{tipo}/{resumo}/{número-da-issue}` e os commits seguem `{tipo}({escopo}): mensagem`
- [ ] O CI passa
- [ ] O CHANGELOG.md tem a mudança em "Não lançado" (ou o PR tem o rótulo `sem changelog`)
- [ ] README, CLAUDE.md, ROADMAP e registros de decisão conferidos e atualizados
- [ ] Termos novos conferidos (o nome de cada um que o diff cria, troca ou redefine e onde está no `documentacoes/glossario.md`; sem nenhum, "nenhum")
- [ ] Textos que dizem a mesma coisa comparados (para regra ou instrução nova ou mudada, o que foi lido; sem nenhuma no diff, não se aplica)
- [ ] Specs conferidas (as de `documentacoes/especificacoes/` que descrevem o que o diff muda; sem a pasta, não se aplica)
- [ ] Diagramas conferidos (os de `documentacoes/diagramas/` que o diff toca, com a "Última conferência" atualizada e o nome de cada um; sem a pasta, não se aplica)

## Observações

-
