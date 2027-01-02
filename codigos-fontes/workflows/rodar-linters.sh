#!/bin/sh
# Roda o ShellCheck ou o actionlint nos mesmos arquivos que o CI confere, para o erro aparecer
# antes do PR. O ci.yml chama este arquivo para o ShellCheck; o teste de arquitetura chama os dois
# com --opcional (sem a ferramenta instalada, só avisa).
# As versões do CI são a de versao_fixada (ShellCheck) e a de versao_fixada_actionlint: o ci.yml as
# lê daqui, baixa essas e confere a soma. Com outra versão na máquina, o script avisa e confere assim
# mesmo, sem mudar o código de saída. O loop/Dockerfile do plugin repete a do ShellCheck.
# POSIX sh.
#
# Uso: rodar-linters.sh shellcheck|actionlint [--opcional]
#   --opcional  sem a ferramenta no PATH, avisa e sai com 0 (padrão: erro, sai com 2)
# Sai com 0 se a ferramenta não achou nada, com 1 se achou e com 2 em erro de uso ou sem a ferramenta.

set -u

versao_fixada=0.12.0
versao_fixada_actionlint=1.7.12

erro() { printf 'erro: %s\n' "$1" >&2; exit 2; }

# mostrar_versao FERRAMENTA VERSAO_DA_MAQUINA VERSAO_DO_CI
mostrar_versao() {
  printf '%s %s\n' "$1" "${2:-de versão desconhecida}"
  [ "$2" = "$3" ] ||
    printf 'aviso: o CI usa o %s %s, e o daqui é %s; o resultado pode ser diferente\n' "$1" "$3" "${2:-desconhecido}" >&2
}

ferramenta=${1-}
opcional=0
[ $# -ge 1 ] && shift
while [ $# -gt 0 ]; do
  case "$1" in
    --opcional) opcional=1; shift ;;
    *) erro "opção desconhecida: $1" ;;
  esac
done
case "$ferramenta" in
  shellcheck | actionlint) ;;
  "") erro "informe a ferramenta: shellcheck ou actionlint" ;;
  *) erro "ferramenta desconhecida: $ferramenta (use shellcheck ou actionlint)" ;;
esac

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cd "$raiz" || erro "não consegui entrar em $raiz"

if ! command -v "$ferramenta" >/dev/null 2>&1; then
  if [ "$opcional" -eq 1 ]; then
    printf 'aviso: %s não encontrado; conferência pulada (instale com: brew install %s)\n' "$ferramenta" "$ferramenta" >&2
    exit 0
  fi
  erro "$ferramenta não encontrado (instale com: brew install $ferramenta)"
fi

if [ "$ferramenta" = shellcheck ]; then
  versao=$(shellcheck --version 2>/dev/null | sed -n 's/^version: //p')
  mostrar_versao shellcheck "$versao" "$versao_fixada"
  { find . -name '*.sh' -not -path './.git/*'; find codigos-fontes/plugins/*/bin -type f; find . -path '*/.githooks/*' -type f -not -path './.git/*'; } |
    xargs shellcheck --shell=sh --external-sources --source-path=SCRIPTDIR || exit 1
else
  # A primeira linha é o número, com "v" na frente quando o actionlint vem do go install
  versao=$(actionlint -version 2>/dev/null | sed -n '1s/^v//;1p')
  mostrar_versao actionlint "$versao" "$versao_fixada_actionlint"
  actionlint .github/workflows/*.yml || exit 1
fi
