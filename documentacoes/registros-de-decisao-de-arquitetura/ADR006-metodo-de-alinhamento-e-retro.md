# ADR006: Alinhar antes de executar e aprender depois do merge

- **Situação:** Aceito; a parte do loop autônomo foi revista no [ADR007](ADR007-loop-autonomo-em-container.md)
- **Data:** 2026-12-12
- **Tarefas:** #40, #41 e #42

## Contexto

O repositório central já cuida bem da execução: skills de tarefa, branch, commit, PR e merge, hooks que barram erros, CI e um revisor de código. Faltavam duas pontas. Antes do código, o agente decide sozinho o que ninguém escreveu, e cada conversa recomeça sem o vocabulário do projeto. Depois do merge, a mesma correção volta na milestone seguinte, porque nada a transforma em regra.

O método de trabalho com agentes que Matt Pocock publica em 2026, conhecido pelo nome do repositório "Skills for Real Engineers", ataca essas duas pontas. Ele trata o agente como alguém novo na equipe e sem memória, e por isso põe o esforço humano no alinhamento (entrevista, glossário, spec) e no aprendizado (retrospectiva), deixando a execução para o agente.

## Opções consideradas

1. **Instalar as skills do autor:** prontas e mantidas, mas em inglês, com outro fluxo de issues e sem as regras deste kit (tarefa completa, CHANGELOG, merge só com pedido).
2. **Adotar o método inteiro, incluindo o loop noturno em sandbox:** cobre tudo, mas os repositórios são pequenos e cada merge passa pelo Daniel; montar a sandbox ainda não se paga.
3. **Adotar as camadas de alinhamento e de retrospectiva, com texto próprio, no plugin `base`:** chega a todo repositório que instala o plugin e segue as regras que já existem.

## Decisão

Opção 3. O plugin `base` passa a ter:

- `PADROES.md` e `documentacoes/glossario.md` em todo repositório, e o `revisor-de-codigo` conferindo o diff contra eles e contra a tarefa;
- as skills `alinhamento-entrevistar-mudanca`, `documentacao-manter-glossario`, `github-criar-spec` e `github-fazer-retrospectiva`;
- os agentes `implementador` e `revisor-de-texto`;
- o comando `repositorios-listar`, que mostra os repositórios que seguem o repositório central.

Os textos são escritos do zero, em português; nada é copiado dos arquivos do autor. O loop autônomo em sandbox, a orquestração de vários implementadores em paralelo e os diffs empilhados ficam de fora até existir um backlog que os justifique.

## Consequências

- Mudança grande passa a começar por uma entrevista e uma spec, e a terminar com uma retrospectiva na milestone. Mudança pequena continua indo direto para a tarefa.
- O glossário e os padrões precisam ser mantidos; a skill `github-fazer-retrospectiva` é o ponto em que isso acontece.
- As tarefas ganham dependências ("bloqueada por") e sub-issues do GitHub, que a conta gratuita já oferece pela API.
- O material de referência abaixo não é copiado para o repositório. Em especial, o PDF "Skills for Real Engineers: Matt Pocock's 10-Layer Playbook for Coding Agents" (compilação independente, novembro de 2026, sem DOI) que motivou esta decisão não é redistribuído, por ser obra de terceiros num repositório público.

## Referências

- Matt Pocock, repositório [mattpocock/skills](https://github.com/mattpocock/skills) (licença MIT).
- Matt Pocock, cursos e artigos do [AI Hero](https://aihero.dev), em especial a série [AI Skills for Real Engineers](https://aihero.dev/s/4arzG4) (2026).
- Thoughtworks, [Technology Radar: mattpocock skills](https://www.thoughtworks.com/radar/tools/mattpocock-skills).
- John Ousterhout, *A Philosophy of Software Design* (módulos profundos).
- Andrew Hunt e David Thomas, *The Pragmatic Programmer* (tracer bullets, que aqui viram tarefas verticais).
- "Skills for Real Engineers: Matt Pocock's 10-Layer Playbook for Coding Agents", compilação independente de fontes públicas, novembro de 2026. Sem DOI; não afiliada ao autor.
