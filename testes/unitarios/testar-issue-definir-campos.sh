#!/bin/sh
# Testes do comando issue-definir-campos, com um gh simulado no PATH: campos da issue e a sugestão de
# modelo de linguagem, que sai igual nos campos e na primeira linha do descritivo.
# Uso: sh testes/unitarios/testar-issue-definir-campos.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/issue-definir-campos"
command -v jq >/dev/null 2>&1 || { echo "aviso: jq não encontrado; teste pulado"; exit 0; }
falso=$(mktemp -d)
trap 'rm -rf "$falso"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado "%s", obtido "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
contem() {
  case "$1" in *"$2"*) printf 'ok    %s\n' "$3" ;; *) printf 'FALHA %s (não achei "%s" em "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)) ;; esac
}

# gh simulado. GH_FALHA=ler, campos ou escrever faz a chamada correspondente falhar.
cat >"$falso/gh" <<'GH'
#!/bin/sh
d=$(dirname "$0")
printf '%s\n' "$*" >>"$d/chamadas"
falha() { [ "${GH_FALHA:-}" != "$1" ] || { printf '%s\n' 'gh: erro simulado' >&2; exit 1; }; }
case "$*" in
  "issue edit "*) exit 0 ;;
  "api graphql "*setIssueFieldValue*) falha campos; printf '%s\n' "$*" >"$d/gravado"; printf '{}\n' ;;
  "api graphql "*issueFields*) cat "$d/conta.json" ;;
  "api repos/dono/repo-x/issues/7 --jq "*) falha ler; jq -r "$4" "$d/issue.json" ;;
  "api -X PATCH repos/dono/repo-x/issues/7 -F body=@"*) falha escrever; cp "${6#body=@}" "$d/corpo-novo" ;;
  *) printf 'chamada inesperada: %s\n' "$*" >&2; exit 1 ;;
esac
GH
chmod +x "$falso/gh"
PATH="$falso:$PATH"
export PATH

cat >"$falso/conta-completa.json" <<'JSON'
{"data":{"repository":{"issue":{"id":"I_7"},"issueFields":{"nodes":[
{"id":"C_prio","name":"Prioridade","options":[{"id":"o_alta","name":"Alta"}]},
{"id":"C_esf","name":"Esforço","options":[{"id":"e_alto","name":"Alto"},{"id":"e_medio","name":"Médio"}]},
{"id":"C_mod","name":"Modelo sugerido","options":[{"id":"m_opus","name":"Opus"},{"id":"m_haiku","name":"Haiku"}]},
{"id":"C_rac","name":"Esforço de raciocínio","options":[{"id":"r_medio","name":"Médio"},{"id":"r_max","name":"Máximo"}]}]}}}}
JSON
jq 'del(.data.repository.issueFields.nodes[] | select(.name | IN("Modelo sugerido", "Esforço de raciocínio")))' "$falso/conta-completa.json" >"$falso/conta-antiga.json"

# prepara CORPO: uma issue com esse descritivo (null quando não há)
prepara() {
  rm -f "$falso/gravado" "$falso/corpo-novo" "$falso/chamadas"
  cp "$falso/conta-completa.json" "$falso/conta.json"
  if [ "$1" = null ]; then printf '{"body":null}\n' >"$falso/issue.json"; else printf '%s' "$1" | jq -Rs '{body: .}' >"$falso/issue.json"; fi
  GH_FALHA=""; export GH_FALHA
}
rodar() { saida=$(sh "$cmd" --issue https://github.com/dono/repo-x/issues/7 "$@" 2>&1); codigo=$?; }
novo() { cat "$falso/corpo-novo" 2>/dev/null || printf 'não escreveu'; }
gravado() { cat "$falso/gravado" 2>/dev/null || printf 'não gravou'; }
sugestao='**Modelo sugerido:** Opus, esforço de raciocínio médio. Motivo: vale para todos.'

prepara '## Objetivo
Texto.'
rodar --modelo-sugerido Opus --raciocinio Médio --motivo "vale para todos."
confere "$codigo" 0 "sugestão completa: sai com 0"
contem "$(gravado)" '{fieldId:"C_mod",singleSelectOptionId:"m_opus"},{fieldId:"C_rac",singleSelectOptionId:"r_medio"}' "grava os dois campos, sem trocar o Médio do Esforço pelo do raciocínio"
confere "$(novo)" "$sugestao

## Objetivo
Texto." "a sugestão entra na primeira linha, com o texto antigo inteiro depois"

prepara "$sugestao

## Objetivo
Texto."
rodar --modelo-sugerido Haiku --raciocinio Máximo --motivo "mudou."
confere "$(novo)" "**Modelo sugerido:** Haiku, esforço de raciocínio máximo. Motivo: mudou.

## Objetivo
Texto." "a sugestão antiga é trocada, sem duplicar"

prepara "$sugestao

## Objetivo
Texto."
rodar --modelo-sugerido Opus --raciocinio Médio --motivo "vale para todos."
confere "$codigo $(novo)" "0 não escreveu" "rodar de novo com os mesmos valores não mexe no descritivo"

prepara '## Objetivo
O texto cita
**Modelo sugerido:** no meio.'
rodar --modelo-sugerido Opus --raciocinio Médio --motivo "vale para todos."
confere "$(novo)" "$sugestao

## Objetivo
O texto cita
**Modelo sugerido:** no meio." "a linha parecida no meio do texto fica como está"

prepara null
rodar --modelo-sugerido Opus --raciocinio Médio --motivo "vale para todos."
confere "$(novo)" "$sugestao" "descritivo vazio recebe só a sugestão"

# shellcheck disable=SC2016 # o texto leva $ de propósito
prepara 'a\tb "c" $d'
# shellcheck disable=SC2016 # o texto leva $ e crases de propósito
rodar --modelo-sugerido Opus --raciocinio Médio --motivo 'usa `sh`, \n e $HOME & "aspas".'
# shellcheck disable=SC2016 # o texto leva $ e crases de propósito
confere "$(novo)" '**Modelo sugerido:** Opus, esforço de raciocínio médio. Motivo: usa `sh`, \n e $HOME & "aspas".

a\tb "c" $d' "barra invertida, cifrão, aspas e crases passam sem mudar"

for falta in "--modelo-sugerido Opus" "--raciocinio Médio" "--motivo x" "--modelo-sugerido Opus --raciocinio Médio"; do
  prepara texto
  # shellcheck disable=SC2086 # as opções são palavras separadas de propósito
  rodar $falta
  confere "$codigo $(gravado) $(novo)" "1 não gravou não escreveu" "só $falta: recusa e não muda nada"
done

prepara texto
rodar --modelo-sugerido Opus --raciocinio Gigante --motivo "x."
confere "$codigo $(gravado) $(novo)" "1 não gravou não escreveu" "opção que não existe: não muda nada"
contem "$saida" "o campo Esforço de raciocínio não tem a opção Gigante" "a mensagem diz o campo e a opção"

prepara texto
cp "$falso/conta-antiga.json" "$falso/conta.json"
rodar --prioridade Alta --modelo-sugerido Opus --raciocinio Médio --motivo "vale para todos."
confere "$codigo" 0 "conta ainda sem os campos novos: sai com 0"
contem "$(gravado)" '[{fieldId:"C_prio",singleSelectOptionId:"o_alta"}]' "os campos que a conta tem são gravados"
confere "$(novo)" "$sugestao

texto" "e a sugestão fica ao menos no descritivo"
contem "$saida" "aviso: a conta não tem o campo de issue Modelo sugerido" "o aviso diz o campo que falta"

prepara texto
cp "$falso/conta-antiga.json" "$falso/conta.json"
rodar --modelo-sugerido Opus --raciocinio Médio --motivo "vale para todos."
confere "$codigo $(gravado)" "0 não gravou" "só a sugestão, sem campo na conta: não manda gravação vazia"

prepara texto
jq 'del(.data.repository.issueFields.nodes[] | select(.name == "Prioridade"))' "$falso/conta-completa.json" >"$falso/conta.json"
rodar --prioridade Alta --modelo-sugerido Opus --raciocinio Médio --motivo "x."
confere "$codigo $(gravado) $(novo)" "1 não gravou não escreveu" "falta de um campo antigo continua sendo erro"

prepara texto
rodar --modelo-sugerido Opus --raciocinio Médio --motivo "duas
linhas."
confere "$(novo)" "**Modelo sugerido:** Opus, esforço de raciocínio médio. Motivo: duas linhas.

texto" "motivo com quebra de linha vira uma linha só"

for ponto in ler campos; do
  prepara texto
  GH_FALHA=$ponto
  rodar --modelo-sugerido Opus --raciocinio Médio --motivo "x."
  confere "$([ "$codigo" -ne 0 ] && echo erro) $(gravado) $(novo)" "erro não gravou não escreveu" "falha em $ponto: sai com erro e não apaga o descritivo"
done
prepara texto
GH_FALHA=escrever
rodar --modelo-sugerido Opus --raciocinio Médio --motivo "x."
confere "$codigo" 1 "falha ao escrever o descritivo: sai com 1"
contem "$saida" "os campos foram preenchidos, mas não consegui escrever" "a mensagem diz o que ficou feito"

prepara texto
rodar --tipo Erro --prioridade Alta --esforco Alto
confere "$codigo $(novo)" "0 não escreveu" "sem a sugestão, o descritivo não é tocado"
contem "$(gravado)" '[{fieldId:"C_prio",singleSelectOptionId:"o_alta"},{fieldId:"C_esf",singleSelectOptionId:"e_alto"}]' "os campos de antes continuam iguais"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
