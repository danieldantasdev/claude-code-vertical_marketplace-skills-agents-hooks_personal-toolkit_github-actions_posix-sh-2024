#!/bin/sh
# Regra 10 (só avisa): a página "Sobre o autor" do livro (sobre-o-autor.qmd) traz o mesmo texto da página do
# modelo de repositório livro/quarto, no repositório central, que é a fonte única. Página diferente sai como
# aviso, com as linhas, e nunca reprova. Livro sem a página passa.
# A frase "Este livro faz parte da saga *Nome*.", que muda em cada livro ou falta no livro fora das sagas, não
# conta, desde que o nome venha entre asteriscos simples e não haja ponto entre ele e o fim da frase. A regra
# não confere se a saga está certa nem se a frase falta.
# Uso: sh regra-10-pagina-do-autor.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
modelo=codigos-fontes/plugins/base/modelos/livro/quarto/codigos-fontes/sobre-o-autor.qmd
iniciar "${1:-.}" "${2:-}"

# sem_saga <arquivo>: o texto sem a frase da saga, com o espaço que a separa da anterior.
sem_saga() {
  LC_ALL=C sed 's/ *Este livro faz parte da saga \*[^*]*\*[^.]*\.//' "$1"
}

pagina=$pasta/sobre-o-autor.qmd
if [ ! -f "$pagina" ]; then
  ok "sem sobre-o-autor.qmd no livro"
  terminar
fi
if [ ! -f "$central/$modelo" ]; then
  printf '::warning::a página do autor não foi conferida: falta no repositório central o arquivo %s\n' "$modelo"
  terminar
fi
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
sem_saga "$pagina" >"$tmp/livro"
sem_saga "$central/$modelo" >"$tmp/modelo"
if cmp -s "$tmp/livro" "$tmp/modelo"; then
  ok "a página do autor é igual à do modelo de repositório, fora a frase da saga"
  terminar
fi
linhas=$(diff "$tmp/livro" "$tmp/modelo" | sed -n -e 's/^0a/1a/' -e 's/^\([0-9][0-9,]*\)[acd].*/\1/p' | tr ',' '-' | paste -s -d ' ' -)
printf '::warning file=%s,line=%s::a página do autor difere da do modelo de repositório (linhas: %s). Copie o texto de %s, do repositório central, e mantenha a frase da saga do livro, com o nome entre asteriscos: Este livro faz parte da saga *Nome*.\n' \
  "$pagina" "${linhas%%[- ]*}" "$linhas" "$modelo"
terminar
