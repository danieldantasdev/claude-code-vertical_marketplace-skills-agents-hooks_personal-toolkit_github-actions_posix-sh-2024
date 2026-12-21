#!/bin/sh
# Avisa dos testes (e de qualquer script) que gravam um argumento com echo: o echo do dash, o sh do CI
# do Linux, interpreta a barra invertida do texto (\t, \n, \\), e o que o teste leu deixa de ser o que
# a ferramenta simulada recebeu; no sh do macOS isso passa sem aviso (foi o que reprovou o CI do PR 143).
# Acusa a linha em que um echo (com ou sem opção como -n e -e) traz $*, $@ ou $1 a $9, entre aspas
# duplas ou sem aspas; comentário, printf, echo de texto fixo, o contador de falhas, o parâmetro com
# chaves e o cifrão protegido por barra invertida ficam de fora. A conferência é uma heurística de linha,
# e o que ela não vê é limite conhecido: aspa simples no meio do texto (it's $*), o echo de uma variável
# com texto livre ("$saida"), o echo dentro de eval e o comando que continua na linha seguinte.
# Saída: 0 sem achado, 1 com algum (uma linha "aviso:" por achado) e 2 para erro de uso ou se não
# conseguiu ler.
# POSIX sh.
#
# Uso: conferir-echo-de-argumentos.sh ARQUIVO...

set -u

if [ $# -eq 0 ]; then
  echo "uso: conferir-echo-de-argumentos.sh ARQUIVO..." >&2
  exit 2
fi
for arquivo in "$@"; do
  [ -f "$arquivo" ] || { echo "erro: o arquivo não existe: $arquivo" >&2; exit 2; }
done

achados=$(mktemp) || { echo "erro: não consegui criar o arquivo temporário" >&2; exit 2; }
trap 'rm -f "$achados"' EXIT
total=0
# echo e depois, na mesma linha de comando (sem ; | & < > nem aspa simples), texto com $*, $@ ou $1 a $9 em que o cifrão não vem protegido por barra
aspa="'"
padrao="(^|[^[:alnum:]_])echo[[:space:]]+([^;|&<>${aspa}\\\\]|\\\\[^\$])*\\\$[*@1-9]"
for arquivo in "$@"; do
  grep -nE "$padrao" "$arquivo" >"$achados"
  status=$?
  [ "$status" -le 1 ] || { echo "erro: não consegui ler $arquivo" >&2; exit 2; }
  while IFS= read -r linha; do
    numero=${linha%%:*}
    texto=${linha#*:}
    case "$texto" in
      [[:space:]]*"#"* | "#"*) case "${texto#"${texto%%[![:space:]]*}"}" in "#"*) continue ;; esac ;;
    esac
    printf "aviso: %s:%s: o echo do dash interpreta barra invertida no argumento; grave com printf '%%s\\\\n'\\n" "$arquivo" "$numero"
    total=$((total + 1))
  done <"$achados"
done
[ "$total" -eq 0 ]
