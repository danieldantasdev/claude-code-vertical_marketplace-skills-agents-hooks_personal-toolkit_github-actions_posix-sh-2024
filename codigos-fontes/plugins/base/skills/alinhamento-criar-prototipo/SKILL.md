---
name: alinhamento-criar-prototipo
description: Responde uma dúvida de forma ou de comportamento com duas ou três variantes descartáveis, construídas numa branch de protótipo, para o usuário escolher antes de qualquer tarefa definitiva; a escolha vira decisão escrita e o resto é apagado. Use quando uma pergunta da entrevista não se resolve em conversa (como uma tela, um layout de EPUB, uma capa ou o comportamento de uma API externa) ou quando o usuário pedir um protótipo.
---

# Protótipo descartável

Algumas decisões não se tomam em texto: é preciso ver, clicar ou rodar. O protótipo existe para tirar uma decisão da frente. Ele não é código de produção, não entra na `main` e é apagado depois da escolha.

## Quando usar

- Durante a skill `alinhamento-entrevistar-mudanca`, quando uma pergunta fica aberta porque depende de ver o resultado.
- Antes da skill `github-criar-spec`, para que a spec já registre a variante escolhida.

Se a dúvida se resolve com uma frase, não é caso de protótipo.

## Passos

1. **Escrever a pergunta** que o protótipo responde, em uma frase, e os critérios de escolha (por exemplo: "legível em tela de 6 polegadas", "menos de 3 chamadas à API").
2. **Criar a branch** `prototipo/{resumo}` a partir da `main`. Ela não tem tarefa nem PR e nunca é mesclada.
3. **Construir duas ou três variantes**, lado a lado, no menor tamanho que ainda responde a pergunta: uma pasta por variante, ou uma rota, ou um capítulo de teste. Sem testes nem acabamento; pode usar um subagente para construir enquanto a conversa continua.
4. **Mostrar ao usuário** como ver cada variante (comando, caminho, captura de tela) e os prós e contras de cada uma contra os critérios.
5. **Registrar a escolha** onde ela vai ser usada: na spec, na tarefa ou num ADR, se for difícil de reverter. Termos novos vão para o glossário (skill `documentacao-manter-glossario`).
6. **Apagar o protótipo:** a branch local e a remota, se foi enviada. O que for útil da variante escolhida entra depois, pela tarefa, com testes.

## Num livro

Variantes de capa, de diagramação do EPUB (tabelas, figuras, blocos de código) ou da ordem de um capítulo. Gerar o EPUB de cada uma e abrir no Kindle Previewer antes de escolher.

## Regras

- Nunca mesclar uma branch de protótipo, nem copiar código dela sem passar por uma tarefa.
- Cada variante responde à mesma pergunta; variante que muda a pergunta vira outro protótipo.
- Tudo em português.
