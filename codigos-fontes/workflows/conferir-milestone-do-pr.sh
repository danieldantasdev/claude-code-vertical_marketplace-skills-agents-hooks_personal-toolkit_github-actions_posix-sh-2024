#!/bin/sh
# Confere que o PR e a tarefa que ele fecha ("Closes #N", "Fixes #N" ou "Resolves #N") têm milestone.
# Roda no workflow reutilizável modelo-changelog.yml, que traz este arquivo do repositório central.
# POSIX sh. Requer gh (só para ler a tarefa; se a API não deixar, avisa e segue: falha aberto).
#
# Uso: conferir-milestone-do-pr.sh [--aviso]
#   --aviso  os achados saem como aviso e o comando termina com 0 (padrão: erro, termina com 1)
# Entrada, por variáveis de ambiente:
#   MILESTONE_DO_PR  título da milestone do PR (vazio se não tiver)
#   CORPO_DO_PR      descrição do PR, onde está o "Closes #N"
#   REPOSITORIO      dono/repositório, para ler a tarefa

set -u

nivel=error
while [ $# -gt 0 ]; do
  case "$1" in
    --aviso) nivel=warning; shift ;;
    *) printf 'erro: opção desconhecida: %s\n' "$1" >&2; exit 2 ;;
  esac
done

achou=0
if [ -z "${MILESTONE_DO_PR:-}" ]; then
  printf '::%s::O PR está sem milestone. Anexe a milestone da tarefa (vX.Y.Z · Tema) antes de mesclar.\n' "$nivel"
  achou=1
fi

tarefas=$(printf '%s\n' "${CORPO_DO_PR:-}" | grep -Eio '(closes|fixes|resolves) +#[0-9]+' | grep -Eo '[0-9]+' | sort -un)
for n in $tarefas; do
  if milestone=$(gh api "repos/${REPOSITORIO:-}/issues/$n" --jq '.milestone.title // ""' 2>/dev/null); then
    if [ -z "$milestone" ]; then
      printf '::%s::A tarefa #%s, ligada por "Closes", está sem milestone.\n' "$nivel" "$n"
      achou=1
    fi
  else
    printf '::notice::Não consegui ler a tarefa #%s para conferir o milestone; pulei essa conferência.\n' "$n"
  fi
done

[ "$achou" -eq 0 ] && exit 0
[ "$nivel" = warning ] && exit 0
exit 1
