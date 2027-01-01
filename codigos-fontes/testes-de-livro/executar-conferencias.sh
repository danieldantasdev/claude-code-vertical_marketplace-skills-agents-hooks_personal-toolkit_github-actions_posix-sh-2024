#!/bin/sh
# Roda as conferências de texto do livro: todo conferir-*.sh da pasta conferir/ deste repositório, ou só as que o chamador
# nomeia (termos, aspas, versoes, glossario, fontes, citacoes, siglas, apendices, referencias, status, avisos; esta última só avisa). Cada conferência roda
# com a raiz do livro como pasta de trabalho e sem argumento, porque lê os arquivos e as listas do livro por caminho
# relativo (codigos-fontes/scripts/*.txt, documentacoes/glossario.md e assim por diante). Todas rodam, mesmo que uma
# falhe, e o status é 1 se alguma falhou. É o mesmo caminho do CI (modelo-testes-livro.yml) e da máquina local.
# Uso: sh executar-conferencias.sh <raiz-do-livro> [nome...]
#   sem nome, ou com "todas", roda todas; com nomes (termos aspas), roda só essas; nome que não existe é erro 2
# Na máquina local: sh <clone-do-repositório-central>/codigos-fontes/testes-de-livro/executar-conferencias.sh .
set -eu
aqui=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)
raiz=$(CDPATH='' cd -- "${1:-.}" 2>/dev/null && pwd) || { printf 'Raiz do livro inválida: %s\n' "${1:-.}" >&2; exit 2; }
cd "$raiz"
[ $# -eq 0 ] || shift
selecionadas=""
for nome in "$@"; do
  if [ "$nome" = todas ]; then selecionadas=""; break; fi
  # LC_ALL=C só aqui: em UTF-8, a faixa a-z do sh do macOS aceita maiúscula e acento; as conferências seguem no idioma de quem chamou
  if (LC_ALL=C; case "$nome" in '' | *[!a-z]*) exit 0 ;; esac; exit 1); then
    printf 'Nome de conferência inválido: "%s" (use letras minúsculas: termos aspas ... ou todas)\n' "$nome" >&2; exit 2
  fi
  [ -f "$aqui/conferir/conferir-$nome.sh" ] || { printf 'Conferência que não existe: %s\n' "$nome" >&2; exit 2; }
  selecionadas="$selecionadas $nome"
done
reprovadas=0
rodou=0
for conferencia in "$aqui"/conferir/conferir-*.sh; do
  [ -f "$conferencia" ] || continue
  if [ -n "$selecionadas" ]; then
    nome=$(basename "$conferencia" .sh); nome=${nome#conferir-}
    case "$selecionadas " in *" $nome "*) ;; *) continue ;; esac
  fi
  rodou=1
  printf '== %s\n' "$(basename "$conferencia")"
  sh "$conferencia" || reprovadas=$((reprovadas + 1))
done
if [ "$rodou" -eq 0 ]; then
  printf 'Nenhuma conferência em %s/conferir\n' "$aqui" >&2
  exit 2
fi
if [ "$reprovadas" -gt 0 ]; then
  printf 'Conferências: %s reprovada(s)\n' "$reprovadas"
  exit 1
fi
echo "Conferências: todas passaram"
