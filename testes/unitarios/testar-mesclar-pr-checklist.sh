#!/bin/sh
# Testa os dois comandos de checklist do passo "Checklists marcados, sempre" da skill github-mesclar-pr (marcar os itens e conferir que
# nenhum sobrou), lidos do próprio SKILL.md: a contagem só vale para item de checklist de verdade, e o
# texto "- [ ]" escrito entre crases não conta.
# Uso: sh testes/unitarios/testar-mesclar-pr-checklist.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
skill="$raiz/codigos-fontes/plugins/base/skills/github-mesclar-pr/SKILL.md"
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# Os comandos saem do SKILL.md, para o teste cair se a skill mudar de padrão
contar=$(sed -n "s/.*| grep -c '\([^']*\)'.\{0,2\}deve dar 0.*/\1/p" "$skill" | head -1)
marcares=$(sed -n "s/.*| sed '\(s\/[^']*\)' >\"\$corpo\".*/\1/p" "$skill")
marcar=$(printf '%s\n' "$marcares" | head -1)
confere "$(printf '%s\n' "$marcares" | grep -c .)" 2 "o passo de marcar os checklists marca duas descrições (a da tarefa e a do PR)"
confere "$(printf '%s\n' "$marcares" | sort -u | grep -c .)" 1 "os dois comandos de marcar são iguais"
confere "$([ -n "$contar" ] && echo achou || echo nao-achou)" achou "o padrão de contagem está no passo dos checklists da skill"
confere "$([ -n "$marcar" ] && echo achou || echo nao-achou)" achou "o comando de marcar está no passo dos checklists da skill"
[ -n "$contar" ] && [ -n "$marcar" ] || { echo "$falhas caso(s) falharam"; exit 1; }

total() { printf '%s\n' "$1" | grep -c "$contar" || true; }
depois_de_marcar() { printf '%s\n' "$1" | sed "$marcar"; }

item_pendente='- [ ] fazer isto'
com_crases="O corpo usa a lista (\`- [ ]\`, sem número de versão) no texto."
confere "$(total "$item_pendente")" 1 "item pendente conta"
confere "$(total "  - [ ] item recuado")" 1 "item pendente recuado conta"
confere "$(total "* [ ] item com asterisco")" 1 "item pendente com asterisco conta"
confere "$(total "- [x] item feito")" 0 "item marcado não conta"
confere "$(total "$com_crases")" 0 "o texto - [ ] entre crases no meio da frase não conta"
confere "$(total "\`- [ ]\` no começo da linha, entre crases")" 0 "o texto - [ ] entre crases no começo da linha não conta"
confere "$(total "$(printf '%s\n%s\n%s' "$item_pendente" "$com_crases" "  - [ ] outro")")" 2 "dois itens pendentes e um texto entre crases: conta 2"
confere "$(total "")" 0 "corpo vazio: 0"
confere "$(total "$(printf '%s\r' "- [ ] item com fim de linha do Windows")")" 1 "item com CRLF conta"
confere "$(depois_de_marcar "$(printf '%s\r' "- [ ] item com CRLF")" | grep -c '^- \[x\] item com CRLF')" 1 "item com CRLF é marcado"
# Limite conhecido: item dentro de bloco de código cercado conta e é marcado, porque o padrão olha só a linha
confere "$(total "$(printf '%s\n%s\n%s' '```' '- [ ] exemplo dentro do bloco' '```')")" 1 "limite conhecido: item dentro de bloco de código cercado conta"

corpo=$(printf '%s\n%s\n%s\n%s\n%s' "$item_pendente" "  - [ ] recuado" "* [ ] com asterisco" "$com_crases" "- [x] feito")
confere "$(total "$(depois_de_marcar "$corpo")")" 0 "depois de marcar, nenhum item pendente"
confere "$(depois_de_marcar "$corpo" | grep -c '^- \[x\] fazer isto$')" 1 "o item pendente virou marcado"
confere "$(depois_de_marcar "$corpo" | grep -c '^\* \[x\] com asterisco$')" 1 "o item com asterisco virou marcado"
confere "$(depois_de_marcar "$corpo" | grep -c '(.- \[ \].,')" 1 "o texto entre crases ficou como estava"

# O comando de contar, inteiro, com um gh de mentira: leitura que falha não dá 0
# shellcheck disable=SC2016 # crases do Markdown
comando=$(sed -n 's/.*Conferir que não sobrou nenhum `- \[ \]`: `\(.*\)` deve dar 0.*/\1/p' "$skill")
confere "$([ -n "$comando" ] && echo achou || echo nao-achou)" achou "o comando de contar está inteiro na skill"
# shellcheck disable=SC2016 # o texto é expandido pelo sh que o roda
rodar_contagem() { FALSO=$1 dono_repo=dono/repo tarefa=1 sh -c 'gh() { [ "$FALSO" != falha ] || return 1; printf "%s\n" "$FALSO"; }
'"$comando" 2>/dev/null; }
confere "$(rodar_contagem falha)" "" "leitura que falha: nenhum número"
confere "$(rodar_contagem "$item_pendente")" 1 "item pendente lido da API conta"
confere "$(rodar_contagem "- [x] feito")" 0 "sem item pendente: 0"

# O bloco de marcar, inteiro: leitura que falha não grava a descrição vazia
bloco=$(awk '/^ *corpo=\$\(mktemp\)$/ { dentro = 1 } /^ *```$/ { if (dentro) exit } dentro' "$skill")
confere "$(printf '%s\n' "$bloco" | grep -c -- '-X PATCH')" 2 "o bloco de marcar grava as duas descrições"
gravadas=$(mktemp)
# shellcheck disable=SC2016 # o texto é expandido pelo sh que o roda
marcar_tudo() { : >"$gravadas"; FALSO=$1 GRAVADAS=$gravadas dono_repo=dono/repo tarefa=1 pr=2 sh -c 'gh() {
  case "$*" in *PATCH*) for a in "$@"; do case $a in body=@*) cat "${a#body=@}" >>"$GRAVADAS" ;; esac; done; printf "fim %s\n" "$4" >>"$GRAVADAS" ;;
    *"$FALSO"*) return 1 ;;
    *) printf "%s\n" "- [ ] $2" ;; esac; }
'"$bloco"; }
confere "$(marcar_tudo nada; tr '\n' '|' <"$gravadas")" "- [x] repos/dono/repo/issues/1|fim repos/dono/repo/issues/1|- [x] repos/dono/repo/pulls/2|fim repos/dono/repo/pulls/2|" "marca a tarefa e o PR"
saida=$(marcar_tudo issues/1)
confere "$(printf '%s\n' "$saida" | grep -cxF 'a descrição da tarefa não foi marcada: repetir uma vez e, falhando de novo, parar e avisar o usuário') $(grep -c '^fim' "$gravadas") $(grep -c 'issues/1' "$gravadas")" "1 1 0" "leitura da tarefa que falha: avisa e não a grava"
saida=$(marcar_tudo pulls/2)
confere "$(printf '%s\n' "$saida" | grep -cxF 'a descrição do PR não foi marcada: repetir uma vez e, falhando de novo, parar e avisar o usuário') $(grep -c '^fim' "$gravadas") $(grep -c 'pulls/2' "$gravadas")" "1 1 0" "leitura do PR que falha: avisa e não o grava"
rm -f "$gravadas"
confere "$(grep -cF 'deve dar 0 (sem número nenhum, a leitura falhou: repetir uma vez e, falhando de novo, parar e avisar o usuário;' "$skill")" 1 "sem número, a skill manda repetir uma vez e parar"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
