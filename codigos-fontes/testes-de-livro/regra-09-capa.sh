#!/bin/sh
# Regra 9 (opcional): a cópia do gerar-capa.sh que o livro guarda em codigos-fontes/capa/ é igual à do
# repositório central (testes-de-livro/gerar-capa.sh), que é a fonte única (ADR013). Sem a cópia no
# livro, a regra passa. Só roda com REGRA_CAPA=1 (gatilho próprio, e não o REGRAS_OPCIONAIS da regra 7:
# ligar as marcas de processo não pode reprovar um livro que ainda tem a cópia antiga do script).
# No CI, a entrada regra-capa: true do modelo-testes-livro.yml liga o REGRA_CAPA=1.
# Uso: REGRA_CAPA=1 sh regra-09-capa.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
central=$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)/gerar-capa.sh
iniciar "${1:-.}" "${2:-}"

if [ "${REGRA_CAPA:-0}" != 1 ]; then
  echo "regra opcional: ligue com REGRA_CAPA=1 (no CI, regra-capa: true no modelo-testes-livro.yml)"
  exit 0
fi
copia=$pasta/capa/gerar-capa.sh
if [ ! -f "$copia" ]; then
  ok "sem gerar-capa.sh no livro"
  terminar
fi
[ -f "$central" ] || { echo "o gerar-capa.sh do central não existe: $central" >&2; exit 2; }
if cmp -s "$copia" "$central"; then
  ok "o gerar-capa.sh do livro é igual ao do central"
else
  falha "$copia difere do gerar-capa.sh do central: copie testes-de-livro/gerar-capa.sh para o livro"
fi
terminar
