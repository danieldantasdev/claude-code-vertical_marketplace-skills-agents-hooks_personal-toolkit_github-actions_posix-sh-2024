# ADR015: Specs versionadas no repositório

- **Situação:** Aceito
- **Data:** 2026-12-23
- **Tarefa:** #245 (spec #237)

## Contexto

A skill `github-criar-spec` guardava a spec no corpo da issue-mãe e proibia levá-la para o repositório, porque um documento que ninguém atualiza engana a conversa seguinte. Na prática, a spec ficou longe do que descreve: quem muda o comportamento não a vê no diff, a edição da issue não passa por revisão, e a issue fechada some da vista. A produção de livros (ADR014) depende de sessões novas retomarem o trabalho pela spec, e não pela memória de uma conversa.

## Opções consideradas

1. **Manter a spec na issue-mãe:** nada a mudar, mas ela envelhece fora do repositório, sem revisão e sem que o PR a confira.
2. **Arquivo no repositório e cópia na issue-mãe:** as duas ficam à mão, mas são dois textos para a mesma ideia, e um deles fica para trás.
3. **Arquivo no repositório, e a issue-mãe só aponta para ele:** um texto só, revisado por PR e conferido como o CHANGELOG e os diagramas. Custa um PR a mais no começo da mudança grande.

## Decisão

Opção 3. A spec é um arquivo de `documentacoes/especificacoes/`, com a issue-mãe, a situação e a linha "Descreve:", que traz os caminhos que ela explica. A regra "spec concluída não vira documento" dá lugar a "mudou o comportamento, atualiza a spec no mesmo PR". O arquivo entra num PR próprio, com `Refs` à issue-mãe, e as tarefas nascem depois do merge dele.

## Consequências

- Uma conversa nova, o `implementador` e o loop autônomo leem a spec no próprio clone.
- O risco que a regra antiga evitava continua: a spec desatualizada engana. A linha "Descreve:", o item "Specs conferidas" do PR e o `revisor-de-codigo` existem para isso; nenhum teste prova que o texto ainda diz a verdade.
- Mudança grande passa a ter dois pontos de espera antes do código: a aprovação da spec e o merge dela.
- As issues-mãe antigas não são migradas: a spec delas vira arquivo só quando o comportamento que descrevem mudar.
- Num repositório público, a spec fica pública. O que não pode aparecer fica fora dela.
