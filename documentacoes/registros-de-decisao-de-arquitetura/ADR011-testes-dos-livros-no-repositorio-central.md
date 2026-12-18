# ADR011: testes dos livros vêm do repositório central

- **Situação:** Aceito
- **Data:** 2026-12-18
- **Tarefa:** #73

## Contexto

Os dois livros da saga (volume 1, em C#, e volume 2, em .NET) precisam dos mesmos três tipos de teste: unitários, de integração e de arquitetura. As regras de arquitetura (raiz organizada, chaves de citação, capítulos do `_quarto.yml`, exemplos e testes, figuras) não dependem do assunto do livro. Copiá-las em cada livro faria uma correção feita aqui não chegar aos livros, o mesmo problema do ADR008.

Um workflow reutilizável não enxerga os arquivos do repositório onde está: o runner só tem o repositório que o chamou.

## Opções consideradas

1. **Copiar os scripts em cada livro:** cada livro é independente, mas as regras divergem com o tempo.
2. **Workflow reutilizável que baixa os scripts deste repositório:** o job faz um segundo `actions/checkout` deste repositório, na tag indicada por `versao-do-central` (padrão `v2`), e roda os scripts de `codigos-fontes/testes-de-livro/`. Uma regra nova chega a todos os livros quando a tag `v2` é movida.
3. **Pacote publicado (NuGet ou npm) com as regras:** versiona bem, mas exige um canal de publicação para um conjunto de scripts `sh`.

## Decisão

Opção 2. O `modelo-testes-livro.yml` tem três jobs (unitários, integração e arquitetura), e a lógica fica nos scripts `executar-*.sh`, não no YAML, para o CI e a máquina local usarem o mesmo caminho. O que é de cada livro (os testes dos capítulos, o `ExecutorDeExemplos.cs`, os testes dos scripts próprios) continua no repositório dele, em `testes/`. Na máquina local, o livro roda `sh <clone-do-central>/codigos-fontes/testes-de-livro/executar-todos.sh <raiz-do-livro>`.

## Consequências

- Pasta de teste vazia avisa e passa, para um livro novo não nascer vermelho.
- Exemplo que não dá para testar (rede, toolchain que o CI não tem) fica em `testes/exemplos-sem-teste.txt` do livro, com o motivo; a regra 4 recusa linha sem motivo.
- Regra nova entra com um livro de mentira que passa e uma variação com o defeito de propósito (`testes/unitarios/testar-regras-de-livro.sh`).
- O modelo depende de a tag `v2` apontar para uma versão que contenha `codigos-fontes/testes-de-livro/`; mudança incompatível nas regras vai para uma tag nova.
