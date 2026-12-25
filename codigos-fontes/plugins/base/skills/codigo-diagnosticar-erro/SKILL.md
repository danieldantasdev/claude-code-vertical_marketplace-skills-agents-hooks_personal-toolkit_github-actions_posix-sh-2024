---
name: codigo-diagnosticar-erro
description: Investiga um erro a partir de uma reprodução que falha, não de uma teoria; transforma a reprodução num teste automatizado antes de corrigir, acha a causa e corrige com o teste passando. Use quando o usuário relatar um erro, um comportamento inesperado ou um teste quebrado, ou pedir para investigar ou corrigir uma falha.
---

# Diagnosticar um erro

Correção feita a partir de um palpite costuma tratar o sintoma. Aqui a ordem é fixa: primeiro reproduzir, depois provar com um teste, só então procurar a causa e corrigir.

## 1. Reproduzir

- Juntar o relato: o que foi feito, o que aconteceu, o que era esperado, versão, sistema e a mensagem de erro inteira.
- Rodar até ver a falha acontecer. Sem reprodução, não há correção: pedir ao usuário o que falta (passos, arquivo de entrada, saída completa).
- Reduzir ao menor caso que ainda falha.
- **Erro em instrução de agente ou de skill:** a reprodução é um ensaio. Rodar o agente ou a skill com o texto antigo, antes de corrigir, num caso que leve ao erro, e levar o que foi feito à tarefa e ao PR. Skill ou agente que muda arquivos, histórico ou o GitHub é ensaiado num repositório descartável. Sem como ensaiar, o PR diz por que não foi possível, e só nesse caso se corrige sem reprodução: o caso do relato faz as vezes dela.

## 2. Transformar em teste

Escrever um teste automatizado, na pasta certa de `testes/`, que reproduz a falha pela interface pública (opções e saída de um comando, função exportada). Rodar e **ver o teste falhar pelo motivo certo**. Teste que passa antes da correção não prova nada.

Em instrução de agente ou de skill, o teste confere a frase, e não o comportamento: este só o ensaio mostra.

## 3. Achar a causa

- Levantar hipóteses e testar uma de cada vez, com evidência: log, `sh -x`, um valor impresso, um `git bisect` entre a última versão boa e a ruim.
- Antes de mudar código que parece estranho, procurar o motivo dele no histórico (`git log -S`, `git blame`) e nos ADRs: pode ser proposital.
- Parar quando a causa explicar todos os sintomas, não só o primeiro.

## 4. Corrigir

- A menor mudança que resolve a causa, com o teste novo passando e os antigos também.
- Procurar o mesmo erro em outros lugares (`grep`) e cobrir com teste o que encontrar.
- **Erro em instrução:** conferir o texto novo contra o caso reproduzido em cada arquivo mudado, ensaiando de novo (sem ensaio, lendo contra o caso do relato). A mesma regra escrita de outro jeito num deles pode não cobrir o caso (PR 297).
- Sem comentário explicando a correção no código: o motivo vai no commit e no PR.

## 5. Registrar

- Tarefa `bugfix` (ou `hotfix`, se urgente) pela skill `github-criar-tarefa`, se ainda não existir, com a reprodução no corpo.
- No PR, a causa em uma frase, a reprodução e o teste que a cobre.
- Se o erro veio de uma regra que não estava escrita, propor a regra no `PADROES.md`.

## Regras

- Nunca desligar ou apagar um teste para o erro sumir.
- Nunca declarar corrigido sem rodar a reprodução de novo. Sem como ensaiar uma instrução, dizer que ficou sem conferir.
- Tudo em português.
