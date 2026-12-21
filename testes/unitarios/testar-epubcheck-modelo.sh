#!/bin/sh
# Testes do passo do EPUBCheck em modelo-livro-quarto.yml, com curl, unzip e java simulados no PATH.
# Uso: sh testes/unitarios/testar-epubcheck-modelo.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
modelo="$raiz/.github/workflows/modelo-livro-quarto.yml"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# Extrai o script do passo "Validar o EPUB com o EPUBCheck"
awk '/- name: Validar o EPUB com o EPUBCheck/ { f = 1 } f && /run: \|/ { r = 1; next } r && /^      - / { exit } r { sub(/^          /, ""); print }' "$modelo" >"$tmp/passo.sh"
[ -s "$tmp/passo.sh" ] || { echo "FALHA não achei o passo do EPUBCheck em $modelo"; exit 1; }

mkdir -p "$tmp/bin" "$tmp/livro"
: >"$tmp/livro/Livro com espaço.epub"
cat >"$tmp/bin/curl" <<'F'
#!/bin/sh
[ "${CURL_FALHA:-0}" = 1 ] && exit 22
while [ $# -gt 0 ]; do [ "$1" = "-o" ] && { shift; : >"$1"; }; shift; done
F
cat >"$tmp/bin/unzip" <<'F'
#!/bin/sh
mkdir -p "$4/epubcheck-$VERSAO"
F
cat >"$tmp/bin/java" <<'F'
#!/bin/sh
echo "relatório simulado"
printf '%s\n' "validou: $3" >>"${JAVA_LOG:-/dev/null}"
exit "${JAVA_SAIDA:-0}"
F
chmod +x "$tmp/bin/curl" "$tmp/bin/unzip" "$tmp/bin/java"

# roda <reprova> <versao> [VAR=valor ...]: devolve "código|saída"
roda() {
  reprova=$1 versao=$2
  shift 2
  saida=$(env PATH="$tmp/bin:$PATH" SAIDA="$tmp/livro" VERSAO="$versao" REPROVA="$reprova" TEMPORARIO="$tmp/t" "$@" sh -e "$tmp/passo.sh" 2>&1)
  echo "$?|$saida"
}
codigo() { echo "${1%%|*}"; }
tem() { case "$1" in *"$2"*) echo sim ;; *) echo não ;; esac; }

r=$(roda false 9.9.9)
confere "$(codigo "$r")" 0 "EPUB válido passa"
confere "$(tem "$r" '::warning::')" não "EPUB válido não emite aviso"

# com um segundo EPUB (o com capa), os dois são validados
: >"$tmp/livro/Livro com espaço-com-capa.epub"
: >"$tmp/java.log"
r=$(roda false 9.9.9 JAVA_LOG="$tmp/java.log")
confere "$(codigo "$r")" 0 "dois EPUBs válidos passam"
confere "$(grep -c '^validou: ' "$tmp/java.log")" 2 "o EPUBCheck valida os dois EPUBs"
confere "$(grep -c 'com-capa.epub' "$tmp/java.log")" 1 "o EPUB com capa é um dos validados"
r=$(roda true 9.9.9 JAVA_SAIDA=1)
confere "$(codigo "$r")" 1 "erro de um EPUB reprova com epubcheck-reprova"
rm -f "$tmp/livro/Livro com espaço-com-capa.epub"

r=$(roda false 9.9.9 JAVA_SAIDA=1)
confere "$(codigo "$r")" 0 "erros no EPUB só avisam por padrão"
confere "$(tem "$r" '::warning::O EPUBCheck apontou erros')" sim "erros no EPUB viram aviso"
r=$(roda true 9.9.9 JAVA_SAIDA=1)
confere "$(codigo "$r")" 1 "erros no EPUB reprovam com epubcheck-reprova"

r=$(roda false 9.9.9 JAVA_SAIDA=2)
confere "$(tem "$r" 'código de saída 2')" sim "falha do próprio EPUBCheck aparece com o código"

r=$(roda false 9.9.9 CURL_FALHA=1)
confere "$(codigo "$r")" 0 "falha de download só avisa por padrão"
r=$(roda true 9.9.9 CURL_FALHA=1)
confere "$(codigo "$r")" 1 "falha de download reprova com epubcheck-reprova"

r=$(roda false '../x')
confere "$(codigo "$r")" 0 "versão inválida só avisa por padrão"
confere "$(tem "$r" 'Versão do EPUBCheck inválida')" sim "versão inválida é recusada antes do download"

r=$(roda false 5.4.0)
confere "$(tem "$r" 'não confere')" sim "soma SHA-256 errada da versão padrão é recusada"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
