# Do repositório vazio à primeira tarefa

- **Pergunta que responde:** o que nasce no GitHub, e em que ordem, quando o Daniel pede um repositório novo, até a primeira tarefa estar pronta?
- **Tipo:** processo
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/github-criar-repositorio/`, `codigos-fontes/plugins/base/modelos/`
- **Última conferência:** 2026-12-26

```mermaid
flowchart TD
    pedido(["Daniel pede um repositório novo"]) --> skill["Skill github-criar-repositorio<br/>monta nome, tópicos, tipo e visibilidade"]
    skill --> plano{{"Simulação com --simular<br/>Daniel confirma o plano"}}
    plano --> project["1. Project próprio<br/>projeto-criar, ainda sem ligação"]
    project --> repo["2. Repositório no GitHub<br/>modelo comum e do tipo, licença, push"]
    repo --> hooks["3. core.hooksPath ligado<br/>pre-push local"]
    hooks --> config["4. Tópicos, rótulos e Project ligado<br/>configurações e Dependabot"]
    config --> visib{"Repositório público?"}
    visib -->|sim| ruleset["5. Ruleset da main<br/>só por PR, com o CI verde"]
    visib -->|não| milestone
    ruleset --> milestone["6. Primeira milestone<br/>v0.1.0 · Estrutura inicial"]
    milestone --> tarefa["7. Primeira tarefa, Status A fazer<br/>chore: completa a configuração inicial"]
    tarefa --> pronto(["Pronto: da tarefa ao release"])

    classDef humano stroke-dasharray: 5 5
    class plano humano
```

**Legenda:** os números seguem a ordem em que o `criar-repositorio.sh` executa; o script só roda de verdade depois de o Daniel confirmar a simulação (hexágono tracejado, ponto em que só ele decide). O Project nasce antes do repositório e só é ligado a ele depois do push. No plano gratuito, o repositório privado não aceita ruleset, e a proteção da `main` fica só com o `pre-push` e o hook do Claude. No público, o ruleset exige as checagens do CI que os workflows do tipo rodam em todo PR. O `.claude/settings.json`, que liga o marketplace e o plugin `base`, vem do modelo no passo 2. Ficaram de fora, de propósito, os arquivos de comunidade (`CONTRIBUTING.md`, `SECURITY.md` e outros) e o `CODEOWNERS`, que fazem parte do modelo. A partir de "Pronto", o fluxo segue o diagrama [da tarefa ao release](da-tarefa-ao-release.md).
