#!/bin/sh
# Testes do verificar-links.sh com curl e gh simulados no PATH: nada sai da máquina.
# Uso: sh testes/unitarios/testar-verificar-links.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script="$raiz/codigos-fontes/testes-de-livro/verificar-links.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# curl simulado: procura a url em $FALSO_DIR/respostas ("url<TAB>HEAD<TAB>GET", cada um "código/rc")
# e imprime só o código, como o -w '%{http_code}'; sai com o rc. Registra o método de cada chamada.
mkdir "$tmp/falsos"
cat >"$tmp/falsos/curl" <<'CURL'
#!/bin/sh
metodo=GET
for a in "$@"; do [ "$a" = "-I" ] && metodo=HEAD; url=$a; done
printf '%s %s\n' "$metodo" "$url" >>"$FALSO_DIR/curl.log"
linha=$(grep -F "$url	" "$FALSO_DIR/respostas" | head -1)
if [ "$metodo" = HEAD ]; then par=$(printf '%s' "$linha" | cut -f2); else par=$(printf '%s' "$linha" | cut -f3); fi
[ -n "$par" ] || par="000/28"
printf '%s' "${par%/*}"
exit "${par#*/}"
CURL
# gh simulado: registra as chamadas; "issue list" devolve os títulos de $FALSO_DIR/abertas; "api" devolve a milestone
cat >"$tmp/falsos/gh" <<'GH'
#!/bin/sh
printf '%s\n' "$*" >>"$FALSO_DIR/gh.log"
case "$1 $2" in
  "issue list") cat "$FALSO_DIR/abertas" 2>/dev/null ;;
  "api repos/{owner}/{repo}/milestones?state=open&sort=due_on&direction=asc&per_page=1") [ -f "$FALSO_DIR/sem-milestone" ] || echo "v1.1.0 · Publicação" ;;
esac
exit 0
GH
chmod +x "$tmp/falsos/curl" "$tmp/falsos/gh"
export FALSO_DIR="$tmp" PATH="$tmp/falsos:$PATH"

livro() {
  rm -rf "$tmp/livro" "$tmp/respostas" "$tmp/curl.log" "$tmp/gh.log" "$tmp/abertas" "$tmp/sem-milestone" "$tmp/resumo"
  mkdir -p "$tmp/livro/codigos-fontes"
  : >"$tmp/curl.log"; : >"$tmp/gh.log"
  cat >"$tmp/livro/codigos-fontes/referencias.bib" <<'BIB'
@online{a-ok,
  title        = {A},
  url          = {https://exemplo.test/a},
  urldate      = {2026-12-14}
}

@online{b-morto,
  title        = {B},
  url          = {https://exemplo.test/b},
  urldate      = {2026-12-14}
}
BIB
}
resposta() { printf '%s\t%s\t%s\n' "$1" "$2" "$3" >>"$tmp/respostas"; }
roda() { sh "$script" "$@" >"$tmp/saida" 2>&1; echo $?; }
menciona() { grep -c -- "$1" "$tmp/saida" || true; }
criou() { grep -c '^issue create' "$tmp/gh.log" || true; }

# 1. Tudo ok: nenhuma tarefa
livro; resposta https://exemplo.test/a 200/0 200/0; resposta https://exemplo.test/b 301/0 301/0
confere "$(roda "$tmp/livro")" 0 "links ok: sai com 0"
confere "$(menciona '2 links: 2 ok, 0 quebrados, 0 inconclusivos')" 1 "links ok: o resumo conta os dois"
confere "$(criou)" 0 "links ok: nenhuma tarefa"

# 2. 404 e 410 são quebrados e abrem uma tarefa cada
livro; resposta https://exemplo.test/a 404/0 404/0; resposta https://exemplo.test/b 410/0 410/0
confere "$(roda "$tmp/livro")" 0 "404 e 410: sai com 0 mesmo assim (não bloqueia)"
confere "$(criou)" 2 "404 e 410: uma tarefa para cada"
confere "$(grep -c 'docs: corrige o link quebrado de a-ok' "$tmp/gh.log")" 1 "404: o título cita a chave"
confere "$(grep -c -- '--milestone v1.1.0 · Publicação' "$tmp/gh.log")" 2 "tarefa na milestone aberta mais próxima"
confere "$(grep -c -- '--label área: documentação' "$tmp/gh.log")" 2 "tarefa com o rótulo área: documentação"

# 3. Falha de DNS (código 000 e saída 6) é quebrado
livro; resposta https://exemplo.test/a 200/0 200/0; resposta https://exemplo.test/b 000/6 000/6
roda "$tmp/livro" >/dev/null
confere "$(criou)" 1 "falha de DNS: abre tarefa"
confere "$(menciona 'quebrado.*b-morto.*(DNS)')" 1 "falha de DNS: a saída diz DNS"

# 4. 403, 429, 503 e tempo esgotado são inconclusivos: nenhuma tarefa
livro; resposta https://exemplo.test/a 403/0 403/0; resposta https://exemplo.test/b 429/0 429/0
roda "$tmp/livro" >/dev/null
confere "$(criou)" 0 "403 e 429: inconclusivos, nenhuma tarefa"
confere "$(menciona '2 inconclusivos')" 1 "403 e 429: contados como inconclusivos"
livro; resposta https://exemplo.test/a 503/0 503/0; resposta https://exemplo.test/b 000/28 000/28
roda "$tmp/livro" >/dev/null
confere "$(criou)" 0 "503 e tempo esgotado: inconclusivos, nenhuma tarefa"

# 5. HEAD recusado e GET aceito: ok, e o GET foi tentado
livro; resposta https://exemplo.test/a 405/0 200/0; resposta https://exemplo.test/b 200/0 200/0
roda "$tmp/livro" >/dev/null
confere "$(menciona '2 ok')" 1 "HEAD 405 e GET 200: ok"
confere "$(grep -c '^GET https://exemplo.test/a' "$tmp/curl.log")" 1 "HEAD recusado: tenta o GET"
confere "$(grep -c '^GET https://exemplo.test/b' "$tmp/curl.log")" 0 "HEAD aceito: não tenta o GET"

# 5b. HEAD responde 404 e o GET responde 200 (como o nuget.org): ok, sem tarefa
livro; resposta https://exemplo.test/a 404/0 200/0; resposta https://exemplo.test/b 200/0 200/0
roda "$tmp/livro" >/dev/null
confere "$(menciona '2 ok, 0 quebrados')" 1 "HEAD 404 e GET 200: ok, não quebrado"
confere "$(criou)" 0 "HEAD 404 e GET 200: nenhuma tarefa"
confere "$(grep -c '^GET https://exemplo.test/a' "$tmp/curl.log")" 1 "HEAD 404: confirma com o GET"
# 404 que o GET também confirma continua quebrado, e 410 também
livro; resposta https://exemplo.test/a 404/0 404/0; resposta https://exemplo.test/b 410/0 410/0
roda "$tmp/livro" >/dev/null
confere "$(criou)" 2 "HEAD e GET com 404 ou 410: continua quebrado"
# HEAD 503 e GET 200: ok (o servidor só falhou no HEAD)
livro; resposta https://exemplo.test/a 503/0 200/0; resposta https://exemplo.test/b 200/0 200/0
roda "$tmp/livro" >/dev/null
confere "$(menciona '2 ok')" 1 "HEAD 503 e GET 200: ok"
# Falha de DNS não faz a segunda consulta
livro; resposta https://exemplo.test/a 200/0 200/0; resposta https://exemplo.test/b 000/6 200/0
roda "$tmp/livro" >/dev/null
confere "$(grep -c '^GET https://exemplo.test/b' "$tmp/curl.log")" 0 "DNS: não repete com GET"
confere "$(criou)" 1 "DNS: continua quebrado"

# 6. Tarefa já aberta para a mesma chave: não repete
livro; resposta https://exemplo.test/a 200/0 200/0; resposta https://exemplo.test/b 404/0 404/0
printf 'docs: corrige o link quebrado de b-morto\nOutra tarefa\n' >"$tmp/abertas"
roda "$tmp/livro" >/dev/null
confere "$(criou)" 0 "tarefa já aberta: não abre outra"
confere "$(menciona 'Tarefa já aberta')" 1 "tarefa já aberta: avisa"

# 7. Sem milestone aberta: cria a tarefa sem --milestone
livro; resposta https://exemplo.test/a 200/0 200/0; resposta https://exemplo.test/b 404/0 404/0; : >"$tmp/sem-milestone"
roda "$tmp/livro" >/dev/null
confere "$(criou)" 1 "sem milestone: ainda abre a tarefa"
confere "$(grep -c -- '--milestone' "$tmp/gh.log")" 0 "sem milestone: sem a opção --milestone"

# 8. --sem-tarefas: lista e não chama o gh
livro; resposta https://exemplo.test/a 404/0 404/0; resposta https://exemplo.test/b 200/0 200/0
confere "$(roda --sem-tarefas "$tmp/livro")" 0 "--sem-tarefas: sai com 0"
confere "$(wc -c <"$tmp/gh.log" | tr -d ' ')" 0 "--sem-tarefas: não chama o gh"
confere "$(menciona '1 quebrados')" 1 "--sem-tarefas: ainda lista o link quebrado"

# 9. Resumo da execução
livro; resposta https://exemplo.test/a 404/0 404/0; resposta https://exemplo.test/b 403/0 403/0
GITHUB_STEP_SUMMARY="$tmp/resumo" roda "$tmp/livro" >/dev/null
confere "$(grep -c 'a-ok' "$tmp/resumo")" 1 "resumo: lista o quebrado"
confere "$(grep -c -- '^- .a-ok.: https://exemplo.test/a (404)$' "$tmp/resumo")" 1 "resumo: a linha do quebrado vem em Markdown, com a chave entre crases"
confere "$(grep -c 'Inconclusivos' "$tmp/resumo")" 1 "resumo: lista os inconclusivos à parte"

# 10. Livro sem referencias.bib: avisa e passa
livro; rm "$tmp/livro/codigos-fontes/referencias.bib"
confere "$(roda "$tmp/livro")" 0 "sem referencias.bib: sai com 0"
confere "$(menciona 'nada a verificar')" 1 "sem referencias.bib: avisa"

# 11. Raiz inválida
confere "$(roda "$tmp/nao-existe")" 2 "raiz inválida: sai com 2"

exit "$falhas"
