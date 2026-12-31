#!/bin/sh
# Verifica os links (campo url) do referencias.bib de um livro e abre uma tarefa no repositório do
# livro para cada link quebrado. Não bloqueia nada: sai com 0 mesmo com link quebrado.
#   quebrado     404, 410 ou falha de DNS (abre tarefa, uma por chave, sem repetir a que já está aberta)
#   inconclusivo 401, 403, 429, tempo esgotado ou erro 5xx (só aparece no resumo)
#   ok           2xx ou 3xx
# Conferir o conteúdo das páginas não é papel deste script: é revisão humana periódica.
# Uso: sh verificar-links.sh [--sem-tarefas] <raiz-do-livro> [pasta-do-quarto]
# Variáveis: GH_REPO (dono/repositório do livro, para as tarefas; o gh a lê sozinho),
#            GITHUB_STEP_SUMMARY (recebe o resumo, quando existe).
# Requer curl e, para abrir tarefas, gh autenticado. POSIX sh.
set -eu

erro() { printf 'erro: %s\n' "$1" >&2; exit 2; }

tarefas=1
if [ "${1:-}" = "--sem-tarefas" ]; then tarefas=0; shift; fi
raiz=$(CDPATH='' cd -- "${1:-.}" 2>/dev/null && pwd) || erro "raiz do livro inválida: ${1:-.}"
pasta=${2:-codigos-fontes}
bib="$raiz/$pasta/referencias.bib"
cd "$raiz"

if [ ! -f "$bib" ]; then
  echo "Sem $pasta/referencias.bib: nada a verificar"
  exit 0
fi
command -v curl >/dev/null 2>&1 || erro "o comando curl não foi encontrado"
if [ "$tarefas" -eq 1 ]; then command -v gh >/dev/null 2>&1 || erro "o comando gh não foi encontrado (use --sem-tarefas para só listar)"; fi

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# chave e url de cada entrada: "chave<TAB>url"
awk '
  /^@[A-Za-z]+[[:space:]]*\{/ { chave = $0; sub(/^@[A-Za-z]+[[:space:]]*\{/, "", chave); sub(/,.*$/, "", chave); next }
  /^[[:space:]]*url[[:space:]]*=/ {
    url = $0; sub(/^[^{]*\{/, "", url); sub(/\}.*$/, "", url)
    if (chave != "" && url != "") printf "%s\t%s\n", chave, url
  }
' "$bib" >"$tmp/links.tsv"

# consultar <url>: imprime "código rc" (rc é o código de saída do curl)
consultar() {
  codigo=$(curl -s -o /dev/null -L --max-time 20 --retry 1 -A "verificar-links-do-livro" -w '%{http_code}' "$@") && rc=0 || rc=$?
  printf '%s %s' "$codigo" "$rc"
}

# classificar <url>: imprime "classe código"
classificar() {
  resposta=$(consultar -I "$1")
  codigo=${resposta% *}; rc=${resposta#* }
  # Alguns servidores erram só no HEAD (o nuget.org responde 404 a páginas que existem): qualquer
  # resposta que não seja 2xx nem 3xx é confirmada com GET, menos a falha de DNS, que o GET não muda
  case "$codigo" in
    2??|3??) ;;
    *) if [ "$rc" != 6 ]; then resposta=$(consultar "$1"); codigo=${resposta% *}; rc=${resposta#* }; fi ;;
  esac
  if [ "$rc" = 6 ]; then echo "quebrado DNS"; return; fi
  case "$codigo" in
    404|410) echo "quebrado $codigo" ;;
    2??|3??) echo "ok $codigo" ;;
    *) echo "inconclusivo $codigo" ;;
  esac
}

: >"$tmp/quebrados.tsv"; : >"$tmp/inconclusivos.tsv"
ok=0
while IFS='	' read -r chave url; do
  [ -n "$url" ] || continue
  classe=$(classificar "$url")
  situacao=${classe%% *}; codigo=${classe#* }
  printf '%-12s %s %s (%s)\n' "$situacao" "$chave" "$url" "$codigo"
  case "$situacao" in
    ok) ok=$((ok + 1)) ;;
    quebrado) printf '%s\t%s\t%s\n' "$chave" "$url" "$codigo" >>"$tmp/quebrados.tsv" ;;
    *) printf '%s\t%s\t%s\n' "$chave" "$url" "$codigo" >>"$tmp/inconclusivos.tsv" ;;
  esac
done <"$tmp/links.tsv"

total=$(wc -l <"$tmp/links.tsv" | tr -d ' ')
n_quebrados=$(wc -l <"$tmp/quebrados.tsv" | tr -d ' ')
n_inconclusivos=$(wc -l <"$tmp/inconclusivos.tsv" | tr -d ' ')

resumo="$tmp/resumo.md"
{
  printf '## Links do referencias.bib\n\n'
  printf '%s links: %s ok, %s quebrados, %s inconclusivos.\n' "$total" "$ok" "$n_quebrados" "$n_inconclusivos"
  if [ "$n_quebrados" -gt 0 ]; then
    printf '\n### Quebrados\n\n'
    while IFS='	' read -r chave url codigo; do printf -- '- \140%s\140: %s (%s)\n' "$chave" "$url" "$codigo"; done <"$tmp/quebrados.tsv"
  fi
  if [ "$n_inconclusivos" -gt 0 ]; then
    printf '\n### Inconclusivos (conferir à mão; nenhuma tarefa aberta)\n\n'
    while IFS='	' read -r chave url codigo; do printf -- '- \140%s\140: %s (%s)\n' "$chave" "$url" "$codigo"; done <"$tmp/inconclusivos.tsv"
  fi
} >"$resumo"
printf '\n'; cat "$resumo"
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then cat "$resumo" >>"$GITHUB_STEP_SUMMARY"; fi

# Uma tarefa por link quebrado, sem repetir a que já está aberta
if [ "$tarefas" -eq 1 ] && [ "$n_quebrados" -gt 0 ]; then
  abertas=$(gh issue list --state open --limit 200 --json title --jq '.[].title' 2>/dev/null || true)
  milestone=$(gh api "repos/{owner}/{repo}/milestones?state=open&sort=due_on&direction=asc&per_page=1" --jq '.[0].title // empty' 2>/dev/null || true)
  while IFS='	' read -r chave url codigo; do
    titulo="docs: corrige o link quebrado de $chave"
    if printf '%s\n' "$abertas" | grep -qxF "$titulo"; then
      printf 'Tarefa já aberta: %s\n' "$titulo"
      continue
    fi
    corpo="O link do \`referencias.bib\` está quebrado ($codigo): $url

## O que fazer

- [ ] Achar o endereço novo da fonte (ou outra fonte equivalente) e conferir que ela sustenta o que o texto afirma
- [ ] Trocar o campo \`url\` e a \`urldate\` da entrada \`$chave\`

## Critério de pronto

- O link responde e a regra de arquitetura das chaves de citação continua passando"
    if [ -n "$milestone" ]; then
      gh issue create --title "$titulo" --body "$corpo" --label "área: documentação" --milestone "$milestone" >/dev/null
    else
      gh issue create --title "$titulo" --body "$corpo" --label "área: documentação" >/dev/null
    fi
    printf 'Tarefa aberta: %s\n' "$titulo"
  done <"$tmp/quebrados.tsv"
fi
exit 0
