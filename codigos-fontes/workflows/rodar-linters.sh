#!/bin/sh
# Roda o ShellCheck ou o actionlint nos mesmos arquivos que o CI confere, para o erro aparecer
# antes do PR. O ci.yml chama este arquivo para o ShellCheck; o teste de arquitetura chama os dois
# com --opcional (sem a ferramenta instalada, só avisa).
# A versão do ShellCheck do CI é a de versao_fixada: o ci.yml a lê daqui, baixa essa e confere a soma.
# Com outra versão na máquina, o script avisa e confere assim mesmo, sem mudar o código de saída.
# POSIX sh.
#
# Uso: rodar-linters.sh shellcheck|actionlint [--opcional]
#   --opcional  sem a ferramenta no PATH, avisa e sai com 0 (padrão: erro, sai com 2)
# Sai com 0 se a ferramenta não achou nada, com 1 se achou e com 2 em erro de uso ou sem a ferramenta.

set -u

versao_fixada=0.12.0

erro() { printf 'erro: %s\n' "$1" >&2; exit 2; }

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
  printf 'shellcheck %s\n' "${versao:-de versão desconhecida}"
  [ "$versao" = "$versao_fixada" ] ||
    printf 'aviso: o CI usa o shellcheck %s, e o daqui é %s; o resultado pode ser diferente\n' "$versao_fixada" "${versao:-desconhecido}" >&2
  { find . -name '*.sh' -not -path './.git/*'; find codigos-fontes/plugins/*/bin -type f; find . -path '*/.githooks/*' -type f -not -path './.git/*'; } |
    xargs shellcheck --shell=sh --external-sources --source-path=SCRIPTDIR || exit 1
else
  actionlint .github/workflows/*.yml || exit 1
fi
