# Da sessão longa à sessão seguinte

- **Pergunta que responde:** quem fala com quem, e em que ordem, quando o trabalho passa de uma sessão longa para uma limpa?
- **Tipo:** sequência
- **Assunto:** fluxo de trabalho
- **Descreve:** `codigos-fontes/plugins/base/skills/sessao-criar-passagem/`, `codigos-fontes/claude-md/CLAUDE.md`
- **Última conferência:** 2026-12-28

```mermaid
sequenceDiagram
    actor D as Daniel
    participant A as Sessão antiga
    participant T as Tarefa no GitHub
    participant N as Sessão seguinte
    participant L as Sessões ligadas

    A->>D: Terminou a tarefa e a conversa já foi resumida: continuar em outra sessão?
    alt não
        D-->>A: Não
        A->>A: Segue aqui e não oferece de novo nesta tarefa
    else sim, sessão de livro aninhada
        D-->>A: Sim
        A->>T: Mostra a passagem ao Daniel e a guarda
        A->>L: Manda à sessão de cima a frase de continuação e os códigos
        D->>L: Pede à sessão de cima que abra a seguinte
        L->>N: Abre aninhada nela, confere e renomeia a antiga
        N->>T: Lê a passagem e começa pelos próximos passos
    else sim, demais sessões
        D-->>A: Sim
        A->>A: Confere o estado real no git e nos testes
        A->>D: Mostra a passagem de contexto
        A->>T: Guarda a passagem num comentário
        A->>N: Abre na mesma pasta, com o mesmo nome e a frase de continuação
        A->>A: Solta e confere a seguinte, e muda o próprio nome para "(até a N)"
        N->>T: Lê a passagem e começa pelos próximos passos
        opt havendo sessões ligadas
            A->>L: Avisa que o andamento agora é com a sessão seguinte
        end
        A->>D: Devolve o link e oferece arquivar a antiga
    end
```

**Legenda:** a passagem é guardada antes de a sessão seguinte abrir, porque é por ela que a seguinte começa. N, no nome da antiga, é o número da última tarefa em que se trabalhou nela. Sessões ligadas são as que devolvem o andamento à antiga e a que recebe o dela, como, para a sessão da saga, as dos volumes e a da coleção. Sessão aninhada é a que está dentro de outra na lista do aplicativo: a do volume na da saga, e a da saga na da coleção. A de cima é uma das ligadas, e é ela quem abre a seguinte, para que nasça no mesmo lugar; as que estavam dentro da antiga, o Daniel muda para a nova. A antiga só é arquivada com o sim do Daniel. Fora do aplicativo não há como abrir a sessão: a antiga devolve a frase para o Daniel colar.
