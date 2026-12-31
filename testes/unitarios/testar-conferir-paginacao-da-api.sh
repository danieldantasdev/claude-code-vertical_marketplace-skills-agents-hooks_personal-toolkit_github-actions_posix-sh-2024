#!/bin/sh
# Testes do conferir-paginacao-da-api.sh, com scripts e textos de mentira.
# Uso: sh testes/unitarios/testar-conferir-paginacao-da-api.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-paginacao-da-api.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
# linhas acusadas, como "1 2 5"
acusadas() { sed -n 's/^aviso: [^:]*:\([0-9]*\): .*/\1/p' "$tmp/saida" | paste -sd ' ' -; }

# Cada linha é uma lista lida só até a primeira página; a 13 continua na 14
cat >"$tmp/ruim.sh" <<'F'
gh api "repos/$repo/rulesets"
gh api repos/dono/repo/milestones --jq '.[].title'
x=$(gh api "repos/{owner}/{repo}/milestones?state=open&per_page=100" --jq '.[]')
gh api "repos/$repo/issues/$n/comments?per_page=10"
gh api "repos/$repo/issues/$n/sub_issues" | grep -F algo
gh api 'repos/dono/repo/labels'
gh api -H "Accept: application/vnd.github+json" "repos/$repo/pulls"
gh api -X GET "repos/$repo/issues" -f state=open
gh api --method GET "repos/$repo/issues" -F per_page=100
gh api "repos/$repo/issues/1"; gh api "repos/$repo/tags"
gh api --paginate "repos/$repo/labels"; gh api "repos/$repo/branches"
if ! gh api "repos/$repo/releases"; then :; fi
gh api \
  "repos/$repo/commits" --jq '.[0]'
gh	api	"repos/x"; gh api	"repos/$repo/commits/$sha/check-runs"
gh api "repos/$repo/labels"; gh api --paginate "repos/$repo/tags"
x=$(gh api repos/dono/repo/labels)
gh api "repos/x/labels" | grep -F a=b
gh api "repos/x/labels" && curl -X POST http://y
gh api repos/x/labels; echo "--paginate"
gh api --jq '.[] | "a/b"' "repos/x/labels"
gh  api "repos/x/labels"
gh api "repos/x/labels/"
gh api repos/x/labels # --paginate
gh api --method=GET repos/x/labels --field=a=b
gh api -X "GET" repos/x/labels -f a=b
gh api --jq "a \" b" repos/x/labels
gh api repos/x/labels 2>&1 | cat
gh	api	repos/x/labels	--jq	.x
gh api repos/x/labels \
# comentário
--paginate
gh api -XGET repos/x/labels -f state=open
gh api -X POST repos/x/labels -f a=b; gh api repos/x/labels
gh api repos/x/labels?outro_per_page=1
gh api --jq '\' repos/x/labels ' --paginate'
gh api -X=GET repos/x/labels -f state=open
F
sh "$cmd" "$tmp/ruim.sh" >"$tmp/saida" 2>&1
confere "$?" 1 "sai com 1 quando há lista sem paginar"
confere "$(acusadas)" "1 2 3 4 5 6 7 8 9 10 11 12 13 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 33 34 35 36 37" "acusa cada lista, com aspas ou sem, com filtro, com GET explícito, no meio da linha e na linha continuada"
confere "$(head -1 "$tmp/saida")" "aviso: $tmp/ruim.sh:1: a consulta lê só a primeira página de rulesets; use --paginate (ou per_page=1, se só o primeiro item interessa)" "a mensagem diz o arquivo, a linha, a lista e o que fazer"

# Letra com acento logo depois do gh api, em terminal UTF-8: o awk do macOS parava ao ler um pedaço da letra
cat >"$tmp/acento.md" <<'F'
o gh api não lê tudo
gh api repos/x/labels --jq '.[] | "é"'
gh api --paginate repos/x/labels --jq '"ação"'
F
for idioma in C pt_BR.UTF-8; do
  LC_ALL=$idioma sh "$cmd" "$tmp/acento.md" >"$tmp/saida" 2>&1
  confere "$? $(acusadas) $(wc -l <"$tmp/saida" | tr -d ' ')" "1 2 1" "$idioma: texto com acento é lido até o fim"
done

# O que não é lista lida pela metade fica de fora
cat >"$tmp/boa.sh" <<'F'
# gh api "repos/$repo/rulesets"
  # gh api "repos/$repo/rulesets"
gh api --paginate "repos/$repo/rulesets?per_page=100"
gh api "repos/$repo/rulesets" --paginate
gh api "repos/$repo/milestones?state=open&per_page=1" --jq '.[0].title'
gh api "repos/$repo/milestones?per_page=1&state=open"
gh api "repos/$repo/rulesets/$id"
gh api "repos/$repo/issues/7"
gh api "repos/$repo" --jq .name
gh api user --jq .login
gh api -X POST "repos/$repo/rulesets" --input corpo.json
gh api "repos/$repo/rulesets" --input corpo.json
gh api --method PATCH "repos/$repo/labels"
gh api -X PUT "repos/$repo/labels"
gh api -X DELETE "repos/$repo/labels"
gh api "repos/$repo/milestones" -f title="$t"
gh api "repos/$repo/issues/1/labels" -f "labels[]=bug"
gh api "repos/$repo/milestones" -F numero=1
gh api \
  --paginate "repos/$repo/commits"
gh api -X POST "repos/$repo/forks"
gh api -X "PATCH" "repos/$repo/labels"
gh api --method=DELETE "repos/$repo/labels"
gh api repos/dono/repo/labels?per_page=1
gh api repos/x/labels --field name=x
gh api repos/x/labels --raw-field name=x
gh api repos/x/labels --raw-field=name=x
gh api --jq '.[] | ")"' --paginate repos/x/labels
gh api repos/x/labels 2>&1 --paginate
gh api -H "a: b" -q .x -t y --header c --template d --cache 1h --hostname h -p z --preview w "repos/x" labels
gh api \
# fora do comentário
gh api repos/x/labels --jq "a \" ; b" --paginate
	# gh api repos/x/labels
gh api repos/x/labels#b --paginate
gh api -XPOST repos/x/labels
gh api -XDELETE repos/x/labels
gh api repos/x/labels -fname=x
gh api repos/x/labels -Fname=x
gh api graphql -f query="$q"
gh issue list --limit 500
F
sh "$cmd" "$tmp/boa.sh" >"$tmp/saida" 2>&1
confere "$? $(acusadas)" "0 " "não acusa a consulta paginada, a de um item, a que grava, o comentário nem o GraphQL"

# Cada nome da lista é acusado
sed -n 's/^ *n = split("\(artifacts[^"]*\)".*/\1/p' "$cmd" | tr ' ' '\n' | sed 's|^|gh api repos/x/|' >"$tmp/nomes.sh"
sh "$cmd" "$tmp/nomes.sh" >"$tmp/saida" 2>&1
confere "$(grep -c '^aviso: ' "$tmp/saida")" "$(grep -c . "$tmp/nomes.sh")" "acusa cada um dos nomes de listas"
for nome in blocked_by comments issues labels milestones pulls reviews rulesets sub_issues timeline; do
  confere "$(grep -c "página de $nome;" "$tmp/saida")" 1 "acusa a lista $nome"
done

# O valor de cada opção não é tomado pelo endereço, mesmo com barra
for opcao in -H --header -q --jq -t --template --cache --hostname -p --preview "-X GET -f" "-X GET --raw-field" "-X GET -F" "-X GET --field" "-X GET --input"; do
  printf 'gh api %s a/b=c repos/x/labels\n' "$opcao" >"$tmp/opcao.sh"
  sh "$cmd" "$tmp/opcao.sh" >"$tmp/saida" 2>&1
  confere "$? $(acusadas)" "1 1" "o valor de $opcao não é o endereço"
done
for opcao in -Ha/b -q.a/b -ta/b -pa/b; do
  printf 'gh api %s repos/x/labels --paginate\ngh api %s repos/x/labels\n' "$opcao" "$opcao" >"$tmp/opcao.sh"
  sh "$cmd" "$tmp/opcao.sh" >"$tmp/saida" 2>&1
  confere "$? $(acusadas)" "1 2" "o valor colado em $opcao não é o endereço"
done
printf 'gh api --method GET repos/x/labels\ngh api -X GET repos/x/labels\n' >"$tmp/opcao.sh"
sh "$cmd" "$tmp/opcao.sh" >"$tmp/saida" 2>&1
confere "$? $(acusadas)" "1 1 2" "o GET antes do endereço não é o endereço"

# Em Markdown, o comando acaba na crase: o que o texto diz depois não vale por ele
cat >"$tmp/texto.md" <<'F'
Rodar `gh api repos/{dono}/{repo}/milestones` e, na outra lista, usar `--paginate`.
Rodar `gh api --paginate "repos/{dono}/{repo}/milestones"`.
O `gh api` lê as listas de repos/dono/repo/labels.
F
sh "$cmd" "$tmp/texto.md" >"$tmp/saida" 2>&1
confere "$? $(acusadas)" "1 1" "em texto, o --paginate de outro comando não vale"

# Vários arquivos: a linha é contada em cada um, e a continuação não passa de um para o outro
printf 'gh api %s\n' \\ >"$tmp/a.sh"
printf '"repos/x/labels"\ngh api "repos/x/labels"\n' >"$tmp/b.sh"
sh "$cmd" "$tmp/a.sh" "$tmp/b.sh" >"$tmp/saida" 2>&1
confere "$? $(acusadas)" "1 2" "vários arquivos: a linha é a de cada um"

sh "$cmd" >"$tmp/saida" 2>&1
confere "$?" 2 "sem arquivo: erro de uso"
sh "$cmd" "$tmp/boa.sh" "$tmp/nao-existe.sh" >"$tmp/saida" 2>&1
confere "$? $(grep -c "^erro: não consegui ler $tmp/nao-existe.sh$" "$tmp/saida")" "2 1" "arquivo que não existe: erro"

sh "$cmd" "$tmp" >"$tmp/saida" 2>&1
confere "$? $(grep -c "^erro: não consegui ler $tmp$" "$tmp/saida")" "2 1" "pasta no lugar de arquivo: erro"
cp "$tmp/boa.sh" "$tmp/fechado.sh"; chmod 000 "$tmp/fechado.sh"
if [ -r "$tmp/fechado.sh" ]; then echo "aviso: o usuário lê qualquer arquivo; caso do arquivo sem permissão pulado"; else
  sh "$cmd" "$tmp/fechado.sh" >"$tmp/saida" 2>&1
  confere "$? $(grep -c '^erro: não consegui ler ' "$tmp/saida")" "2 1" "arquivo sem permissão de leitura: erro"
fi

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
