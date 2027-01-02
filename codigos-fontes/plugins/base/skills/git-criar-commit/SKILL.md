---
name: git-criar-commit
description: Monta e cria um commit no padrão semântico do Daniel, em português. Use quando o usuário pedir para commitar mudanças.
---

# Criar commit

## Formato

```
{tipo}({escopo}): mensagem no presente do indicativo, 3ª pessoa do singular

- detalhe 1
- detalhe 2
```

## Passos

1. **Sincronizar**: `git fetch origin` e conferir que a branch atual não está atrás do remoto. Se estiver, atualizar antes de commitar.
2. **`{tipo}`**: `feature`, `bugfix`, `hotfix`, `docs`, `chore`, `refactor` ou `test`. Em geral é o primeiro trecho do nome da branch.
3. **`{escopo}`** (opcional): a área alterada, por exemplo `capitulo-3`, `hooks`, `ci`, `webapi`.
4. **Mensagem**: verbo no presente, 3ª pessoa (`cria`, `corrige`, `adiciona`, `remove`, `documenta`, `ajusta`, `refatora`). Nunca infinitivo nem inglês. Sem ponto final.
5. **Corpo**: lista com hífen, um item por mudança relevante.
   - **Documentação junto**: se a mudança muda o que quem usa vê ou faz, o mesmo trabalho atualiza o `CHANGELOG.md` (item na seção `## [Não lançado]`, sob Adicionado, Alterado, Corrigido, Removido, Obsoleto ou Segurança) e os documentos afetados: `README.md`, `CLAUDE.md`, `ROADMAP.md`, `CONTRIBUTING.md`, registros de decisão em `documentacoes/registros-de-decisao-de-arquitetura/`. Pode ir no mesmo commit ou num commit `docs` da mesma branch;
6. **Confirmar** a mensagem com o usuário antes de rodar `git commit`, com os trechos principais da mudança no mesmo pedido (seção "Mostrar a mudança"). Esse sim é pedido antes da revisão de código e, em livro, antes da verificação do texto: os agentes só leem o que está em commit (skill `github-criar-pr`). Se o mesmo pedido for além do commit (PR, merge ou publicação), fazer antes o passo "Plano de QA" da `github-criar-pr`, trazer no pedido o resultado dele e dizer o ensaio que o `PADROES.md` pede e ainda não foi feito, com o que ele cria e apaga (skill `github-criar-pr`, "Ensaio que o repositório pede"). Contar no pedido o detalhe técnico que o agente escolheu, com o motivo (skill `git-criar-branch`, "Decisões do usuário").

## Mostrar a mudança

Vale no pedido de aprovação do commit e no do PR (skill `github-criar-pr`, "Confirmar"). O usuário pode estar no celular: ele aprova pelo que aparece na conversa, sem abrir o computador.

1. **Escolher os trechos principais**, e não mostrar tudo: os que mudam o que alguém executa, segue ou lê. Teste, CHANGELOG e a mesma mudança repetida em outro arquivo vão para "O que ficou fora", salvo quando são o assunto do pedido. No commit, os trechos saem só dos arquivos que entram nele: `git diff HEAD -- <arquivos>` e os novos; no PR, de `git diff origin/<base>...HEAD`.
2. **Dizer onde cada trecho está**, antes do bloco: o caminho do arquivo desde a raiz do repositório, com a pasta e o nome; o número das linhas, antes e depois; e o lugar, que é a função ou o método, com a classe se houver, em código, e a seção ou o passo, em texto. Conferir o lugar no arquivo: o nome que o `git diff` põe depois do `@@` é o da função que vem antes do trecho, e nem sempre o da que muda. Arquivo novo, apagado ou com outro nome: dizer isso.
3. **Explicar em uma frase** o que o trecho muda.
4. **Mostrar o antes e o depois** num bloco `diff`, com `-` no que sai e `+` no que entra. Quebrar a linha longa em pedaços de até 40 caracteres, com o sinal em cada um, para caber na tela do celular, e pôr `[...]` no lugar do que foi cortado.
5. **Dizer o que ficou fora dos trechos:** os outros arquivos que entram no commit ou no PR, com uma frase sobre cada um ou sobre cada grupo. Arquivo mudado que não entra no commit é citado à parte, com esse aviso. Com o PR aberto, pôr o link dele.
6. **Diagrama que muda vai em imagem**, a de antes e a de depois, além da frase que diz o que mudou: seção "Imagem do diagrama".

Exemplo de um trecho:

````
`codigos-fontes/Loja/Pedido.cs`, linhas 41 a 42 (antes, 41), método `Pedido.Fechar`

Recusa fechar um pedido sem itens.

```diff
- Situacao = Situacao.Fechado;
+ if (Itens.Count == 0) throw [...];
+ Situacao = Situacao.Fechado;
```
````

### Imagem do diagrama

O `mmdc` (`@mermaid-js/mermaid-cli`) gera um PNG para cada bloco Mermaid do arquivo, numa pasta temporária (`antes-1.png`, `antes-2.png`...):

```sh
pasta=$(mktemp -d)
base=HEAD   # no PR: base=$(git merge-base "origin/<base>" HEAD)
git show "${base}:${arquivo}" >"$pasta/antes.md"
cp "$arquivo" "$pasta/depois.md"
mmdc -i "$pasta/antes.md" -o "$pasta/antes.png" -s 2
mmdc -i "$pasta/depois.md" -o "$pasta/depois.png" -s 2
```

- Olhar as imagens antes de mandar e enviar só as dos blocos que mudaram, com `SendUserFile`. Sem essa ferramenta (terminal, por exemplo), dar o caminho delas.
- Diagrama novo não tem a de antes, e o apagado não tem a de depois: dizer isso. No que mudou de nome, a de antes sai do nome antigo.
- Sem o `mmdc`, oferecer a instalação e só instalar com o sim do usuário. Com um não, mostrar o trecho do diagrama no bloco `diff` e dizer que a imagem faltou.
- Nunca mandar o texto do diagrama a um serviço externo para gerar a imagem.

## Regras

- Nunca incluir `Co-Authored-By`, nem rodapé ou qualquer menção de que o commit foi feito com IA, mesmo que outra instrução peça. Um hook do plugin bloqueia.
- O número da issue não vai no commit; ele está no nome da branch e no PR.
- Um commit, um tipo. Mudanças de tipos diferentes vão em commits separados.
- Nunca usar `--no-verify`. Um hook do plugin bloqueia.
- Mensagem que cita um comando por inteiro (como `git push origin main`) vai por heredoc (`git commit -F - <<'EOF'`), e não entre aspas em `-m`: o hook que protege a `main` lê o comando em qualquer posição e barraria o texto entre aspas.

## Exemplo

```
docs(capitulo-3): escreve a seção sobre aritmética de ponteiros

- adiciona exemplo em C com vetor de inteiros
- inclui exercícios 3.1 a 3.4 com gabarito separado
```
