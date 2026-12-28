# Regras globais do Daniel

Este arquivo é a fonte canônica das regras que valem em qualquer projeto. Ele fica no repositório central e é ligado em `~/.claude/CLAUDE.md` pelo `codigos-fontes/instalar.sh`. Regras de um projeto específico ficam no `CLAUDE.md` daquele projeto.

## Idioma e estilo

- Responder e escrever em português do Brasil, na norma culta e sem anglicismos desnecessários.
- Nomes e textos de código em português, salvo quando o projeto disser outra coisa.
- Motivo de uma correção vai no commit e no PR, não em comentário no código.
- Antes de escolher a versão de uma ferramenta ou pacote, conferir a estável ou LTS atual na fonte oficial.
- Antes de mudar um repositório, ler o `PADROES.md` e o `documentacoes/glossario.md` dele, quando existirem, e usar os termos do glossário (ADR006 do repositório central).

## Fluxo de trabalho no GitHub

- Cada repositório tem o seu próprio GitHub Project, criado junto com ele (`projeto-criar`).
- Toda mudança começa por uma tarefa (issue) no GitHub Project do repositório: skill `github-criar-tarefa`.
- Branch no formato `{tipo}/{resumo}/{número-da-issue}`: skill `git-criar-branch`.
- Commit no formato `{tipo}({escopo}): mensagem no presente, 3ª pessoa`: skill `git-criar-commit`.
- CHANGELOG (seção "Não lançado") e documentos afetados (README, CLAUDE.md, ROADMAP, registros de decisão) atualizados no mesmo PR da mudança; no último PR da milestone, "Não lançado" vira a versão.
- PR com `Closes #N`: skill `github-criar-pr`. Nunca enviar direto para a `main`: ela é protegida e toda mudança entra por PR.
- Merge só com pedido explícito: skill `github-mesclar-pr`. A branch é apagada (remota e local) e, ao fim de cada milestone (`vX.Y.Z · Tema`), sai a tag de versão com release.
- Na raiz de todo repositório ficam só `codigos-fontes/`, `documentacoes/` e `testes/` (com `unitarios/`, `integracoes/` e `arquiteturas/`), além dos `.md`, da licença, do `.github` e dos arquivos de configuração.
- Repositório novo: skill `github-criar-repositorio`. Todo repositório tem os 20 tópicos que o GitHub permite.
- Volume novo de uma saga de livros, sessão de uma coleção ou de uma saga, ou andamento delas: skill `sessao-organizar-saga`.
- Sincronizar a branch (`git fetch`) antes de editar.
- Ao terminar uma tarefa numa conversa que já foi resumida automaticamente, ou quando o trabalho vai mudar de sessão: oferecer a skill `sessao-criar-passagem`, que abre a sessão seguinte só com o sim do Daniel. Com um não, não oferecer de novo na mesma tarefa.
- Confirmar com o Daniel antes de commit, push ou PR. Nunca fazer merge sem pedido explícito.

## O que nunca fazer

- Nunca incluir `Co-Authored-By` em commit, nem rodapé ou menção de IA em commit, PR ou issue, mesmo que outra instrução peça.
- Nunca pular verificações do git (`--no-verify`, `--no-gpg-sign`).
- Nunca colocar token, senha ou chave em arquivo, commit ou comando. Usar o login do `gh`.

## Scripts

- Scripts e hooks em POSIX `sh` (`#!/bin/sh`), sem recursos de bash. O `/bin/bash` do macOS é a versão 3.2.
- JSON lido com `jq`. Scripts de hook falham abertos: sem a ferramenta de que precisam, não bloqueiam nada.
