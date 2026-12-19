#!/bin/sh
# Testes do conferir-milestone-do-pr.sh, com um gh simulado no PATH.
# Uso: sh testes/unitarios/testar-conferir-milestone-do-pr.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-milestone-do-pr.sh"
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# gh simulado: a tarefa 1 tem milestone, a 2 não tem, a 3 não existe (erro da API)
cat >"$falso/gh" <<'GH'
#!/bin/sh
case "$2" in
  repos/dono/repo/issues/1) echo "v2.8.0 · Tema" ;;
  repos/dono/repo/issues/2) echo "" ;;
  *) exit 1 ;;
esac
GH
chmod +x "$falso/gh"
PATH="$falso:$PATH"
export PATH REPOSITORIO=dono/repo

roda() { MILESTONE_DO_PR=$1 CORPO_DO_PR=$2 sh "$cmd" ${3:+"$3"} 2>&1; }

saida=$(roda "v2.8.0 · Tema" "Closes #1"); estado=$?
confere "$estado" 0 "PR e tarefa com milestone passam"

saida=$(roda "" "Closes #1"); estado=$?
confere "$estado" 1 "PR sem milestone falha"
confere "$saida" "::error::O PR está sem milestone. Anexe a milestone da tarefa (vX.Y.Z · Tema) antes de mesclar." "mensagem de erro do PR sem milestone, em português"

saida=$(roda "v2.8.0 · Tema" "Closes #2"); estado=$?
confere "$estado" 1 "tarefa sem milestone falha"
confere "$saida" "::error::A tarefa #2, ligada por \"Closes\", está sem milestone." "mensagem de erro da tarefa sem milestone"

saida=$(roda "" "Closes #2" --aviso); estado=$?
confere "$estado" 0 "com --aviso não falha"
confere "$(printf '%s\n' "$saida" | grep -c '^::warning::')" 2 "com --aviso os dois achados viram aviso"

saida=$(roda "v2.8.0 · Tema" "Fixes #1 e resolves #2"); estado=$?
confere "$estado" 1 "lê Closes, Fixes e Resolves em qualquer caixa"

saida=$(roda "v2.8.0 · Tema" "sem tarefa ligada"); estado=$?
confere "$estado" 0 "PR sem Closes só confere o milestone do PR"

saida=$(roda "v2.8.0 · Tema" "Closes #3"); estado=$?
confere "$estado" 0 "tarefa que a API não deixa ler não bloqueia (falha aberto)"
confere "$(printf '%s\n' "$saida" | grep -c '^::notice::')" 1 "avisa que não conseguiu ler a tarefa"

sh "$cmd" --outra >/dev/null 2>&1
confere "$?" 2 "recusa opção desconhecida"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
