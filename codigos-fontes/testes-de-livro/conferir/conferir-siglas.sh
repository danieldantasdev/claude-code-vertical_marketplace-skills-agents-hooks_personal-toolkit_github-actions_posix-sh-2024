#!/bin/sh
# Procura nos capítulos, nos apêndices e no prefácio a sigla sem expansão na primeira ocorrência do arquivo.
# Uso: conferir-siglas.sh [pasta] [capítulos-com-aviso] [siglas-dispensadas]
# Sigla = duas ou mais maiúsculas seguidas, com dígitos opcionais depois (SDK, TG2), como palavra inteira.
# A primeira ocorrência da sigla no arquivo, em texto corrido, tem de trazer a expansão ou a marca de que é termo
# definido ali; vale uma destas formas:
#  - em itálico (*LINQ*);
#  - em negrito, seguida de parênteses que trazem a expansão (**GC** (*garbage collector*, coletor de lixo));
#  - seguida de parênteses, que trazem a expansão (SDK (kit de desenvolvimento));
#  - dentro de parênteses, depois da expansão ((WFC, classes de fundação), (*Common Language Runtime*, CLR), (ISO, ...));
#  - dentro do nome em itálico, com os parênteses depois (*Visual Studio Async CTP* (*Community ...*)) ou com a versão (UTF-8 (...));
#  - como par com barra, em que a última parte leva os parênteses (ISO/IEC (23270; ...)).
# A sigla no título de verbete do apêndice C (c-glossario.qmd, linha só em negrito) conta como definida ali.
# Os Objetivos contam como texto corrido, e a primeira ocorrência neles é a que vale. Ficam de fora (nem conferidos, nem
# contados como primeira ocorrência) bloco de código, código em linha, tabela, legenda de tabela, título, URL e chave de
# citação.
# Siglas dispensadas, uma por linha, ficam em siglas-dispensadas.txt: é escolha do livro (nome de produto, empresa, evento
# ou licença, numeral romano, código de grupo de padronização), não vem do glossário.
# Sem a pasta como argumento, lê os capítulos, os apêndices e o prefácio (index.qmd).
# Confere a forma, não o conteúdo: um parêntese com texto em minúscula depois da sigla, ou ", SIGLA)" no fim de um
# parêntese, vale como expansão sem que o script leia o que está dentro; a revisão de leitura continua necessária.
# Limites: não vê sigla com minúsculas (NuGet, IntelliSense), termo em inglês sem sigla, nem se a expansão dita é a
# certa; uma sigla expandida em outra linha do mesmo parágrafo, depois da primeira ocorrência, é achado.
# Achado em capítulo falha (status 1), salvo o da lista "com aviso", que só avisa.

pasta=$1
avisos=${2:-codigos-fontes/scripts/capitulos-com-aviso.txt}
dispensadas=${3:-codigos-fontes/scripts/siglas-dispensadas.txt}
[ -f "$dispensadas" ] || dispensadas=/dev/null

status=0
if [ -n "$pasta" ]; then
  set -- "$pasta"/*.qmd
else
  [ -d codigos-fontes/apendices ] && [ -f codigos-fontes/index.qmd ] || { echo "apêndices ou prefácio não encontrados em codigos-fontes/" >&2; exit 2; }
  set -- codigos-fontes/capitulos/*.qmd codigos-fontes/apendices/*.qmd codigos-fontes/index.qmd
fi
lidos=0
for arquivo in "$@"; do
  [ -f "$arquivo" ] || continue
  lidos=$((lidos + 1))
  nome=$(basename "$arquivo")
  nivel=erro
  if [ -f "$avisos" ] && grep -qxF "$nome" "$avisos"; then nivel=aviso; fi
  achados=$(LC_ALL=C awk -v nome="$nome" -v nivel="$nivel" '
    FILENAME == ARGV[1] { sub(/[ \t\r]+$/, ""); if ($0 !~ /^#/ && $0 != "") dispensa[$0] = 1; next }
    /^```/ { bloco = !bloco; next }
    bloco || /^#/ || /^\|/ || /^:::/ || /^: .*\{#tbl-/ || (nome == "c-glossario.qmd" && /^:   /) { next }
    {
      l = $0; verbete = (nome == "c-glossario.qmd" && $0 ~ /^\*\*[^*]+\*\*$/)
      gsub(/`[^`]*`/, "", l); gsub(/https?:\/\/[^ )>]*/, "", l); gsub(/\[@[^]]*\]/, "", l); gsub(/\{[^}]*\}/, "", l); gsub(/\[a verificar[^]]*\]/, "", l)
      resto = l; deslocamento = 0
      while (match(resto, /[A-Z][A-Z]+[A-Z0-9]*/)) {
        inicio = RSTART; sigla = substr(resto, RSTART, RLENGTH)
        antes = (deslocamento + inicio > 1) ? substr(l, deslocamento + inicio - 1, 1) : ""
        depois = substr(l, deslocamento + inicio + RLENGTH, 1)
        apos = substr(l, deslocamento + inicio + RLENGTH)
        deslocamento += inicio + RLENGTH - 1
        resto = substr(resto, inicio + RLENGTH)
        if (antes ~ /[A-Za-z0-9_#.]/ || depois ~ /[A-Za-z0-9_]/) continue
        if (sigla in dispensa || sigla in visto) continue
        visto[sigla] = 1
        if (verbete) continue
        anterior = substr(l, 1, deslocamento - length(sigla))
        if ((antes == "*" && anterior !~ /\*\*$/) || (antes == "(" && (depois == "," || anterior ~ /\*[ ]\($/ || (depois == ")" && anterior ~ /[a-z\200-\377] \($/))) || (depois == ")" && anterior ~ /,[ ]$/) || apos ~ /^\*[ ]?\(/ || apos ~ /^\*\*[ ]?\([*a-z0-9\200-\377]/ || apos ~ /^-[0-9]+[ ]?\(/ || apos ~ /^[ ]?\([*a-z0-9\200-\377]/ || apos ~ /^\/[A-Z][A-Z0-9]*[ ]?\(/) continue
        print nome ":" FNR ": sigla sem expansão na primeira ocorrência: " sigla " [" nivel "]"
      }
    }
  ' "$dispensadas" "$arquivo")
  if [ -n "$achados" ]; then
    echo "$achados"
    [ "$nivel" = erro ] && status=1
  fi
done
[ "$lidos" -gt 0 ] || { echo "nenhum arquivo .qmd encontrado" >&2; exit 2; }
exit $status
