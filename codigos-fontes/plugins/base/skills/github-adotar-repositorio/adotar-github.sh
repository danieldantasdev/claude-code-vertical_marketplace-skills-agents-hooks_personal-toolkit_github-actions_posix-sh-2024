#!/bin/sh
# Mostra o que falta nas configurações do GitHub de um repositório para ficar no padrão. Só lê.
# Qualquer leitura que falhar encerra com erro: configuração não lida não é tratada como ausente.
# POSIX sh. Requer gh e jq.
#
# Uso: adotar-github.sh DONO/REPO [TIPO]
#   TIPO: backend/dotnet | frontend/node | livro/quarto | sem-tipo (padrão)
# Saída, uma linha por item, com TAB: rotulo-falta NOME; rotulo-fora NOME (não é do padrão);
# project ligado|falta; apagar-branch ligado|falta; alertas ligado|falta;
# protecao ligada|falta|não se aplica (privado); checagem-falta NOME (só com a proteção ligada: a checagem do tipo que
# ela ainda não exige); topicos N

set -eu

erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }
[ $# -ge 1 ] || erro "uso: adotar-github.sh DONO/REPO [TIPO]"
alvo=$1 tipo=${2:-sem-tipo}
command -v gh >/dev/null 2>&1 || erro "gh não encontrado"
command -v jq >/dev/null 2>&1 || erro "jq não encontrado"
rotulos=$(CDPATH='' cd -- "$(dirname -- "$0")/../github-criar-repositorio/rotulos" && pwd)
[ -f "$rotulos/$tipo.tsv" ] || erro "tipo desconhecido: $tipo"

dados=$(gh api "repos/$alvo") || erro "não consegui ler o repositório $alvo"
atuais=$(gh api --paginate "repos/$alvo/labels?per_page=100" --jq '.[].name') || erro "não consegui ler os rótulos"
padrao=$(cat "$rotulos/comum.tsv" "$rotulos/$tipo.tsv" | cut -f1 | grep . | awk '!visto[$0]++')
printf '%s\n' "$padrao" | while IFS= read -r nome; do
  printf '%s\n' "$atuais" | grep -Fxq -- "$nome" || printf 'rotulo-falta\t%s\n' "$nome"
done
printf '%s\n' "$atuais" | while IFS= read -r nome; do
  [ -z "$nome" ] || printf '%s\n' "$padrao" | grep -Fxq -- "$nome" || printf 'rotulo-fora\t%s\n' "$nome"
done

# shellcheck disable=SC2016 # $o e $n são variáveis do GraphQL, não do shell
projetos=$(gh api graphql -f query='query($o:String!,$n:String!){repository(owner:$o,name:$n){projectsV2(first:1){totalCount}}}' \
  -f o="${alvo%%/*}" -f n="${alvo#*/}" --jq .data.repository.projectsV2.totalCount) || erro "não consegui ler os Projects"
case "$projetos" in 0) printf 'project\tfalta\n' ;; *) printf 'project\tligado\n' ;; esac

case $(printf '%s' "$dados" | jq -r .delete_branch_on_merge) in
  true) printf 'apagar-branch\tligado\n' ;;
  false) printf 'apagar-branch\tfalta\n' ;;
  *) erro "sem permissão de administrador para ler as configurações de $alvo" ;;
esac

# A API responde 204 com os alertas ligados e 404 com eles desligados
if saida=$(gh api "repos/$alvo/vulnerability-alerts" 2>&1); then printf 'alertas\tligado\n'
else case "$saida" in *404*) printf 'alertas\tfalta\n' ;; *) erro "não consegui ler os alertas: $saida" ;; esac
fi

if [ "$(printf '%s' "$dados" | jq -r .private)" = true ]; then
  printf 'protecao\tnão se aplica (privado)\n'
else
  regras=$(gh api --paginate "repos/$alvo/rulesets?per_page=100") || erro "não consegui ler os rulesets"
  id=$(printf '%s' "$regras" | jq -r 'first(.[] | select(.name == "Proteção da main") | .id) // empty') || erro "não entendi a lista de rulesets"
  if [ -z "$id" ]; then printf 'protecao\tfalta\n'
  else
    printf 'protecao\tligada\n'
    regra=$(gh api "repos/$alvo/rulesets/$id") || erro "não consegui ler a proteção da main"
    exigidas=$(printf '%s' "$regra" | jq -r '.rules[] | select(.type == "required_status_checks") | .parameters.required_status_checks[].context') || erro "não entendi a proteção da main"
    checagens="$rotulos/../checagens"
    if [ "$tipo" = sem-tipo ]; then set -- "$checagens/comum.txt"; else set -- "$checagens/comum.txt" "$checagens/$tipo.txt"; fi
    esperadas=$(cat "$@") || erro "não encontrei as checagens do tipo $tipo"
    printf '%s\n' "$esperadas" | while IFS= read -r nome; do
      printf '%s\n' "$exigidas" | grep -Fxq -- "$nome" || printf 'checagem-falta\t%s\n' "$nome"
    done
  fi
fi
printf 'topicos\t%s\n' "$(printf '%s' "$dados" | jq '.topics | length')"
