---
name: github-criar-repositorio
description: Cria um repositório no GitHub no padrão do Daniel (nome verboso, descrição, tópicos, modelo por tipo de projeto, commit único, ligado ao marketplace do Claude Code). Use quando o usuário pedir para criar um repositório ou um projeto novo no GitHub.
---

# Criar repositório no GitHub

O trabalho é feito pelo script `criar-repositorio.sh`, nesta mesma pasta. Os arquivos copiados vêm de `${CLAUDE_PLUGIN_ROOT}/modelos/` (`comum/` mais a pasta do tipo). A skill monta os argumentos com o usuário, mostra o plano e só então roda o script.

## Padrão de nome

Partes em minúsculas, hífen dentro de cada parte e sublinhado entre as partes:

```
{projeto}_{tipo-de-aplicação}_{contexto}_{ferramenta-versão}_{linguagem-versão}
```

Exemplos dos repositórios do Daniel:

- `mathpillars-explorer_fullstack-webapi-webapp-blazor-webassembly_portfolio_dotnet-10_csharp-13`
- `angular-frontend-webdev_course-luisdev_part-43_angular-17_typescript-5`
- `boilerplate_webapi_modular-monolith_part-1_milan-jovanovic_dotnet-8_csharp-12`

### Livro de uma saga

O nome mostra a coleção, a saga, o livro e a versão do Quarto, nessa ordem. Livro fora das sagas segue o formato geral, acima.

```
colecao-{coleção}_saga-{saga}_livro-{livro}_quarto-{versão}
```

- `{coleção}`: o título inteiro da coleção na lista das sagas do repositório central, sem o "Coleção N ·".
- `{saga}`: o título da saga na lista, sem o "Histórias da", "das", "do" ou "dos" do começo.
- `{livro}`: o assunto do volume em uma ou poucas palavras, sem o número do volume, que pode mudar.
- `{versão}`: a versão estável do Quarto sem o último número (1.11.9 vira `1.11`).

Na coleção, na saga e no livro, as palavras vão sem acento e sem pontuação. Sinal que muda o sentido sai por extenso: C# é `csharp`, C++ é `cpp` e .NET é `dotnet`.

Exemplo: `colecao-o-sistema-e-as-linguagens_saga-linguagens-de-programacao_livro-csharp_quarto-1.11`.

### Limite

O GitHub aceita até 100 caracteres. Se passar, propor onde encurtar. No livro de uma saga, a `{coleção}` não é encurtada, e o resto depende de a saga já ter livro:

- **Primeiro livro da saga:** se, com a saga inteira, sobrarem menos de 15 caracteres para o `{livro}`, encurtar a `{saga}`, tirando palavras até sobrarem 15 ou mais.
- **Saga que já tem livro com repositório:** repetir a `{saga}` do nome que está na lista, mesmo encurtada, e encurtar só o `{livro}`.

## O que perguntar, se não vier no pedido

| Campo | Opções ou regra |
| --- | --- |
| Tipo | nenhum (só o modelo `comum`, omitindo `--tipo`), `backend/dotnet` (projeto .NET em `codigos-fontes/`), `frontend/node` (projeto Node, como Angular, em `codigos-fontes/`), `livro/quarto` (projeto Quarto do livro em `codigos-fontes/`, para Kindle) |
| Partes do nome | projeto, tipo de aplicação, contexto (curso, portfólio, livro), ferramentas e versões; no livro de uma saga, as quatro partes de "Livro de uma saga" |
| Descrição | uma ou duas frases |
| Tópicos | **sempre os 20** que o GitHub permite. O script já soma os do modelo (`topicos/comum.txt` + `topicos/<tipo>.txt`); completar com os do tema até dar 20: assunto, linguagens e versões, ferramentas, público, formato. Só minúsculas, números e hífen, até 50 caracteres, sem acento (ex.: `estruturas-de-dados`, `ciencia-da-computacao`) |
| Visibilidade | **sempre perguntar** se o pedido não disser: `publico` ou `privado` (`--visibilidade`, obrigatório). Público: a `main` nasce protegida pelo ruleset do GitHub, com 0 aprovações, e o relato privado de vulnerabilidades ligado. Privado: no plano Free o GitHub não aceita ruleset, então vale só a guarda local por hooks |
| Licença | só licenças que o GitHub reconhece (ADR005). Código público: `agpl-3.0` (texto oficial, sem modificações; quem distribuir ou oferecer como serviço um derivado tem que abrir o código). Privado e livro (`livro/quarto`), mesmo público: `reservados` (todos os direitos reservados). `mit` só se o usuário pedir |
| Conteúdo inicial | pasta ou `.zip`, opcional. Tudo vai para `codigos-fontes/`, inclusive o `README.md` do conteúdo (também o que está dentro da pasta única de um `.zip`): a raiz continua com o `README.md` do modelo de repositório. Dizer isso ao usuário antes de rodar; o script avisa e põe na lista do que mudar o item de decidir qual README fica na raiz |
| GitHub Project | padrão: um Project novo, só deste repositório, com o mesmo nome; usar um Project existente (`--projeto N`) só se o usuário pedir |
| Milestone inicial e entrega | padrão: "v0.1.0 · Estrutura inicial", entrega daqui a 14 dias |

Antes de escolher a versão de uma ferramenta para o nome, conferir a estável ou LTS atual na fonte oficial.

## Passos

1. Montar os argumentos e rodar com `--simular` numa pasta temporária. Mostrar ao usuário o nome (com a contagem de caracteres), a descrição, os tópicos, a visibilidade e a árvore de arquivos. A simulação mostra a lista final de tópicos com a contagem; se não der 20, completar antes de seguir.
2. Esperar a confirmação do usuário.
3. Rodar de verdade:
   ```sh
   sh "${CLAUDE_PLUGIN_ROOT}/skills/github-criar-repositorio/criar-repositorio.sh" \
     --nome "$nome" --descricao "$descricao" [--tipo "$tipo"] \
     --topicos "$topicos" --milestone "$milestone" --entrega "$entrega" \
     --visibilidade publico|privado [--licenca reservados|agpl-3.0|mit] [--conteudo "$caminho"] [--projeto N]
   ```
4. O script já deixa o repositório completo, tudo em português:
   - os 20 tópicos aplicados de uma vez (`aplicar-topicos.sh`, que valida o formato e o limite);
   - rótulos padrão: os comuns (`rotulos/comum.tsv`: situação, origem, acessibilidade, duplicada, descartada, `área: documentação`) e os de área do tipo (`rotulos/<categoria>/<tecnologia>.tsv`, ou `rotulos/sem-tipo.tsv` sem `--tipo`); os demais rótulos sem uso, como os padrões do GitHub em inglês, são removidos;
   - GitHub Project próprio do repositório (comando `projeto-criar`), com o mesmo nome, ligado a ele, com a mesma visibilidade do repositório (público com repositório público, privado com privado; para o Project poder ser público, os campos de issue da conta precisam ter visibilidade pública, como o `configurar-conta.sh` os deixa), Status em português (A fazer, Em andamento, Em revisão, Concluído), os campos de issue da conta como colunas e as visualizações Tabela, Quadro e Linha do tempo; o número fica no `CLAUDE.md`;
   - primeira milestone (`--milestone`, padrão "v0.1.0 · Estrutura inicial") com descrição e data de entrega (`--entrega`, padrão daqui a 14 dias);
   - primeira tarefa, "chore: completa a configuração inicial do repositório", no nome do Daniel, com a lista do que o projeto novo precisa mudar (a de `lista-do-que-mudar/`: itens comuns, os do tipo e a conferência de que nenhum `(preencher` nem `(definir` sobrou), tipo de issue Manutenção, campos de issue (Prioridade Média, Esforço Baixo, datas, estimativa, Modelo sugerido Sonnet e Esforço de raciocínio Médio), a milestone e o Status "A fazer" no Project;
   - `.githooks/pre-push` versionado e ativado no clone (`core.hooksPath`): recusa push direto, forçado e exclusão da `main`. Em repositório privado, é a proteção que vale no plano Free;
   - `main` como branch padrão e `.github/CODEOWNERS` com o Daniel como revisor. Só em repositório público, a `main` também fica protegida pelo ruleset "Proteção da main" (`aplicar-protecao.sh`: só por PR, conversas resolvidas, sem push forçado nem exclusão, 0 aprovações e CI verde para mesclar, com as checagens de `checagens/comum.txt` e as do tipo em `checagens/<categoria>/<tecnologia>.txt`) e o relato privado de vulnerabilidades é ligado. Em repositório privado o script não tenta aplicar o ruleset, porque o plano Free recusa;
   - arquivos de comunidade, em português: `LICENSE` (conforme `--licenca`, textos em `licencas/`), `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md`, `SECURITY.md`, `SUPPORT.md`, `GOVERNANCE.md`, `MAINTAINERS.md`, `ROADMAP.md`, `CHANGELOG.md`, `documentacoes/registros-de-decisao-de-arquitetura/` (índice, modelo de ADR e o `ADR001`, que registra a adoção do kit e aponta os ADRs 005, 008, 010 e 012 do repositório central; os ADRs do projeto se escrevem a partir do `ADR002`), modelos de issue (Funcionalidade, Erro e Tarefa, já com o tipo de issue) e de PR em `.github/`, o workflow `estrutura` (avisa, em todo PR, o marcador `(preencher` ou `(definir` esquecido, a raiz fora do padrão e o índice de diagramas sem data; o arquivo só chama o `modelo-estrutura.yml@v2` do repositório central), o workflow `changelog` (recusa PR sem mudança no CHANGELOG, salvo com o rótulo `sem changelog`; o arquivo só chama o `modelo-changelog.yml@v2` do repositório central, ADR008), o `ci.yml` em `backend/dotnet` e `frontend/node` (chama o `modelo-ci-*.yml@v2` em `codigos-fontes/` e passa enquanto não há projeto), o workflow `publicar` (depois do merge na `main`, cria a tag, o release e fecha a milestone a partir do CHANGELOG; no livro, anexa o EPUB e o PDF ao release; ADR010), o `.github/FUNDING.yml` (botão "Sponsor" para o GitHub Sponsors do Daniel; o script liga a opção "Sponsorships" do repositório pelo GraphQL), `.editorconfig` e `.gitattributes`. Com eles o perfil de comunidade do GitHub (Insights → Community Standards) fica completo;
   - branch apagada automaticamente depois do merge do PR.
   - GitHub Discussions desligado: a API do GitHub não cria nem renomeia categorias de discussão, e o padrão é não ter passo manual;
   - Dependency graph ligado, junto com os alertas do Dependabot: a API não tem chave só para o Dependency graph, e ligar os alertas (`PUT /repos/DONO/REPO/vulnerability-alerts`) liga os dois;
5. Devolver o link do repositório, do Project, da milestone e da tarefa inicial, lembrar que o `ADR001` registra o kit e que os ADRs do projeto começam no `ADR002`, e mostrar a lista do que o projeto novo ainda precisa mudar, que o script imprime no fim (a mesma da tarefa inicial). A simulação do passo 1 já a mostra; as listas ficam em `lista-do-que-mudar/` (`comum.txt`, um arquivo por tipo, `readme-do-conteudo.txt`, que só entra quando o conteúdo traz um `README.md`, e `final.txt`, um item por linha), e um modelo novo ganha a sua. Para `livro/quarto`, repetir o aviso de visibilidade que o script imprime: com o repositório público, o EPUB e o PDF das releases ficam baixáveis por qualquer pessoa, e as regras atuais da KDP Select e do DRM devem ser conferidas antes.

## Regras

- Nome de job que roda em PR é o nome da checagem exigida na `main`. No workflow reutilizável (`modelo-*.yml`), trocar ou tirar um é mudança incompatível (ADR008): chega a todos os repositórios com a tag `v2`, e a checagem antiga, ainda exigida, trava o merge deles. No modelo de repositório, a troca muda também a lista em `checagens/`. Job novo, nos dois casos, entra na lista e vale para os repositórios novos; nos que já existem, a checagem dele só é exigida (`aplicar-protecao.sh` com `--checagem`) depois de passar num PR de lá, com um sim do usuário para cada repositório.
- Nunca colocar token em arquivo ou em comando. O script usa o login do `gh`.
- Repositório que já existe é com a skill `github-adotar-repositorio`. Só para os rótulos que faltam: `sh "${CLAUDE_PLUGIN_ROOT}/skills/github-criar-repositorio/aplicar-rotulos.sh" --manter-extras dono/repositorio <conjunto>` (conjuntos em `rotulos/`).
- O commit inicial segue o padrão de `git-criar-commit` e não leva `Co-Authored-By` nem rodapé.
- Se o repositório já existir, parar e avisar; nunca sobrescrever.
