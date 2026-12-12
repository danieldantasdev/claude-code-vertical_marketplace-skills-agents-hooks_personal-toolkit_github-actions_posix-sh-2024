#!/bin/sh
# Uma volta do loop autônomo, dentro do container: roda o Claude Code com as instruções, com limite
# de tempo, e entrega a branch loop/volta num git bundle em /contexto. A máquina só lê esse bundle;
# nunca roda git dentro da pasta que o agente alterou.
# Uso (pelo tarefas-executar): volta MINUTOS
set -u
minutos=${1:-60}
git config --global --add safe.directory /trabalho
situacao=0
timeout "$((minutos * 60))" claude -p --dangerously-skip-permissions </contexto/instrucoes.md || situacao=$?
rm -f /contexto/volta.bundle
git -C /trabalho bundle create /contexto/volta.bundle refs/heads/loop/volta >/dev/null 2>&1 ||
  echo "aviso: não consegui gerar o bundle da branch loop/volta" >&2
exit "$situacao"
