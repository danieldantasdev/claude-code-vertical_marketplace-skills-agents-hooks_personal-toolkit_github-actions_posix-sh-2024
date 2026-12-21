# Padrões

As regras que este repositório segue. O agente lê este arquivo antes de mudar algo, e o `revisor-de-codigo` confere o diff contra ele. Uma regra nova entra aqui quando a mesma correção aparece duas vezes (skill `github-fazer-retrospectiva`). Os termos seguem o [glossário](documentacoes/glossario.md).

## Régua de qualidade

| O que | Exigência |
| --- | --- |
| Código ou conteúdo que vai para a `main` | Produção: testado, revisado e coerente com o glossário |
| Protótipo ou experimento | Fica fora da `main`, numa branch própria; a decisão que ele tomou vira tarefa ou ADR, e o resto é apagado |

## Regras

(preencher: as regras de código ou de texto deste repositório, uma por linha, por exemplo "Nenhum exemplo de código sem teste em `testes/`")

## Diagramas

| Regra | Como conferir |
| --- | --- |
| O diagrama de arquitetura é Mermaid, em arquivo `.md` de `documentacoes/diagramas/<tipo>/`; só as pastas de tipo ficam ali (`contexto`, `conteineres`, `processos`, `sequencias`, `estados`, `dados`, `linhas-do-tempo`) | `ls documentacoes/diagramas` |
| Cada arquivo traz o título, a pergunta que o diagrama responde, o bloco Mermaid, a legenda e a linha "Última conferência: AAAA-MM-DD"; os rótulos seguem o glossário e ficam em português | A skill `documentacao-criar-diagramas` cria no formato; o `revisor-de-codigo` confere o diff |
| Todo diagrama está na tabela do `README.md` de `documentacoes/diagramas/`, por assunto | O `revisor-de-codigo` |
| Mudou a arquitetura ou o processo que um diagrama mostra: o mesmo PR atualiza o diagrama e a data | O item "Diagramas conferidos" do corpo do PR |

## Portas sem volta

Mudanças que não se desfazem com um revert pedem revisão atenta e são marcadas no PR, com o rótulo `revisão: porta sem volta` e a seção "Porta sem volta". Os tipos estão na tabela da skill `github-planejar-qa`; aqui ficam só os exemplos deste repositório (preencher; por exemplo: migração de dados, publicação de uma versão ou de um livro).
