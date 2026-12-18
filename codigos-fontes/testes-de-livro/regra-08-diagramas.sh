#!/bin/sh
# Regra 8: os diagramas de documentacoes/diagramas/ estão em ordem: todo arquivo está no índice
# (README.md), toda linha do índice aponta para um arquivo que existe, todo arquivo tem a linha
# "Última conferência: AAAA-MM-DD" e as pastas são só as dos tipos de diagrama (ADR012).
# Sem a pasta documentacoes/diagramas, a regra passa.
# Uso: sh regra-08-diagramas.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
iniciar "${1:-.}" "${2:-}"

base=documentacoes/diagramas
if [ ! -d "$base" ]; then
  ok "sem pasta de diagramas"
  terminar
fi

tipos=" contexto conteineres processos sequencias estados dados linhas-do-tempo "
arquivos=$(arquivos_do_livro | grep -E "^$base/[^/]+/[^/]+\.md$" | sort || true)

# 1. só pastas de tipo conhecido
estranhas=$(arquivos_do_livro | grep -E "^$base/[^/]+/" | cut -d/ -f3 | sort -u | while IFS= read -r pasta; do
  if ! printf '%s' "$tipos" | grep -qF " $pasta "; then echo "$pasta"; fi
done || true)
if [ -z "$estranhas" ]; then ok "pastas de diagramas são só as dos tipos"; else falha "pasta que não é de um tipo de diagrama: $(echo "$estranhas" | tr '\n' ' ')"; fi

# 2. índice
if [ ! -f "$base/README.md" ]; then
  falha "falta o índice $base/README.md"
  terminar
fi
no_indice=$(grep -oE '\]\([a-z-]+/[A-Za-z0-9._-]+\.md\)' "$base/README.md" | sed 's/^](//; s/)$//' | sort -u || true)

sem_indice=$(printf '%s\n' "$arquivos" | while IFS= read -r arq; do
  [ -n "$arq" ] || continue
  rel=${arq#"$base"/}
  printf '%s\n' "$no_indice" | grep -qxF "$rel" || echo "$rel"
done || true)
if [ -z "$sem_indice" ]; then ok "todo diagrama está no índice"; else falha "diagrama fora do índice: $(echo "$sem_indice" | tr '\n' ' ')"; fi

sem_arquivo=$(printf '%s\n' "$no_indice" | while IFS= read -r rel; do
  [ -n "$rel" ] || continue
  [ -f "$base/$rel" ] || echo "$rel"
done || true)
if [ -z "$sem_arquivo" ]; then ok "toda linha do índice aponta para um arquivo que existe"; else falha "índice aponta para arquivo que não existe: $(echo "$sem_arquivo" | tr '\n' ' ')"; fi

# 3. data da última conferência
sem_data=$(printf '%s\n' "$arquivos" | while IFS= read -r arq; do
  [ -n "$arq" ] || continue
  grep -qE '^- \*\*Última conferência:\*\* [0-9]{4}-[0-9]{2}-[0-9]{2}[[:space:]]*$' "$arq" || echo "${arq#"$base"/}"
done || true)
if [ -z "$sem_data" ]; then ok "todo diagrama tem a última conferência com data"; else falha "diagrama sem a linha 'Última conferência: AAAA-MM-DD': $(echo "$sem_data" | tr '\n' ' ')"; fi
terminar
