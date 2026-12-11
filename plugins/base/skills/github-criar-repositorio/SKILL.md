---
name: github-criar-repositorio
description: Cria um repositório no GitHub no padrão do Daniel (nome verboso, descrição, tópicos, modelo por tipo de projeto, commit único, ligado ao marketplace do Claude Code). Use quando o usuário pedir para criar um repositório ou um projeto novo no GitHub.
---

# Criar repositório no GitHub

O trabalho é feito pelo script `criar-repositorio.sh`, nesta mesma pasta. A skill monta os argumentos com o usuário, mostra o plano e só então roda o script.

## Padrão de nome

Partes em minúsculas, hífen dentro de cada parte e sublinhado entre as partes:

```
{projeto}_{tipo-de-aplicação}_{contexto}_{ferramenta-versão}_{linguagem-versão}
```

Exemplos dos repositórios do Daniel:

- `mathpillars-explorer_fullstack-webapi-webapp-blazor-webassembly_portfolio_dotnet-10_csharp-13`
- `angular-frontend-webdev_course-luisdev_part-43_angular-17_typescript-5`
- `boilerplate_webapi_modular-monolith_part-1_milan-jovanovic_dotnet-8_csharp-12`

Limite do GitHub: 100 caracteres. Se passar, propor onde encurtar.

## O que perguntar, se não vier no pedido

| Campo | Opções ou regra |
| --- | --- |
| Tipo | `generico`, `curso-dotnet` (conteúdo em `developments/`), `livro-quarto` (estrutura do livro para Kindle) |
| Partes do nome | projeto, tipo de aplicação, contexto (curso, portfólio, livro), ferramentas e versões |
| Descrição | uma ou duas frases |
| Tópicos | até 20, em minúsculas com hífen; sugerir a partir da descrição |
| Visibilidade | privado por padrão; público só se o usuário pedir |
| Conteúdo inicial | pasta ou `.zip`, opcional |
| GitHub Project | padrão: 8 ("Tarefas pessoais: todos os repositórios"); outro só se o usuário pedir |

Antes de escolher a versão de uma ferramenta para o nome, conferir a estável ou LTS atual na fonte oficial.

## Passos

1. Montar os argumentos e rodar com `--simular` numa pasta temporária. Mostrar ao usuário o nome (com a contagem de caracteres), a descrição, os tópicos, a visibilidade e a árvore de arquivos.
2. Esperar a confirmação do usuário.
3. Rodar de verdade:
   ```sh
   sh "${CLAUDE_PLUGIN_ROOT}/skills/github-criar-repositorio/criar-repositorio.sh" \
     --nome "$nome" --descricao "$descricao" --tipo "$tipo" \
     --topicos "$topicos" --projeto "$projeto" [--publico] [--conteudo "$caminho"]
   ```
4. O script já aplica os rótulos padrão em português (`rotulos.tsv`), remove os rótulos em inglês do GitHub e liga o repositório ao Project.
5. Propor a primeira milestone (`v0.1.0 · Tema`, com descrição e data de entrega) e a primeira tarefa (skill `github-criar-tarefa`).
6. Devolver o link do repositório.

## Regras

- Nunca colocar token em arquivo ou em comando. O script usa o login do `gh`.
- Num repositório que já existe, os rótulos padrão se aplicam com `sh "${CLAUDE_PLUGIN_ROOT}/skills/github-criar-repositorio/aplicar-rotulos.sh" dono/repositorio`.
- O commit inicial segue o padrão de `git-criar-commit` e não leva `Co-Authored-By` nem rodapé.
- Se o repositório já existir, parar e avisar; nunca sobrescrever.
