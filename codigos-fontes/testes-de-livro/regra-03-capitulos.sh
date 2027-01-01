#!/bin/sh
# Regra 3: todo capítulo e apêndice listado no _quarto.yml existe, todo .qmd do projeto está
# listado (nenhum fica órfão) e o título de cada parte é "Parte I · Nome", com o número romano na
# ordem: o PDF mostra só o que está no título, e sem isso a parte sai sem número, sem aviso.
# Limites: só vê a parte com "part:" numa linha e o título na mesma linha, ou o arquivo .qmd dela;
# não vê a escrita entre chaves ({part: ...}) nem diz se o nome tem outro "·", que quebra a linha.
# Uso: sh regra-03-capitulos.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
iniciar "${1:-.}" "${2:-}"

if [ ! -f "$pasta/_quarto.yml" ]; then
  falha "$pasta/_quarto.yml não existe"
  terminar
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
grep -oE '[A-Za-z0-9_./-]+\.qmd' "$pasta/_quarto.yml" | sort -u >"$tmp/listados"
textos_qmd | sed "s|^$pasta/||" | sort -u >"$tmp/existentes"

faltando=$(comm -23 "$tmp/listados" "$tmp/existentes")
orfaos=$(comm -13 "$tmp/listados" "$tmp/existentes")
if [ -z "$faltando" ]; then ok "todo arquivo listado no _quarto.yml existe"; else falha "listados no _quarto.yml e ausentes: $(echo "$faltando" | tr '\n' ' ')"; fi
if [ -z "$orfaos" ]; then ok "nenhum .qmd órfão"; else falha ".qmd fora do _quarto.yml: $(echo "$orfaos" | tr '\n' ' ')"; fi

partes=$(LC_ALL=C awk -v pasta="$pasta" '
  function romano(n,   i, r) {
    split("10 9 5 4 1", valor, " "); split("X IX V IV I", letra, " ")
    for (i = 1; i <= 5; i++) while (n >= valor[i]) { r = r letra[i]; n -= valor[i] }
    return r
  }
  # O título da parte escrita num .qmd é o primeiro "# " dele
  function do_arquivo(arquivo,   linha, titulo) {
    while ((getline linha <arquivo) > 0) if (sub(/^# +/, "", linha)) { sub(/ *[{][^}]*[}] *$/, "", linha); titulo = linha; break }
    close(arquivo)
    return titulo
  }
  { sub(/\r$/, "") }
  /^[^ \t#]/ { livro = /^book:/ }
  livro && sub(/^[ \t]*(-[ \t]+)?part:[ \t]*/, "") {
    aspa = substr($0, 1, 1)
    if (aspa == "\"" || aspa == "\047") { $0 = substr($0, 2); sub(aspa ".*$", "") } else sub(/([ \t]+#.*|[ \t]+)$/, "")
    if ($0 ~ /[.]qmd$/) $0 = do_arquivo(pasta "/" $0)
    comeco = "Parte " romano(++n) " · "
    if (index($0, comeco) != 1 || substr($0, length(comeco) + 1) !~ /[^ \t]/) printf "%s\"%s\" (esperado \"%sNome\")", (achou++ ? "; " : ""), $0, comeco
  }
' "$pasta/_quarto.yml")
if [ -z "$partes" ]; then ok "toda parte se chama \"Parte N · Nome\", na ordem"; else falha "parte sem o número no título ou fora da ordem: $partes"; fi
terminar
