# ADR002: organização das pastas

- **Situação:** Aceito
- **Data:** 2026-12-12
- **Tarefa:** #21

## Contexto

O repositório central foi crescendo com pastas soltas na raiz (`plugins/`, `claude-md/`, `conta/`, `testes/`), e cada modelo de repositório novo tinha a sua própria organização (`developments/` no curso .NET, o projeto Quarto na raiz no livro). Fica difícil saber onde cada coisa mora e o que é código, documentação ou teste.

## Opções consideradas

1. **Manter como está:** sem custo de mudança, mas cada repositório continua diferente.
2. **Três pastas fixas na raiz:** `codigos-fontes/`, `documentacoes/` e `testes/` (com `unitarios/`, `integracoes/` e `arquiteturas/`), iguais em todo repositório. Exige atualizar caminhos e o `instalar.sh` uma vez.

## Decisão

Opção 2, no repositório central e nos modelos da skill `github-criar-repositorio`. Ficam na raiz só os `.md`, a licença, o `.github`, os arquivos de configuração e o que as ferramentas exigem ali, como o `.claude-plugin/marketplace.json` do Claude Code, cujo `source` aponta para `./codigos-fontes/plugins/base`.

## Consequências

- Os workflows reutilizáveis continuam em `.github/workflows`, onde o GitHub exige, com o prefixo `modelo-` desde o ADR009; o `livro-quarto.yml` (hoje `modelo-livro-quarto.yml`) ganhou a entrada `pasta` para o projeto Quarto em `codigos-fontes/`.
- O teste `testes/arquiteturas/testar-estrutura.sh` impede que algo novo volte a ficar solto na raiz.
- Em cada máquina já instalada, depois do `git pull`, é preciso rodar `sh codigos-fontes/instalar.sh` de novo, porque o link do `~/.claude/CLAUDE.md` aponta para o caminho antigo.
