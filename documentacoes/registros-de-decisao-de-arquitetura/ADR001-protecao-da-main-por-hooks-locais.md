# ADR001: proteção da main por hooks locais

- **Situação:** Aceito
- **Data:** 2026-12-11
- **Tarefa:** #1

## Contexto

Toda mudança deve entrar na `main` por PR. A conta é GitHub Free e os repositórios são privados, e nesse plano o GitHub não aplica ruleset nem proteção de branch em repositório privado.

## Opções consideradas

1. **Assinar o GitHub Pro:** a proteção passa a valer no servidor, mas tem custo mensal.
2. **Tornar os repositórios públicos:** a proteção funciona de graça, mas expõe o conteúdo dos livros e do kit.
3. **Hooks locais:** um `pre-push` versionado em `.githooks/` e um hook do Claude bloqueiam envio direto, envio forçado e exclusão da `main`. Sem custo, mas só valem nas máquinas onde estão ativos.

## Decisão

Opção 3, com o script `aplicar-protecao.sh` pronto para criar o ruleset caso o plano mude. Revisão com 0 aprovações obrigatórias, porque o autor não pode aprovar o próprio PR.

## Consequências

- O `core.hooksPath` precisa estar ativo em cada clone; o `instalar.sh`, a skill `github-criar-repositorio` e o hook `ativar-githooks` cuidam disso.
- A interface web do GitHub ainda permite mudanças diretas na `main`; a regra ali é de disciplina.
- Mudar para o Pro exige só rodar o `aplicar-protecao.sh` em cada repositório.
