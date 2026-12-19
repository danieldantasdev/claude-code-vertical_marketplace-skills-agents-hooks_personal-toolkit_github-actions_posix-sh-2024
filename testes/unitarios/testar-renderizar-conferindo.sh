#!/bin/sh
# Testes do renderizar-conferindo.sh, com um "quarto" simulado.
# Uso: sh testes/unitarios/testar-renderizar-conferindo.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/testes-de-livro/renderizar-conferindo.sh"
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# "quarto" simulado: escreve $SAIDA_OUT no stdout, $SAIDA_ERR no stderr e sai com $STATUS_QUARTO
cat >"$falso/quarto" <<'FIM'
#!/bin/sh
[ -z "${SAIDA_OUT:-}" ] || printf '%s\n' "$SAIDA_OUT"
[ -z "${SAIDA_ERR:-}" ] || printf '%s\n' "$SAIDA_ERR" >&2
exit "${STATUS_QUARTO:-0}"
FIM
chmod +x "$falso/quarto"
PATH="$falso:$PATH"
export PATH

AVISO='WARNING (/tmp/x.qmd) Unable to resolve crossref @tbl-modelo'

saida=$(SAIDA_ERR="$AVISO" sh "$cmd" --referencia-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 1 "com o aviso (no stderr) e a opção ligada, falha"
confere "$(printf '%s\n' "$saida" | grep -c "^::error::.*referência cruzada não resolvida")" 1 "mensagem de erro em português"
confere "$(printf '%s\n' "$saida" | grep -c 'Unable to resolve crossref @tbl-modelo')" 2 "mostra a saída do render e cita a linha do aviso no erro"

saida=$(SAIDA_OUT="$AVISO" sh "$cmd" --referencia-reprova quarto render --to pdf 2>&1); estado=$?
confere "$estado" 1 "com o aviso (no stdout) e a opção ligada, falha"

saida=$(SAIDA_OUT="Output created: livro.epub" sh "$cmd" --referencia-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 0 "sem o aviso, passa"
confere "$(printf '%s\n' "$saida" | grep -c 'Output created: livro.epub')" 1 "mostra a saída do render"

saida=$(sh "$cmd" --referencia-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 0 "log vazio passa"

saida=$(STATUS_QUARTO=3 SAIDA_ERR="ERROR: render quebrou" sh "$cmd" --referencia-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 3 "o status do render é preservado quando ele falha"

saida=$(STATUS_QUARTO=3 SAIDA_ERR="$AVISO" sh "$cmd" --referencia-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 3 "o status do render vale mais que o aviso"

saida=$(SAIDA_ERR="$AVISO" sh "$cmd" quarto render --to epub 2>&1); estado=$?
confere "$estado" 0 "sem a opção, o aviso não reprova"
confere "$(printf '%s\n' "$saida" | grep -c 'Unable to resolve crossref')" 1 "sem a opção, a saída continua aparecendo"

saida=$(STATUS_QUARTO=5 sh "$cmd" quarto render --to epub 2>&1); estado=$?
confere "$estado" 5 "sem a opção, o status do render também é preservado"

# Citação não resolvida (Citeproc): padrão próprio, com a opção --citacao-reprova
CITACAO='[WARNING] Citeproc: citation chave-que-nao-existe not found'

saida=$(SAIDA_ERR="$CITACAO" sh "$cmd" --citacao-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 1 "citação não resolvida com a opção ligada, falha"
confere "$(printf '%s\n' "$saida" | grep -c "^::error::.*citação não resolvida")" 1 "mensagem de erro da citação, em português"
confere "$(printf '%s\n' "$saida" | grep -c 'Citeproc: citation chave-que-nao-existe not found')" 2 "mostra a saída do render e cita a linha da citação no erro"

saida=$(SAIDA_OUT="Output created: livro.epub" sh "$cmd" --citacao-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 0 "sem citação não resolvida, passa"

saida=$(sh "$cmd" --citacao-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 0 "log vazio passa com a opção da citação"

saida=$(SAIDA_ERR="$CITACAO" sh "$cmd" --referencia-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 0 "a citação não resolvida não reprova só com a opção da referência"

saida=$(SAIDA_ERR="$AVISO" sh "$cmd" --citacao-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 0 "a referência cruzada não reprova só com a opção da citação"

saida=$(SAIDA_ERR="$CITACAO" sh "$cmd" quarto render --to epub 2>&1); estado=$?
confere "$estado" 0 "sem opção, a citação não resolvida não reprova"

saida=$(STATUS_QUARTO=4 SAIDA_ERR="$CITACAO" sh "$cmd" --citacao-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 4 "o status do render vale mais que a citação"

saida=$(SAIDA_ERR="$AVISO
$CITACAO" sh "$cmd" --referencia-reprova --citacao-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 1 "as duas opções juntas falham com os dois avisos"
confere "$(printf '%s\n' "$saida" | grep -c '^::error::')" 2 "as duas opções juntas acusam as duas coisas"

saida=$(SAIDA_ERR="$CITACAO" sh "$cmd" --citacao-reprova --referencia-reprova quarto render --to epub 2>&1); estado=$?
confere "$estado" 1 "a ordem das opções não importa"

saida=$(sh "$cmd" 2>&1); estado=$?
confere "$estado" 2 "sem comando, falha"
confere "$saida" "erro: informe o comando do render (por exemplo: quarto render --to epub)" "mensagem em português sem comando"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
