#!/bin/sh
# Testes do comando versao-publicar (CD) com git de verdade, um remoto local e gh simulado no
# PATH. Nada sai da máquina.
# Uso: sh testes/integracoes/testar-versao-publicar.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/versao-publicar"
base_teste=$(mktemp -d)
trap 'rm -rf "$base_teste"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# gh simulado: registra as chamadas e aplica o --jq de verdade; a consulta de milestones acha a 7 e a 8 só na segunda página, ou
# nenhuma, com SEM_MILESTONE. FALHAR (trecho do comando) faz a chamada falhar.
mkdir "$base_teste/falsos"
cat >"$base_teste/falsos/gh" <<'GH'
#!/bin/sh
printf '%s\n' "$*" >>"$FALSO_DIR/gh.log"
case "$*" in
  *"${FALHAR:-nada a falhar}"*) exit 1 ;;
  *"milestones?state=open"*)
    for filtro in "$@"; do :; done
    { echo '[{"number":5,"title":"v2.1.0-beta"},{"number":6,"title":"v9.0.0 · Outra"}]'
      case "$*" in *--paginate*) [ -n "${SEM_MILESTONE:-}" ] || echo '[{"number":7,"title":"v2.1.0 · Publicação automática"},{"number":8,"title":"v2.1.0"},{"number":9,"title":"v2.1.5"}]' ;; esac
    } | jq -r "$filtro" ;;
esac
exit 0
GH
chmod +x "$base_teste/falsos/gh"
export FALSO_DIR="$base_teste" PATH="$base_teste/falsos:$PATH"
: >"$base_teste/gh.log"

git init -q --bare "$base_teste/remoto.git"
git clone -q "$base_teste/remoto.git" "$base_teste/clone" 2>/dev/null
cd "$base_teste/clone" || exit 1
git config user.name teste; git config user.email teste@example.invalid
git checkout -q -b main

tag_remota() { git ls-remote --tags "$base_teste/remoto.git" "refs/tags/$1^{}" | cut -c1-7; }

# 1. Só "Não lançado": nada a publicar
printf '# Histórico\n\n## [Não lançado]\n\n- item\n' >CHANGELOG.md
git add -A && git commit -qm inicial && git push -q origin main
saida=$(sh "$cmd" --mover-principal --fechar-milestone)
confere "$(printf '%s\n' "$saida" | grep -c '^publicou=não$')" 1 "sem versão fechada: não publica"
confere "$(git ls-remote --tags "$base_teste/remoto.git" | wc -l | tr -d ' ')" 0 "sem versão fechada: nenhuma tag"

# 2. Versão fechada sem tag: publica, move a principal e fecha a milestone
printf '# Histórico\n\n## [Não lançado]\n\n## [2.1.0] · Publicação automática - 2026-12-13\n\n### Adicionado\n\n- CD\n\n## [2.0.0] · Antes - 2026-12-12\n\n- antigo\n' >CHANGELOG.md
git commit -qam "fecha a 2.1.0" && git push -q origin main
saida=$(GITHUB_OUTPUT="$base_teste/saida" sh "$cmd" --mover-principal --fechar-milestone)
commit=$(git rev-parse --short=7 HEAD)
confere "$(printf '%s\n' "$saida" | grep -c '^publicou=sim$')" 1 "versão nova: publica"
confere "$(grep -c '^tag=v2.1.0$' "$base_teste/saida")" 1 "saída tag=v2.1.0 no GITHUB_OUTPUT"
confere "$(tag_remota v2.1.0)" "$commit" "tag v2.1.0 enviada no commit do merge"
confere "$(git cat-file -p v2.1.0 | sed -n '6p')" "v2.1.0 · Publicação automática" "tag anotada com o título da milestone"
confere "$(tag_remota v2)" "$commit" "tag principal v2 movida"
confere "$(grep -c '^release create v2.1.0 --title v2.1.0 · Publicação automática --notes-file .* --generate-notes --verify-tag$' "$base_teste/gh.log")" 1 "release criado com título e notas"
confere "$(grep -c 'milestones/7 -f state=closed$' "$base_teste/gh.log")" 1 "milestone fechada"

# 3. Rodar de novo não repete nada
: >"$base_teste/gh.log"
saida=$(sh "$cmd" --mover-principal --fechar-milestone)
confere "$(printf '%s\n' "$saida" | grep -c '^publicou=não$')" 1 "tag já existe: não publica de novo"
confere "$(wc -l <"$base_teste/gh.log" | tr -d ' ')" 0 "tag já existe: nenhuma chamada ao gh"

# 4. Sem --mover-principal, a principal fica onde está
printf '# Histórico\n\n## [Não lançado]\n\n## [2.1.1] · Correção - 2026-12-14\n\n- ajuste\n\n## [2.1.0] · Publicação automática - 2026-12-13\n\n- CD\n' >CHANGELOG.md
git commit -qam "fecha a 2.1.1" && git push -q origin main
saida=$(SEM_MILESTONE=1 sh "$cmd" --fechar-milestone)
confere "$(printf '%s\n' "$saida" | grep -c '^Nenhuma milestone aberta de v2.1.1.$') $(grep -c 'state=closed' "$base_teste/gh.log")" "1 0" "sem milestone aberta: diz isso e não fecha nenhuma"
confere "$(tag_remota v2.1.1)" "$(git rev-parse --short=7 HEAD)" "sem --mover-principal: publica a 2.1.1"
confere "$(tag_remota v2)" "$commit" "sem --mover-principal: v2 não muda"

# 5. Clone com a tag principal desatualizada: a remota foi movida depois da última busca
git update-ref refs/tags/v2 "$(git rev-list --max-parents=0 HEAD)"
saida=$(sh "$cmd" --mover-principal 2>&1); codigo=$?
confere "$codigo" 0 "principal desatualizada, nada a publicar: sai com 0"
confere "$(printf '%s\n' "$saida" | grep -c '^publicou=não$')" 1 "principal desatualizada, nada a publicar: não publica"
git update-ref refs/tags/v2 "$(git rev-list --max-parents=0 HEAD)"
printf '# Histórico\n\n## [Não lançado]\n\n## [2.1.2] · Correção - 2026-12-15\n\n- ajuste\n' >CHANGELOG.md
git commit -qam "fecha a 2.1.2" && git push -q origin main
saida=$(sh "$cmd" --mover-principal 2>&1); codigo=$?
confere "$codigo" 0 "principal desatualizada, versão nova: sai com 0"
confere "$(tag_remota v2)" "$(git rev-parse --short=7 HEAD)" "principal desatualizada, versão nova: publica e move a v2"

# 6. A tag da versão só existe no remoto: a busca a traz e nada é publicado de novo
git update-ref -d refs/tags/v2.1.2
saida=$(sh "$cmd" 2>&1); codigo=$?
confere "$codigo" 0 "tag só no remoto: sai com 0"
confere "$(printf '%s\n' "$saida" | grep -c '^publicou=não$')" 1 "tag só no remoto: não publica de novo"

# 7. Busca das tags que falha para o comando
sh "$cmd" --remoto nao-existe >/dev/null 2>&1; codigo=$?
confere "$([ "$codigo" -ne 0 ] && echo falhou || echo passou)" falhou "busca das tags que falha: sai com erro"

# 8. Lista de milestones que falha: a versão sai, com o aviso de que a milestone ficou aberta
printf '# Histórico\n\n## [Não lançado]\n\n## [2.1.3] · Correção - 2026-12-16\n\n- ajuste\n' >CHANGELOG.md
git commit -qam "fecha a 2.1.3" && git push -q origin main
: >"$base_teste/gh.log"
saida=$(GITHUB_ACTIONS='' FALHAR='milestones?' sh "$cmd" --fechar-milestone 2>"$base_teste/erro"); codigo=$?
confere "$codigo $(printf '%s\n' "$saida" | grep -c '^publicou=sim$')" "0 1" "milestones ilegíveis: a versão é publicada"
confere "$(grep -c 'milestones?' "$base_teste/gh.log")" 1 "milestones ilegíveis: a lista foi pedida"
confere "$(grep -c '^aviso: não consegui listar as milestones; feche a de v2.1.3 à mão$' "$base_teste/erro") $(printf '%s\n' "$saida" | grep -c 'Nenhuma milestone')" "1 0" "milestones ilegíveis: avisa, sem dizer que não há milestone"

printf '# Histórico\n\n## [Não lançado]\n\n## [2.1.4] · Correção - 2026-12-17\n\n- ajuste\n' >CHANGELOG.md
git commit -qam "fecha a 2.1.4" && git push -q origin main
GITHUB_ACTIONS=true FALHAR='milestones?' sh "$cmd" --fechar-milestone >/dev/null 2>"$base_teste/erro"
confere "$(grep -c '^::warning::não consegui listar as milestones; feche a de v2.1.4 à mão$' "$base_teste/erro")" 1 "milestones ilegíveis no GitHub Actions: o aviso aparece no resumo"

# 9. Milestone com o título só da versão, sem tema
printf '# Histórico\n\n## [Não lançado]\n\n## [2.1.5] · Correção - 2026-12-18\n\n- ajuste\n' >CHANGELOG.md
git commit -qam "fecha a 2.1.5" && git push -q origin main
sh "$cmd" --fechar-milestone >/dev/null
confere "$(grep -c 'milestones/9 -f state=closed$' "$base_teste/gh.log")" 1 "milestone só com a versão no título: fechada"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
