# Padrões

As regras que o código deste repositório segue. O agente lê este arquivo antes de mudar algo, e o `revisor-de-codigo` confere o diff contra ele. Uma regra nova entra aqui quando a mesma correção aparece duas vezes (skill `github-fazer-retrospectiva`). Os termos seguem o [glossário](documentacoes/glossario.md).

## Régua de qualidade

| O que | Exigência |
| --- | --- |
| Hook, comando do `bin/` ou script de skill | Produção: teste em `testes/`, ShellCheck limpo, mensagem de erro em português |
| Modelo de repositório (`modelos/`) | Produção: o teste de integração gera um repositório de cada modelo e confere o arquivo |
| Skill ou agente (`SKILL.md`, `agents/`) | Texto curto, com passos e regras; o teste de arquitetura confere o `name` e a `description` do cabeçalho |
| Protótipo ou experimento | Fica fora da `main`; o que sobrar dele vira tarefa |

## Scripts

- POSIX `sh`, começando por `#!/bin/sh`, sem recursos de bash. O `/bin/bash` do macOS é a versão 3.2.
- JSON lido com `jq`. Hook sem a ferramenta de que precisa falha aberto: não bloqueia nada.
- Idempotente: rodar duas vezes deixa o mesmo resultado.
- Nenhum passo manual. O que a API do GitHub não permite fica fora da skill, com o motivo no README.
- Opção nova entra com valor padrão, para não quebrar quem já usa.
- Nunca token, senha ou chave em arquivo, commit ou comando: usar o login do `gh`.

## Nomes e textos

- Nomes de arquivos, variáveis, funções e mensagens em português, sem acento em nomes de arquivo e de variável.
- O motivo de uma correção vai no commit e no PR, não em comentário. Comentário explica o que o código não deixa claro, como uma limitação da API.

## Testes

- Comportamento novo ou corrigido ganha um caso de teste na pasta certa: `unitarios/` (uma parte isolada, com entrada simulada), `integracoes/` (partes juntas) ou `arquiteturas/` (regras de organização).
- O teste prova o comportamento pela interface (opções e saída do comando), não repete o código.

## Portas sem volta

Mudanças que não se desfazem com um revert pedem revisão atenta do Daniel e são marcadas no PR, com o rótulo `revisão: porta sem volta` e a seção "Porta sem volta". Os tipos (dados, fora do repositório, segurança e histórico) estão numa lista só, na tabela da skill `github-planejar-qa`; aqui ficam só os exemplos deste repositório: visibilidade de repositório ou de Project, licença, exclusão de dados no GitHub, tags e releases já publicados, o histórico do git e o comando `tarefas-executar` rodando de verdade.
