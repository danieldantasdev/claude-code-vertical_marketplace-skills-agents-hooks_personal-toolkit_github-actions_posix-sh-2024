#!/bin/sh
# Avisa de duas formas frágeis em teste de shell.
# 1) Com set -e ativo, $? fora de "|| nome=$?". Na linha seguinte, depois de ";" ou dentro de $(...; echo $?),
#    o comando que falha derruba o teste antes de o $? ser lido. Outras formas que não derrubam, como
#    "|| exit $?" ou "|| { s=$?; }", também são acusadas: a regra pede uma forma só.
# 2) Passo de skill achado pelo número ("^7\.", "^7[.]", "^(7|8)\." ou o texto "7. **Nome**" entre aspas ou
#    numa expressão): um passo novo no meio renumera os seguintes.
# A conferência é uma heurística de linha, e o que ela não vê é limite conhecido: set -e ligado de outro
# jeito (set -o errexit, sh -e), ${?}, intervalo de linhas (sed -n '12,20p'), número guardado em variável,
# número sem "^" ou com outra forma antes dele ("/7\. \*\*Nome/", "^ *7\. ", "^[7]\. ") e título de seção
# numerado. Comentário fica de fora; o conteúdo de heredoc é lido como linha comum.
# Saída: 0 sem achado, 1 com algum (uma linha "aviso:" por achado) e 2 para erro de uso ou se não
# conseguiu ler.
# POSIX sh.
#
# Uso: conferir-codigo-de-saida-e-passos.sh ARQUIVO...

set -u

if [ $# -eq 0 ]; then
  echo "uso: conferir-codigo-de-saida-e-passos.sh ARQUIVO..." >&2
  exit 2
fi
for arquivo in "$@"; do
  [ -f "$arquivo" ] || { echo "erro: não consegui ler $arquivo" >&2; exit 2; }
done

total=0
for arquivo in "$@"; do
  achados=$(awk -v arquivo="$arquivo" '
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*set -[a-z]*e/ { errexit = 1 }
    /^[[:space:]]*set \+[a-z]*e/ { errexit = 0 }
    errexit {
      resto = $0
      gsub(/\\\$\?/, "", resto)
      gsub(/\|\|[[:space:]]*[A-Za-z_][A-Za-z0-9_]*="?\$\?/, "", resto)
      if (index(resto, "$?")) print "aviso: " arquivo ":" NR ": com set -e, guarde o código de saída na mesma linha: s=0; comando || s=$?"
    }
    /\^\(?[0-9]+[0-9|)]*(\\\.|\[\.\])([^0-9]|$)/ || /[\047"\/^][0-9]+\. \*\*/ { print "aviso: " arquivo ":" NR ": passo achado pelo número; use ^[0-9]*\\. e o nome do passo" }
  ' "$arquivo") || { echo "erro: não consegui ler $arquivo" >&2; exit 2; }
  [ -z "$achados" ] && continue
  printf '%s\n' "$achados"
  total=1
done
[ "$total" -eq 0 ]
