#!/bin/sh
# Regra 2: toda chave de citação [@chave] dos textos existe no .bib, e toda entrada do .bib
# é citada em algum texto.
# Uso: sh regra-02-chaves.sh <raiz-do-livro> [pasta-do-quarto]
set -eu
. "$(dirname -- "$0")/comum.sh"
iniciar "${1:-.}" "${2:-}"

# O .bib vem da chave "bibliography:" do _quarto.yml; sem ela, todos os .bib da pasta.
nome_bib=$(sed -n 's/^bibliography:[[:space:]]*//p' "$pasta/_quarto.yml" | head -1 | tr -d '"' | tr -d "'")
if [ -n "$nome_bib" ]; then
  arquivos_bib="$pasta/$nome_bib"
else
  arquivos_bib=$(find "$pasta" -name '*.bib' -not -path '*/_book/*')
fi
if [ -z "$arquivos_bib" ]; then
  falha "nenhum arquivo .bib encontrado em $pasta"
  terminar
fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# Entradas do .bib: @tipo{chave,
# shellcheck disable=SC2086 # a lista de arquivos .bib é separada por linhas, sem espaços nos nomes
cat $arquivos_bib | sed -n -E 's/^@[A-Za-z]+\{([^,[:space:]]+),.*/\1/p' | sort -u >"$tmp/bib"

# Chaves citadas: @chave fora de código, depois de um caractere que não é de palavra (não pega e-mail),
# sem as referências cruzadas do Quarto, pelos prefixos que ele reserva: figura, tabela, listagem, equação, seção,
# blocos de teorema (thm, lem, cor, prp, cnj, def, exm, exr, sol, rem, alg) e avisos (nte, tip, wrn, imp, cau).
# Os blocos {...} (atributos de imagem e de bloco) não levam citação, então saem antes da busca.
textos_qmd | while IFS= read -r arquivo; do sem_codigo "$arquivo"; done \
  | sed -E 's/\{[^}]*\}//g' \
  | grep -oE '(^|[^A-Za-z0-9_])@[A-Za-z0-9_][A-Za-z0-9_:.-]*' \
  | sed -E 's/^[^@]*@//; s/[.:]+$//' \
  | grep -Ev '^(fig|tbl|lst|eq|sec|thm|lem|cor|prp|cnj|def|exm|exr|sol|rem|alg|nte|tip|wrn|imp|cau)-' | sort -u >"$tmp/citadas" || true

sem_entrada=$(comm -13 "$tmp/bib" "$tmp/citadas")
nunca_citadas=$(comm -23 "$tmp/bib" "$tmp/citadas")
if [ -z "$sem_entrada" ]; then ok "toda chave citada existe no .bib"; else falha "chaves citadas sem entrada no .bib: $(echo "$sem_entrada" | tr '\n' ' ')"; fi
if [ -z "$nunca_citadas" ]; then ok "toda entrada do .bib é citada"; else falha "entradas do .bib que nenhum texto cita: $(echo "$nunca_citadas" | tr '\n' ' ')"; fi
terminar
