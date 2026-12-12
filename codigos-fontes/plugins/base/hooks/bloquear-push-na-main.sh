#!/bin/sh
# Proteção da main pelo Claude: bloqueia push direto, push forçado e exclusão da main (ou master),
# a exclusão pela API do GitHub e mudanças no core.hooksPath que desligariam o pre-push.
# Vale também onde o GitHub não aplica a proteção da branch (repositório privado no plano Free).
# Só olha as partes do comando que são chamadas reais de git ou gh, não o texto de mensagens,
# corpos de PR ou heredocs.
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada
mensagem="não envie, force nem apague a main. Crie uma branch de tarefa (skill git-criar-branch) e abra um PR (skill github-criar-pr)."

# Uma parte por linha: separa em ; & | e quebras de linha e fica só com as que começam por
# git ou gh (depois de espaços, parênteses, chaves, variáveis de ambiente, sudo, command ou exec).
partes=$(printf '%s\n' "$COMANDO" | tr ';' '\n' | tr '&' '\n' | tr '|' '\n' |
  sed -E -e 's/^[[:space:](){}!]*//' -e ':a' -e 's/^[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+//' -e 'ta' \
    -e 's/^(sudo|command|exec|time)[[:space:]]+//' |
  grep -E '^(git|gh)([[:space:]]|$)' || true)
[ -n "$partes" ] || exit 0

parte_contem() { printf '%s\n' "$partes" | grep -Eiq -- "$1"; }

if parte_contem '^gh[[:space:]]+api.*(DELETE|--method[[:space:]]+delete).*refs/heads/(main|master)'; then
  bloquear "$mensagem"
fi
if parte_contem '^git([[:space:]]+(-C[[:space:]]+[^[:space:]]+|-[^[:space:]]+))*[[:space:]]+(config|-c)[[:space:]].*core\.hookspath' &&
  ! parte_contem 'core\.hookspath[[:space:]=]+\.githooks([[:space:])]|$)'; then
  bloquear "não altere o core.hooksPath: ele mantém ativo o pre-push que protege a main."
fi

pushes=$(printf '%s\n' "$partes" | grep -Ei '^git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|-[^[:space:]]+))*[[:space:]]+push([[:space:]]|$)' || true)
[ -n "$pushes" ] || exit 0
if printf '%s\n' "$pushes" | grep -Eiq '([[:space:]]|:|\+)(main|master)([[:space:])]|$)'; then
  bloquear "$mensagem"
fi
branch=""
if [ -n "$DIRETORIO" ] && [ -d "$DIRETORIO" ]; then
  branch=$(git -C "$DIRETORIO" symbolic-ref --quiet --short HEAD 2>/dev/null || true)
fi
case "$branch" in
  main|master)
    printf '%s\n' "$pushes" | grep -Eq 'push.*[[:space:]][^[:space:]-][^[:space:]]*/[^[:space:]]+' || bloquear "$mensagem" ;;
esac
exit 0
