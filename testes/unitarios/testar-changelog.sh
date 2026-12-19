#!/bin/sh
# Testa o comando changelog-versao com um CHANGELOG de exemplo.
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/changelog-versao"
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

arquivo="$dir/CHANGELOG.md"
cat >"$arquivo" <<'FIM'
# Histórico de mudanças

Texto de abertura.

## [Não lançado]

## [1.0.0] · Estrutura inicial - 2026-01-01

### Adicionado

- primeira versão
FIM

set +e
sh "$cmd" --checar --arquivo "$arquivo" 2>/dev/null; confere $? 1 "checar com Não lançado vazia"
sh "$cmd" --fechar v1.1.0 --tema "Tema" --arquivo "$arquivo" >/dev/null 2>&1; confere $? 2 "fechar com Não lançado vazia"
set -e

awk '/^## \[Não lançado\]/ { print; print ""; print "### Corrigido"; print ""; print "- corrige o build"; next } { print }' "$arquivo" >"$dir/t" && mv "$dir/t" "$arquivo"

set +e
sh "$cmd" --checar --arquivo "$arquivo"; confere $? 0 "checar com item em Não lançado"
set -e
sh "$cmd" --fechar v1.1.0 --tema "Correções" --data 2026-02-01 --arquivo "$arquivo" >/dev/null
confere "$(grep -c '^## \[1.1.0\] · Correções - 2026-02-01$' "$arquivo")" 1 "fechar cria o título da versão"
confere "$(awk '/^## \[Não lançado\]/{d=1;next} /^## /{d=0} d && NF' "$arquivo" | wc -l | tr -d ' ')" 0 "fechar esvazia Não lançado"
confere "$(sh "$cmd" --notas v1.1.0 --arquivo "$arquivo" | tr '\n' '|')" "### Corrigido||- corrige o build|" "notas da versão nova"
confere "$(sh "$cmd" --notas 1.0.0 --arquivo "$arquivo" | tail -1)" "- primeira versão" "notas da versão antiga"
confere "$(grep -c 'Texto de abertura' "$arquivo")" 1 "mantém o texto de abertura"
set +e
sh "$cmd" --fechar v1.1.0 --tema "De novo" --arquivo "$arquivo" >/dev/null 2>&1; confere $? 2 "não fecha a mesma versão duas vezes"
set -e

# Ordem decrescente: a versão fechada entra antes da primeira seção de versão menor.
ordem() { grep -o '^## \[[0-9.]*\]' "$1" | tr -d '#[] ' | tr '\n' ' '; }
base_ordem() {
  cat >"$1" <<'FIM'
# Histórico de mudanças

## [Não lançado]

### Corrigido

- corrige algo

## [1.0.0] · Estrutura inicial - 2026-01-01

- primeira versão

## [0.7.0] · Antiga - 2025-12-01

- versão antiga
FIM
}
base_ordem "$dir/abaixo.md"
sh "$cmd" --fechar v0.8.0 --tema "Meio" --data 2026-02-01 --arquivo "$dir/abaixo.md" >/dev/null
confere "$(ordem "$dir/abaixo.md")" "1.0.0 0.8.0 0.7.0 " "versão menor entra no meio, em ordem decrescente"
base_ordem "$dir/acima.md"
sh "$cmd" --fechar v1.1.0 --tema "Topo" --data 2026-02-01 --arquivo "$dir/acima.md" >/dev/null
confere "$(ordem "$dir/acima.md")" "1.1.0 1.0.0 0.7.0 " "versão maior entra no topo"
base_ordem "$dir/fim.md"
sh "$cmd" --fechar v0.1.0 --tema "Fim" --data 2026-02-01 --arquivo "$dir/fim.md" >/dev/null
confere "$(ordem "$dir/fim.md")" "1.0.0 0.7.0 0.1.0 " "versão menor que todas vai para o fim"
confere "$(sh "$cmd" --notas v0.8.0 --arquivo "$dir/abaixo.md" | tr '\n' '|')" "### Corrigido||- corrige algo|" "notas da versão fechada no meio"
confere "$(sh "$cmd" --notas v1.0.0 --arquivo "$dir/abaixo.md" | tr '\n' '|')" "- primeira versão|" "versão vizinha segue intacta"
confere "$(sed -n '/^## \[0.8.0\]/,/^## \[0.7.0\]/p' "$dir/abaixo.md" | grep -c '^$')" 3 "linhas em branco entre as seções"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
