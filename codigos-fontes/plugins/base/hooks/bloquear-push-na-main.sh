#!/bin/sh
# Proteção da main pelo Claude: bloqueia push direto, push forçado e exclusão da main (ou master),
# a exclusão pela API do GitHub e mudanças no core.hooksPath que desligariam o pre-push.
# Vale também onde o GitHub não aplica a proteção da branch (repositório privado no plano Free).
# Olha as chamadas de git e gh em qualquer posição do comando (depois de env, if, sh -c, $( ou
# xargs, por exemplo), sem o corpo dos heredocs que só gravam texto. Um texto entre aspas que
# traga "git push ... main" é lido como chamada; o texto que só cita o push, sem o comando, não.
# No push sem a branch escrita, vale a do repositório que o comando aponta (cd, pushd, git -C,
# --git-dir) ou a branch para a qual o próprio comando mudou antes nela. Na dúvida (caminho com variável, por exemplo), deixa passar.
# shellcheck source=comum.sh
. "$(dirname -- "$0")/comum.sh"
ler_entrada
mensagem="não envie, force nem apague a main. Crie uma branch de tarefa (skill git-criar-branch) e abra um PR (skill github-criar-pr)."

partes=$(partes_do_comando)
[ -n "$partes" ] || exit 0

parte_contem() { printf '%s\n' "$partes" | grep -Eiq -- "$1"; }

apagar='((-X[[:space:]]*|--method[[:space:]=]+)delete([[:space:]]|$))'
ramo='refs/heads/(main|master)/*([^[:alnum:]_./-]|$)'
if parte_contem "^gh[[:space:]]+api.*(${apagar}.*${ramo}|${ramo}.*${apagar})"; then
  bloquear "$mensagem"
fi
# core.hooksPath: só bloqueia o que muda ou apaga o valor; ler é livre.
aviso_hookspath="não altere o core.hooksPath: ele mantém ativo o pre-push que protege a main."
printf '%s\n' "$partes" | grep -Ei 'core\.hookspath' | while IFS= read -r parte; do
  # git -c core.hooksPath=VALOR <comando>: troca a pasta de hooks só para aquele comando
  if printf '%s\n' "$parte" | grep -Eiq '^git([[:space:]]+[^[:space:]]+)*[[:space:]]+-c[[:space:]]+core\.hookspath=' &&
    ! printf '%s\n' "$parte" | grep -Eiq -- '-c[[:space:]]+core\.hookspath=\.githooks([[:space:])]|$)'; then
    echo bloquear
  fi
  # git config ...: leitura passa; definir outro valor ou apagar é bloqueado
  printf '%s\n' "$parte" | grep -Eiq '^git([[:space:]]+(-C[[:space:]]+[^[:space:]]+|-[^[:space:]]+))*[[:space:]]+config[[:space:]]' || continue
  if printf '%s\n' "$parte" | grep -Eiq -- '(--unset(-all)?|[[:space:]]unset)[[:space:]]'; then echo bloquear; continue; fi
  if printf '%s\n' "$parte" | grep -Eiq -- '[[:space:]](--get(-all|-regexp)?|-l|--list|get|list)([[:space:]]|$)'; then continue; fi
  if printf '%s\n' "$parte" | grep -Eiq 'core\.hookspath[[:space:])]*["'"'"']?[[:space:]]*$'; then continue; fi
  printf '%s\n' "$parte" | grep -Eiq 'core\.hookspath[[:space:]=]+\.githooks([[:space:])]|$)' || echo bloquear
done | grep -q bloquear && bloquear "$aviso_hookspath"

pushes=$(printf '%s\n' "$partes" | grep -Ei '^git([[:space:]]+(-[Cc][[:space:]]+[^[:space:]]+|-[^[:space:]]+))*[[:space:]]+push([[:space:]]|$)' || true)
alvos=$(alvos_do_git push)
pushes=$(printf '%s\n' "$pushes" "$(printf '%s\n' "$alvos" | sed -n "s/^.*$(printf '\037')//p")" | grep . || true)
[ -n "$pushes" ] || exit 0
# --mirror e --all enviam todos os ramos, a main entre eles
if printf '%s\n' "$pushes" | grep -Eiq '[[:space:]]--(mirror|all)([[:space:]]|$)'; then
  bloquear "$mensagem"
fi
if printf '%s\n' "$pushes" | grep -Eiq '([[:space:]]|:|\+|refs/heads/)["'"'"']?(main|master)([^[:alnum:]_./-]|$)'; then
  bloquear "$mensagem"
fi
[ -n "$alvos" ] || alvos=$(printf '%s\037\037\037\037%s' "${DIRETORIO:-$PWD}" "$pushes" | tr '\n' ' ')
printf '%s\n' "$alvos" | while IFS= read -r alvo; do
  ramo_atual=$(printf '%s\n' "$alvo" | cut -d "$(printf '\037')" -f 4)
  [ -n "$ramo_atual" ] || ramo_atual=$(git_no_alvo "$alvo" symbolic-ref --quiet --short HEAD)
  case $ramo_atual in
    main|master)
      printf '%s\n' "${alvo##*"$(printf '\037')"}" | sed -E 's/[<>]+[[:space:]]*[^[:space:]]+//g' |
        grep -Eq 'push.*[[:space:]][^[:space:]-][^[:space:]]*/[^[:space:]]+' || echo bloquear ;;
  esac
done | grep -q bloquear && bloquear "$mensagem"
exit 0
