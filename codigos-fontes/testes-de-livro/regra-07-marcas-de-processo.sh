#!/bin/sh
# Regra 7 (opcional): os textos não trazem marca de processo, como "VERIFICAR", "fonte lida",
# "subagente" ou "prompt". Só roda com REGRAS_OPCIONAIS=1.
# Uso: REGRAS_OPCIONAIS=1 sh regra-07-marcas-de-processo.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
iniciar "${1:-.}" "${2:-}"

if [ "${REGRAS_OPCIONAIS:-0}" != 1 ]; then
  echo "regra opcional: ligue com REGRAS_OPCIONAIS=1"
  exit 0
fi
achados=$(textos_qmd | while IFS= read -r arquivo; do
  sem_codigo "$arquivo" | grep -nE '\bVERIFICAR\b' | sed "s|^|$arquivo:|"
  sem_codigo "$arquivo" | grep -niE 'subagente|\bprompt\b|fontes? lidas?\b' | sed "s|^|$arquivo:|"
done || true)
if [ -z "$achados" ]; then ok "textos sem marca de processo"; else falha "marca de processo nos textos: $(echo "$achados" | cut -c1-120 | tr '\n' ';')"; fi
terminar
