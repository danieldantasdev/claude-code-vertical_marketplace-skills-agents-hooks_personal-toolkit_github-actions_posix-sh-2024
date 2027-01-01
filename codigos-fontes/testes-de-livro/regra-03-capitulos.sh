#!/bin/sh
# Regra 3: todo capítulo e apêndice listado no _quarto.yml existe, todo .qmd do projeto está
# listado (nenhum fica órfão) e o título de cada parte é "Parte I · Nome", com o número romano na
# ordem: o PDF mostra só o que está no título, e sem isso a parte sai sem número, sem aviso.
# O título vem na linha do "part:" ou, na parte que é um arquivo .qmd, do "title:" ou do primeiro "# "
# dele. Limites: o título em outra linha do YAML (part: >-) reprova mesmo certo; não vê a parte escrita
# entre chaves ({part: ...}) nem diz se o nome tem outro "·", que quebra a linha na abertura.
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
  # O valor de um campo do YAML, sem as aspas nem o comentário do fim
  function valor_de(texto,   aspa) {
    aspa = substr(texto, 1, 1)
    if (aspa == "\"" || aspa == "\047") { texto = substr(texto, 2); sub(aspa ".*$", "", texto) } else sub(/([ \t]+#.*|[ \t]+)$/, "", texto)
    return texto
  }
  # O título da parte escrita num .qmd é o "title:" do cabeçalho YAML ou o primeiro "# " depois dele
  function do_arquivo(arquivo,   linha, lidas, cabecalho) {
    while ((getline linha <arquivo) > 0) {
      sub(/\r$/, "", linha)
      if (linha ~ /^---[ \t]*$/ && (cabecalho || !lidas)) cabecalho = !cabecalho
      else if (cabecalho && sub(/^title:[ \t]*/, "", linha)) return valor_de(linha)
      else if (!cabecalho && sub(/^# +/, "", linha)) { sub(/[{][^}]*[}][ \t]*$/, "", linha); return linha }
      lidas++
    }
  }
  { sub(/\r$/, "") }
  /^[^ \t#]/ { livro = /^book:/ }
  livro && sub(/^[ \t]*(-[ \t]+)?part:[ \t]*/, "") {
    titulo = valor_de($0)
    if (titulo ~ /[.]qmd$/) titulo = do_arquivo(pasta "/" titulo)
    comeco = "Parte " romano(++n) " · "
    if (index(titulo, comeco) != 1 || substr(titulo, length(comeco) + 1) !~ /[^ \t]/) printf "%s\"%s\" (esperado \"%sNome\")", (achou++ ? "; " : ""), titulo, comeco
  }
' "$pasta/_quarto.yml")
if [ -z "$partes" ]; then ok "toda parte se chama \"Parte N · Nome\", na ordem"; else falha "parte sem o número no título ou fora da ordem: $partes"; fi
terminar
