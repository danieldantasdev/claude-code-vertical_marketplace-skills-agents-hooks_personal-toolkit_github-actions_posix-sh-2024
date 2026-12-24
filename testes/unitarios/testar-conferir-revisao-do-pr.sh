#!/bin/sh
# Testa o comando da seção "Revisão de código" da skill github-mesclar-pr, que mostra o que entrou depois do commit revisado:
# extrai o bloco da skill e o roda num repositório temporário, com um gh falso. Testa também que o merge recusado não apaga a branch.
# Uso: sh testes/unitarios/testar-conferir-revisao-do-pr.sh
set -eu
raiz=$(cd "$(dirname "$0")/../.." && pwd)
skill="$raiz/codigos-fontes/plugins/base/skills/github-mesclar-pr/SKILL.md"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() { # obtido esperado descrição
  if [ "$1" = "$2" ]; then printf 'ok %s\n' "$3"; else printf 'FALHA %s (esperado: %s, obtido: %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# shellcheck disable=SC2016 # crases do Markdown
sed -n '/^## Revisão de código$/,/^## Antes de mesclar$/p' "$skill" |
  sed -n '/^  ```sh$/,/^  ```$/p' | sed '/```/d; s/^  //' >"$tmp/bloco.sh"
confere "$(grep -c '^revisado=   #' "$tmp/bloco.sh")" 1 "o bloco começa pelo commit revisado, a preencher"

mkdir "$tmp/bin"
printf '#!/bin/sh\necho base\n' >"$tmp/bin/gh"
chmod +x "$tmp/bin/gh"
PATH="$tmp/bin:$PATH"
export PATH GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null
export GIT_AUTHOR_NAME=Teste GIT_AUTHOR_EMAIL=teste@example.com GIT_COMMITTER_NAME=Teste GIT_COMMITTER_EMAIL=teste@example.com

git init -q -b base "$tmp/origem"
cd "$tmp/origem"
novo() { printf '%s\n' "$1" >"$1"; git add "$1"; git commit -qm "$1"; } # arquivo e título
printf '1\n2\n3\n' >linhas
git add linhas
novo raiz
git switch -qc trabalho
novo um
novo dois
revisado=$(git rev-parse HEAD)
git switch -q base
novo da-base
git clone -q "$tmp/origem" "$tmp/clone"

publicar() { git update-ref refs/pull/7/head "$1"; }
rodar() { # shell; revisado em $revisado
  { echo "pr=7; dono_repo=dono/repo"; sed "s/^revisado= .*/revisado=$revisado/" "$tmp/bloco.sh"; } >"$tmp/rodar.sh"
  (cd "$tmp/clone" && "$1" "$tmp/rodar.sh" >"$tmp/saida" 2>"$tmp/erro")
}
sinais() { sed -nE 's/^ *([0-9]+|-): +[0-9a-f-]+ ([=<>!]) .* ([^ ]+)$/\2\3/p' "$tmp/saida" | tr '\n' ' '; }
manual() { grep -c '^diff --git' "$tmp/saida" || true; }

for shell in sh zsh; do
  command -v "$shell" >/dev/null 2>&1 || { echo "aviso: $shell não encontrado; casos pulados"; continue; }
  publicar trabalho
  rodar "$shell"
  confere "$(sinais)" "=um =dois " "$shell: nada entrou depois da revisão"
  confere "$(tail -1 "$tmp/saida")" "$revisado" "$shell: a última linha é o commit conferido"

  git switch -qC caso trabalho
  novo tres
  publicar caso
  rodar "$shell"
  confere "$(sinais)" "=um =dois >tres " "$shell: commit novo aparece com >"

  git rebase -q base
  publicar caso
  rodar "$shell"
  confere "$(sinais)" "=um =dois >tres " "$shell: depois do rebase, só o novo aparece com >"

  git switch -qC caso trabalho
  git merge -q --no-edit base
  publicar caso
  rodar "$shell"
  confere "$(sinais)$(manual)" "=um =dois 0" "$shell: base juntada sem conflito não traz nada a ler"
  echo escondido >um
  git commit -q --amend -a --no-edit
  publicar caso
  rodar "$shell"
  confere "$(manual)" 1 "$shell: mudança feita à mão no merge aparece"

  git switch -qC caso trabalho~1
  publicar caso
  rodar "$shell"
  confere "$(sinais)" "=um <dois " "$shell: commit revisado que saiu aparece com <"
done

certo=$revisado
revisado=
if rodar sh; then saiu=0; else saiu=1; fi
confere "$saiu$(grep -c 'falta o commit revisado' "$tmp/erro")" 11 "sem o commit revisado, para com o aviso"
revisado=0123456789012345678901234567890123456789
rodar sh || true
confere "$(sinais)" "" "commit que não existe não aparece como revisado"
confere "$(grep -c '^fatal' "$tmp/erro" | sed 's/[1-9][0-9]*/erro/')" erro "commit que não existe dá erro visível"
revisado=$certo

# O merge: recusado pela API, a branch fica; aceito, a branch é apagada
# shellcheck disable=SC2016 # crases do Markdown
sed -n '/^## Mesclar e limpar$/,$p' "$skill" | sed -n '/^```sh$/,/^```$/p' | sed '/^```$/,$d; /^```sh$/d' >"$tmp/merge.sh"
confere "$(grep -c 'pulls/.*/merge' "$tmp/merge.sh")" 1 "o primeiro bloco de Mesclar e limpar é o do merge"
cat >"$tmp/bin/gh" <<'FIM'
#!/bin/sh
printf '%s\n' "$*" >>"$REGISTRO"
case "$*" in
  *"-X PUT"*) exit "$SITUACAO" ;;
  *) echo ramo ;;
esac
FIM
REGISTRO="$tmp/registro"
export REGISTRO SITUACAO
mesclar() { # shell, situação do PUT e commit conferido
  : >"$REGISTRO"
  SITUACAO=$2
  { echo "pr=7; dono_repo=dono/repo; conferido=$3"; cat "$tmp/merge.sh"; } >"$tmp/rodar.sh"
  "$1" "$tmp/rodar.sh" >/dev/null 2>&1 || true
}
for shell in sh zsh; do
  command -v "$shell" >/dev/null 2>&1 || continue
  mesclar "$shell" 1 abc
  confere "$(grep -c 'X PUT.*sha=abc' "$REGISTRO")$(grep -c 'X DELETE' "$REGISTRO")" 10 "$shell: merge recusado não apaga a branch"
  mesclar "$shell" 0 abc
  confere "$(grep -c 'X DELETE.*heads/ramo' "$REGISTRO")" 1 "$shell: merge aceito apaga a branch"
  mesclar "$shell" 0 ""
  confere "$(grep -cE 'X (PUT|DELETE)' "$REGISTRO")" 0 "$shell: sem o commit conferido, nem mescla nem apaga"
done

# A branch que o GitHub já apagou: o DELETE falha, e o bloco só segue com o PR mesclado
cat >"$tmp/bin/gh" <<'FIM'
#!/bin/sh
printf '%s\n' "$*" >>"$REGISTRO"
case "$*" in
  *"-X DELETE"*) exit 1 ;;
  *"--jq .merged"*) echo "$MESCLADO" ;;
  *) echo ramo ;;
esac
FIM
export MESCLADO
{ echo "pr=7; dono_repo=dono/repo; conferido=abc"; cat "$tmp/merge.sh"; } >"$tmp/rodar.sh"
for shell in sh zsh; do
  command -v "$shell" >/dev/null 2>&1 || continue
  for situacao in "true 0" "false 1"; do
    MESCLADO=${situacao% *}
    : >"$REGISTRO"
    if "$shell" "$tmp/rodar.sh" >/dev/null 2>&1; then saiu=0; else saiu=1; fi
    confere "$saiu$(grep -c -- '--jq .merged' "$REGISTRO")" "${situacao#* }1" "$shell: DELETE que falha, com merged=$MESCLADO"
  done
done

# A limpeza, num clone de verdade, com a branch remota já apagada: termina sem erro e apaga a local
sed -n '/^## Mesclar e limpar$/,/^## Tarefa e Project$/p' "$skill" |
  awk '/^```sh$/ { n++; dentro = 1; next } /^```$/ { dentro = 0 } dentro && n == 2' >"$tmp/limpar.sh"
git init -q --bare -b main "$tmp/da-limpeza.git"
git clone -q "$tmp/da-limpeza.git" "$tmp/clone-da-limpeza" 2>/dev/null
(
  cd "$tmp/clone-da-limpeza" || exit 1
  git -c user.email=a@b -c user.name=a commit -q --allow-empty -m inicio
  git push -q origin HEAD:refs/heads/main 2>/dev/null
  git switch -q -c tarefa
) || true
for shell in sh zsh; do
  command -v "$shell" >/dev/null 2>&1 || continue
  git -C "$tmp/clone-da-limpeza" branch -q -f tarefa main 2>/dev/null || true
  if (cd "$tmp/clone-da-limpeza" && branch=tarefa "$shell" "$tmp/limpar.sh") >/dev/null 2>&1; then saiu=0; else saiu=1; fi
  confere "$saiu$(git -C "$tmp/clone-da-limpeza" branch --list tarefa | grep -c .)" 00 "$shell: a limpeza com a branch remota já apagada"
done

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
