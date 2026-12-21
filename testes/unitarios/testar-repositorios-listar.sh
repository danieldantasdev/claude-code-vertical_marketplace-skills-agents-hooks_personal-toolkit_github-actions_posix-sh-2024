#!/bin/sh
# Testes do comando repositorios-listar, com um gh simulado no PATH.
# Uso: sh testes/unitarios/testar-repositorios-listar.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/repositorios-listar"
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# gh simulado: "api user" devolve a conta; "repo list" registra os argumentos e devolve dois repositórios
cat >"$falso/gh" <<'GH'
#!/bin/sh
case "$1 $2" in
  "api user") echo conta-logada ;;
  "repo list")
    printf '%s\n' "$*" >"$(dirname "$0")/argumentos"
    printf '%s\n' '[{"name":"zeta","description":"Livro | Kindle\nem português","url":"https://github.com/d/zeta","visibility":"PRIVATE"},{"name":"alfa","description":null,"url":"https://github.com/d/alfa","visibility":"PUBLIC"}]' ;;
  *) exit 1 ;;
esac
GH
chmod +x "$falso/gh"
PATH="$falso:$PATH"
export PATH

saida=$(sh "$cmd")
confere "$?" 0 "roda com os padrões"
confere "$(printf '%s\n' "$saida" | head -1 | cut -f1)" alfa "ordena pelo nome"
confere "$(printf '%s\n' "$saida" | sed -n 2p | cut -f3)" private "visibilidade em minúsculas"
confere "$(cat "$falso/argumentos")" "repo list conta-logada --topic claude-code --limit 1000 --json name,description,url,visibility" "usa a conta logada e o tópico claude-code"

sh "$cmd" --dono outro --topico livro >/dev/null
confere "$(cut -d' ' -f3,5 "$falso/argumentos")" "outro livro" "aceita --dono e --topico"

md=$(sh "$cmd" --formato markdown)
confere "$(printf '%s\n' "$md" | head -1)" "| Repositório | Propósito | Visibilidade |" "markdown com cabeçalho"
confere "$(printf '%s\n' "$md" | grep -c 'zeta.*Livro \\| Kindle em português')" 1 "markdown escapa a barra vertical"

sh "$cmd" --formato json >/dev/null 2>&1
confere "$?" 1 "recusa formato desconhecido"

erro=$(sh "$cmd" --dono 2>&1)
confere "$?" 1 "recusa opção sem valor"
confere "$erro" "erro: a opção --dono precisa de um valor" "mensagem em português para opção sem valor"

sh "$cmd" --outra >/dev/null 2>&1
confere "$?" 1 "recusa opção desconhecida"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
