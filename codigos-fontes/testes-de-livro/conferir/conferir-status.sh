#!/bin/sh
# Confere que a tabela de status do README bate com as seções do CHANGELOG, com o "Agora" do ROADMAP e com as milestones do sumário.
# Uso: conferir-status.sh [readme [changelog [roadmap [sumario]]]]
# Sem argumento, lê os quatro arquivos do livro; com argumentos, só confere o sumário se o quarto for dado.
# Achados, que falham (status 1):
#  - README sem nenhuma linha de versão;
#  - versão "lançada" no README sem a seção "## [X.Y.Z]" no CHANGELOG;
#  - seção do CHANGELOG cuja versão o README não lista (menos a 0.1.0, a estrutura inicial, que não é uma versão do livro);
#  - versão com seção no CHANGELOG que o README não dá como "lançada" nem "escrita" (a parte do livro escrita, antes da revisão);
#  - situação que não seja "escrita", "lançada", "em andamento" ou "a fazer";
#  - mais de uma versão "em andamento" no README;
#  - versão "em andamento" que o ROADMAP não lista em "Agora", ou versão de "Agora" que o README não dá como "em andamento";
#  - sumário sem nenhuma linha "vX.Y.Z · Tema" na seção "## Milestones";
#  - versão do sumário que o README não lista, ou do README que o sumário não lista;
#  - versão com tema diferente no sumário e no README (só as linhas "Versão | Tema | Situação"; as linhas das partes trazem o nome
#    da parte, e não o tema, e só têm a presença e a ordem conferidas);
#  - ordem ou repetição das versões do sumário diferente da ordem do README (só quando as duas listas têm as mesmas versões; se o
#    conjunto difere, saem só os achados de presença).
# A versão é a célula "vX.Y.Z", sem sufixo, de qualquer linha de tabela do README, e a situação é a última célula da linha, em
# minúsculas e com a barra final. Confere o texto das tabelas, não se a tag existe no GitHub, e só lê as versões em "Agora" que
# começam a linha por "- vX.Y.Z". A situação "escrita" (as linhas das partes) não é conferida contra o CHANGELOG. Do sumário, lê só
# a tabela da seção "## Milestones" (a coluna "Milestone" da "Visão geral" fica de fora), e não confere a descrição nem a data de entrega.
# O tema do README é o da célula depois da versão, quando ela não é a última (a situação): vale para qualquer tabela com uma coluna entre
# as duas, e, com a mesma versão em duas linhas, o tema comparado é o da primeira.

readme=${1:-README.md}
changelog=${2:-CHANGELOG.md}
roadmap=${3:-ROADMAP.md}
if [ $# -eq 0 ]; then sumario=documentacoes/sumario.md; else sumario=${4:-}; fi
for f in "$readme" "$changelog" "$roadmap"; do
  [ -f "$f" ] || { echo "arquivo não encontrado: $f" >&2; exit 2; }
done
[ -z "$sumario" ] || [ -f "$sumario" ] || { echo "arquivo não encontrado: $sumario" >&2; exit 2; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# versão e situação de cada linha de tabela do README, e o tema quando a célula depois da versão não é a situação
awk -F'|' '/^\|/ {
  for (i = 2; i < NF; i++) {
    c = $i; gsub(/^ +| +$/, "", c)
    if (c ~ /^v[0-9]+\.[0-9]+\.[0-9]+$/) {
      s = $(NF - 1); gsub(/^ +| +$/, "", s)
      t = ""
      if (i + 1 < NF - 1) { t = $(i + 1); gsub(/^ +| +$/, "", t) }
      print substr(c, 2) "|" s "|" t
      break
    }
  }
}' "$readme" >"$tmp/readme.txt"
sed -n 's/^## \[\([0-9][0-9.]*\)\].*/\1/p' "$changelog" | sort >"$tmp/changelog.txt"
# versões em "Agora" do ROADMAP
awk '/^## / { dentro = ($0 == "## Agora") ; next } dentro && /^- v[0-9]+\.[0-9]+\.[0-9]+/ { v = $2; sub(/^v/, "", v); print v }' "$roadmap" | sort >"$tmp/agora.txt"

status=0
andamento=0
[ -s "$tmp/readme.txt" ] || { echo "README: nenhuma linha de tabela com versão vX.Y.Z"; status=1; }
while IFS='|' read -r versao situacao _; do
  tem_secao=0
  grep -qxF "$versao" "$tmp/changelog.txt" && tem_secao=1
  case "$situacao" in
    lançada)
      [ "$tem_secao" = 1 ] || { echo "README: v$versao está lançada, mas o CHANGELOG não tem a seção [$versao]"; status=1; } ;;
    escrita) ;;
    "em andamento")
      andamento=$((andamento + 1))
      [ "$tem_secao" = 0 ] || { echo "README: v$versao está em andamento, mas o CHANGELOG já tem a seção [$versao]"; status=1; }
      grep -qxF "$versao" "$tmp/agora.txt" || { echo "README: v$versao está em andamento, mas o ROADMAP não a lista em Agora"; status=1; } ;;
    "a fazer")
      [ "$tem_secao" = 0 ] || { echo "README: v$versao está a fazer, mas o CHANGELOG já tem a seção [$versao]"; status=1; } ;;
    *) echo "README: v$versao tem a situação \"$situacao\", que não é escrita, lançada, em andamento nem a fazer"; status=1 ;;
  esac
done <"$tmp/readme.txt"

while IFS= read -r versao; do
  case "$versao" in 0.1.*) continue ;; esac
  grep -q "^$versao|" "$tmp/readme.txt" || { echo "CHANGELOG: a seção [$versao] não tem linha no README"; status=1; }
done <"$tmp/changelog.txt"
[ "$andamento" -le 1 ] || { echo "README: $andamento versões em andamento, e só pode haver uma"; status=1; }
while IFS= read -r versao; do
  grep -q "^$versao|em andamento|" "$tmp/readme.txt" || { echo "ROADMAP: v$versao está em Agora, mas o README não a dá como em andamento"; status=1; }
done <"$tmp/agora.txt"

# Milestones do sumário: versão e tema de cada linha "| vX.Y.Z · Tema | ... |" da seção "## Milestones".
if [ -n "$sumario" ]; then
  awk -F'|' '/^## / { dentro = ($0 == "## Milestones"); next }
    dentro && /^\|/ {
      c = $2; gsub(/^ +| +$/, "", c)
      if (c ~ /^v[0-9]+\.[0-9]+\.[0-9]+ · /) {
        v = c; sub(/ .*/, "", v); t = c; sub(/^[^ ]+ · /, "", t)
        print substr(v, 2) "|" t
      }
    }' "$sumario" >"$tmp/sumario.txt"
  if [ ! -s "$tmp/sumario.txt" ]; then
    echo "SUMÁRIO: nenhuma linha \"vX.Y.Z · Tema\" na seção Milestones"; status=1
  else
    while IFS='|' read -r versao tema; do
      linha=$(grep "^$versao|" "$tmp/readme.txt" | head -n 1)
      [ -n "$linha" ] || { echo "SUMÁRIO: v$versao não tem linha no README"; status=1; continue; }
      tema_readme=${linha#*|}; tema_readme=${tema_readme#*|}
      [ -z "$tema_readme" ] || [ "$tema_readme" = "$tema" ] || { echo "SUMÁRIO: v$versao tem o tema \"$tema\", e o README tem \"$tema_readme\""; status=1; }
    done <"$tmp/sumario.txt"
    while IFS='|' read -r versao _; do
      grep -q "^$versao|" "$tmp/sumario.txt" || { echo "README: v$versao não está nas milestones do sumário"; status=1; }
    done <"$tmp/readme.txt"
    cut -d'|' -f1 "$tmp/sumario.txt" >"$tmp/ordem-sumario.txt"
    cut -d'|' -f1 "$tmp/readme.txt" >"$tmp/ordem-readme.txt"
    if [ "$(sort -u "$tmp/ordem-sumario.txt")" = "$(sort -u "$tmp/ordem-readme.txt")" ]; then
      cmp -s "$tmp/ordem-sumario.txt" "$tmp/ordem-readme.txt" || { echo "SUMÁRIO: a ordem ou a repetição das versões difere da ordem do README"; status=1; }
    fi
  fi
fi
exit $status
