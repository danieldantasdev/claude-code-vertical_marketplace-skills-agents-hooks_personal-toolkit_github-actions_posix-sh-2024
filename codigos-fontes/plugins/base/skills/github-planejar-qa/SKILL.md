---
name: github-planejar-qa
description: Antes do merge, marca as portas sem volta do PR para revisão obrigatória do Daniel e escreve um plano de QA (cenários, casos de borda e critérios de aceite) para usar a mudança de verdade; o que o teste manual encontrar vira tarefa. Use antes do ensaio e da abertura de um PR que muda comportamento, ou quando o usuário pedir um plano de QA ou de testes manuais.
---

# Plano de QA e portas sem volta

Testes verdes não provam que a mudança funciona para quem usa. Antes do merge, alguém usa a mudança de verdade, guiado por um plano. E a parte que um revert não desfaz recebe revisão atenta, enquanto o resto pode ter revisão leve.

## O que muda comportamento

Esta é a definição única: as outras skills e os modelos de PR apontam para ela. O PR muda comportamento quando, depois do merge, um programa ou um agente passa a fazer outra coisa, ou quem usa o resultado passa a ver ou a fazer algo diferente.

- **Muda:** script, hook, workflow e configuração; instrução de skill, de agente ou do loop autônomo; regra do `PADROES.md` ou do `CLAUDE.md`, inclusive as dos modelos de repositório.
- **Não muda:** a mudança mínima (skill `github-criar-pr`, "Revisão de código"); o texto que só informa, como README, CHANGELOG, ROADMAP, glossário, diagrama, spec e registro de decisão; o teste que só este repositório roda; e a refatoração que não altera o resultado.
- **Em livro:** o PR só de conteúdo de livro (skill `github-criar-pr`, "Documentação em dia") não muda. A forma do livro muda: capa, estilo, o resto do `_quarto.yml`, script, workflow e regra. Tirar ou renomear o arquivo de um capítulo ou apêndice também muda, salvo a troca do capítulo de exemplo do modelo pelo primeiro capítulo escrito.
- **Atualização de dependência:** muda. É o PR que troca a versão de algo de fora, como uma action, um pacote, o Quarto ou o ShellCheck, com os ajustes que ela exige, inclusive o do Dependabot.
- **PR com as duas coisas:** muda, e o plano cobre a parte que muda. Na dúvida, muda.

## 1. Achar as portas sem volta

Ler o diff (`git diff origin/main...HEAD`) e a tarefa. É porta sem volta o que um revert não desfaz. Esta tabela é a lista única dos tipos; o glossário, o modelo de PR e o `PADROES.md` apontam para ela:

| Tipo | Exemplos |
| --- | --- |
| Dados | migração de esquema, exclusão ou conversão de dados |
| Fora do repositório | chamada a serviço externo, publicação (release, Amazon KDP, pacote), e-mail ou mensagem |
| Segurança | autenticação, permissões, visibilidade de repositório ou de Project, segredos |
| Histórico | licença, tags e releases publicados, reescrita do git |

A seção "Portas sem volta" do `PADROES.md` do repositório dá os exemplos de lá. Se houver alguma:

- pôr o rótulo `revisão: porta sem volta`: com o PR ainda por abrir, somá-lo aos rótulos que a `github-criar-pr` aplica em "Criar" (`$rotulos`); com ele aberto, pela API (`gh api -X POST "repos/{owner}/{repo}/issues/$pr/labels" -f "labels[]=revisão: porta sem volta"`);
- preencher a seção `## Porta sem volta` do PR com o que é, o arquivo e como seria desfazer à mão;
- quando der, deixar a porta sem volta no último PR, e o que pode ser desfeito nos anteriores.

## 2. Escrever o plano de QA

Na seção `## Como testar` do PR, uma lista que outra pessoa consiga seguir sem perguntar:

- **Preparação:** o que instalar, configurar ou gerar antes.
- **Cenários:** o caminho principal, passo a passo, com o resultado esperado de cada passo.
- **Casos de borda:** entrada vazia, muito grande ou errada, falta de rede, primeira execução, repetição.
- **Critério de aceite:** o que precisa ser verdade para o merge.

Num livro, no PR que muda a forma dele, os cenários são abrir o EPUB no Kindle Previewer (telas pequena e grande, modo escuro), conferir figuras, tabelas e código, e gerar o PDF.

Dois PRs pedem só um plano curto: três passos, cada um com o resultado esperado, e o critério de aceite, sem casos de borda.

- **Atualização de dependência:** ler as notas da versão nova, rodar o que usa a dependência e olhar o resultado, como o log do CI ou, no Quarto, o EPUB.
- **Capítulo ou apêndice tirado ou renomeado:** gerar o EPUB, conferir o sumário com a numeração e abrir cada remissão a ele e aos que mudaram de número, em link ou escrita à mão ("veja o capítulo 5").

## 3. Depois do teste

Cada problema encontrado vira uma tarefa (skill `github-criar-tarefa`), ligada à tarefa do PR, ou um ajuste no próprio PR, se for pequeno e da mesma tarefa. Rodar o plano de novo até passar.

O cenário que fica para outra tarefa só é adiado com o sim do usuário, e entra no "O que fazer" dela antes de o PR dizer que ficou para lá (skill `github-criar-pr`, "Itens da tarefa"). "Como testar" traz o sim e o número dela.

## Regras

- PR com o rótulo `revisão: porta sem volta` só é mesclado com o Daniel tendo lido a seção da porta sem volta. A da publicação da versão que o fechamento dispara só aparece depois deste plano, no fechamento: quem a marca é a `github-mesclar-pr`, e o pedido de merge dado sabendo que publica vale como a leitura.
- O plano é escrito antes de testar, não depois, e antes de qualquer ensaio da mudança, inclusive o que o `PADROES.md` pede. O ensaio que só reproduz um erro no texto antigo vem antes do plano.
- Tudo em português.
