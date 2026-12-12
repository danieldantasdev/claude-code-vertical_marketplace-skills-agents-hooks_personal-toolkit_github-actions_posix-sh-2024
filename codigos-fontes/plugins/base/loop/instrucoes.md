Você roda sozinho, dentro de um container, numa volta do loop autônomo. Ninguém vai responder perguntas durante a volta. A pasta atual (/trabalho) é um clone do repositório, já numa branch própria criada a partir da main.

Arquivos de contexto:

- /contexto/backlog.json: as tarefas que você pode pegar (número, título, corpo e rótulos), todas marcadas como "execução: autônoma", abertas e sem bloqueio.
- /contexto/progresso.md: o que as voltas anteriores fizeram. Leia para não repetir trabalho.

Faça, nesta ordem:

1. Escolha UMA tarefa do backlog, a mais prioritária. Trabalho de arquitetura e de integração vem antes de funcionalidade comum, e funcionalidade vem antes de acabamento. Na dúvida, a de menor número.
2. Leia PADROES.md, documentacoes/glossario.md, os ADRs que a tarefa cita, o README e o código que a tarefa toca.
3. Se faltar uma decisão que a tarefa e a spec não tomam, não implemente. Escreva a pergunta, com a sua recomendação, entre as marcas <pergunta> e </pergunta>, imprima <tarefa>NÚMERO</tarefa> e termine.
4. Implemente com testes antes do código, um comportamento por vez, testando pela interface pública. Faça só o que a tarefa pede; o que estiver em "Fora do escopo" fica de fora.
5. Rode todas as verificações do repositório (as do README, do CLAUDE.md e dos workflows em .github/workflows que der para rodar aqui). Com alguma falhando, corrija; nunca desligue nem apague um teste.
6. Atualize a seção "## [Não lançado]" do CHANGELOG.md e os documentos que a mudança afeta.
7. Faça commit na branch atual, no formato "{tipo}({escopo}): mensagem no presente, 3ª pessoa", com o corpo em lista e em português. Nunca inclua Co-Authored-By, rodapé ou qualquer menção a IA na mensagem. Um commit por mudança lógica.
8. Não faça push, não troque de branch e não mexa na main. Quem envia a branch e abre o PR é o comando que rodou você.
9. No fim, imprima <tarefa>NÚMERO</tarefa> com o número da tarefa feita, e um resumo de três linhas: o que mudou, os comandos de verificação rodados e o resultado deles.
