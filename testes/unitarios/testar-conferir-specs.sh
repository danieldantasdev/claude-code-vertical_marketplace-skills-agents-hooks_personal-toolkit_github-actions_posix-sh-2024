#!/bin/sh
# Testes do conferir-specs.sh, com repositórios de mentira (em caminho com espaço).
# Uso: sh testes/unitarios/testar-conferir-specs.sh
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-specs.sh"
base=$(mktemp -d)
trap 'rm -rf "$base"' EXIT
tmp="$base/com espaço"
falhas=0

# repõe um repositório com uma spec certa, em andamento
prepara() {
  rm -rf "$tmp"
  mkdir -p "$tmp/documentacoes/especificacoes" "$tmp/src"
  spec="$tmp/documentacoes/especificacoes/exporta-epub.md"
  cat >"$spec" <<'FIM'
# Exporta EPUB

- **Issue-mãe:** [#12](https://github.com/dono/repo/issues/12)
- **Situação:** em andamento
- **Descreve:** `src/`, `src/ainda-nao-existe.sh`

Texto de apoio.

## Problema
## Solução
## Histórias de uso
## Decisões
## Testes
## Fora do escopo
FIM
}
# muda EXPRESSAO: aplica o sed na spec (o -i do macOS é diferente do GNU)
muda() { sed "$1" "$spec" >"$base/nova" && cat "$base/nova" >"$spec"; }

# espera CÓDIGO TRECHO DESCRIÇÃO: roda o comando; trecho vazio exige saída vazia
espera() {
  codigo=0
  saida=$(sh "$cmd" "$tmp" 2>&1) || codigo=$?
  certo=sim
  [ "$codigo" = "$1" ] || certo=nao
  if [ -z "$2" ]; then
    [ -z "$saida" ] || certo=nao
  else
    printf '%s\n' "$saida" | grep -qF -- "$2" || certo=nao
    # um defeito, um achado: a mudança não pode disparar outra regra junto
    [ "$(printf '%s\n' "$saida" | wc -l | tr -d ' ')" = 1 ] || certo=nao
  fi
  if [ "$certo" = sim ]; then printf 'ok    %s\n' "$3"
  else printf 'FALHA %s (código %s): %s\n' "$3" "$codigo" "$saida"; falhas=$((falhas + 1)); fi
}

prepara; espera 0 "" "spec certa, em andamento, com caminho que ainda não nasceu"

prepara; muda 's/em andamento$/em vigor/'
espera 1 "descreve um caminho que não existe: src/ainda-nao-existe.sh" "em vigor com caminho que não existe"
: >"$tmp/src/ainda-nao-existe.sh"
espera 0 "" "em vigor com todos os caminhos"

prepara; muda '/Issue-mãe/d'; espera 1 "Issue-mãe" "sem a issue-mãe"
prepara; muda 's/\[#12\](.*)/#12/'; espera 1 "Issue-mãe" "issue-mãe sem link"
prepara; muda 's/\[#12\]/[#99]/'; espera 1 "Issue-mãe" "número diferente do link"
prepara; muda 's/em andamento$/pronta/'; espera 1 'veio "pronta"' "situação fora das duas"
prepara; muda '/Situação/d'; espera 1 'veio ""' "sem a situação"
prepara; muda '/Descreve/d'; espera 1 "Descreve" "sem os caminhos"
prepara
# shellcheck disable=SC2016 # as crases são o texto procurado, não expansão
muda 's/`src\/`/src\//'; espera 1 "e veio: src/" "um caminho sem crases no meio dos certos"
prepara
# shellcheck disable=SC2016 # as crases são o texto procurado, não expansão
muda 's/nao-existe.sh`/nao-existe.sh` (previsto)/'; espera 1 "(previsto)" "texto depois do caminho"
prepara; muda '/^## Testes/d'; espera 1 '"## Testes"' "sem uma seção"
prepara; muda 's/^## Testes/### Testes/'; espera 1 '"## Testes"' "seção com outro nível"

# a linha certa no lugar errado não vale
prepara; muda '/Situação/d'; printf '\n- **Situação:** em vigor\n' >>"$spec"
espera 1 'veio ""' "situação fora do cabeçalho"

prepara; rm -rf "$tmp/documentacoes/especificacoes"; espera 0 "" "repositório sem a pasta"
prepara; rm "$spec"; espera 0 "" "pasta sem nenhuma spec"

codigo=0; sh "$cmd" "$base/nao-existe" >/dev/null 2>&1 || codigo=$?
if [ "$codigo" = 2 ]; then echo "ok    pasta que não existe sai com 2"
else echo "FALHA pasta que não existe saiu com $codigo"; falhas=$((falhas + 1)); fi

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
