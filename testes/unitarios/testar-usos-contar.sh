#!/bin/sh
# Testes do comando usos-contar, com conversas de mentira e um repositório git de verdade.
# Uso: sh testes/unitarios/testar-usos-contar.sh
set -u
raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
tmp=$(CDPATH='' cd -- "$(mktemp -d)" && pwd -P)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

plugin="$tmp/plugin base"
mkdir -p "$plugin/bin" "$plugin/.claude-plugin" "$plugin/agents" "$plugin/skills/criar-pr" "$plugin/skills/planejar-qa" "$plugin/skills/criar"
cp "$raiz/codigos-fontes/plugins/base/bin/usos-contar" "$plugin/bin/"
echo '{"name":"base"}' >"$plugin/.claude-plugin/plugin.json"
: >"$plugin/agents/revisor.md"
CLAUDE_CONFIG_DIR="$tmp/claude config"
export CLAUDE_CONFIG_DIR
conversas="$CLAUDE_CONFIG_DIR/projects/pasta"

GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@exemplo.invalid GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@exemplo.invalid
export GIT_CONFIG_GLOBAL GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL
repo="$tmp/meu repo"
git init -q -b main "$repo"
versao() { # tag e data (com fuso)
  GIT_AUTHOR_DATE=$2 GIT_COMMITTER_DATE=$2 git -C "$repo" commit -q --allow-empty -m "$1"
  git -C "$repo" tag "$1"
}
dia=$(jq -nr 'now - 172800 | strftime("%Y-%m-%d")') # anteontem: nenhuma hora do caso cai no futuro
versao v1.0.0 "${dia}T01:00:00-0300"
versao v1.1.0 "${dia}T06:00:00+0000"
git -C "$repo" tag v1
git -C "$repo" worktree add -q "$tmp/arvore" -b outra
mkdir -p "$repo/sub" "$tmp/outro" && git init -q "$tmp/outro"

id=0
usos() { # conversa, hora, pasta, ferramenta e nome
  id=$((id + 1))
  mkdir -p "$(dirname "$conversas/$1")"
  case "$1" in */subagents/*) lateral=true ;; *) lateral=false ;; esac
  case "$4" in Skill) chave=skill ;; *) chave=subagent_type ;; esac
  jq -nc --arg t "${dia}T$2.123Z" --arg c "$3" --arg f "$4" --arg k "$chave" --arg n "$5" --arg id "t$id" --argjson l "$lateral" \
    '{type:"assistant",isSidechain:$l,cwd:$c,timestamp:$t,message:{content:[{type:"text",text:"SEGREDO"},{type:"tool_use",id:$id,name:$f,input:{($k):$n,prompt:"SEGREDO"}}]}}' >>"$conversas/$1"
}
digitado() { # conversa, hora, tipo do conteúdo e texto
  jq -nc --arg t "${dia}T$2.000Z" --arg c "$repo" --arg k "$3" --arg x "$4" \
    '{type:"user",isSidechain:false,cwd:$c,timestamp:$t,uuid:($t+$x),message:{content:(if $k == "texto" then $x elif $k == "lista" then [{type:"text",text:$x}] else [{type:"tool_result",content:$x}] end)}}' >>"$conversas/$1"
}
contar() { s=0; (cd "$repo/sub" && sh "$plugin/bin/usos-contar" "$@") >"$tmp/saida" 2>"$tmp/erro" || s=$?; }
de() { sed -n "s/^ *\([0-9]*\)  $1\$/\1/p" "$tmp/saida"; }

# Sem conversa nenhuma
contar
confere "$s" 3 "sem a pasta de conversas: sai com 3"
confere "$(grep -c 'não há conversa deste repositório' "$tmp/erro")$(wc -c <"$tmp/saida" | tr -d ' ')" 10 "e avisa, sem imprimir zeros"

usos a.jsonl 03:59:59 "$repo" Skill base:criar-pr
usos a.jsonl 04:00:01 "$repo" Skill base:criar-pr
usos a.jsonl 05:00:00 "$repo/sub" Skill criar-pr
usos a.jsonl 06:00:01 "$repo" Skill base:criar-pr
usos a.jsonl 07:00:00 "$repo" Agent base:revisor
usos a.jsonl 07:00:01 "$repo" Task base:revisor
usos a.jsonl 07:00:02 "$tmp/arvore" Agent base:revisor
usos a.jsonl 07:00:03 "$repo/.claude/worktrees/apagada/sub" Agent base:revisor
usos a.jsonl 07:00:04 "$tmp/outro" Agent base:revisor
usos a.jsonl 07:00:05 "$tmp/nunca existiu" Agent base:revisor
usos a.jsonl 07:00:06 "$repo" Agent general-purpose
usos a.jsonl 07:00:07 "$repo" Skill outro-plugin:criar-pr
usos a/subagents/b.jsonl 07:00:08 "$repo" Agent base:revisor
# conversa retomada em outro arquivo repete as mesmas chamadas
cp "$conversas/a.jsonl" "$conversas/copia.jsonl"
digitado a.jsonl 08:00:00 texto '<command-message>base:criar</command-message>
<command-name>/base:criar</command-name>'
digitado a.jsonl 08:00:01 lista '<command-name>/base:criar</command-name>'
digitado a.jsonl 08:00:02 texto 'olha: <command-name>/base:criar</command-name>'
digitado a.jsonl 08:00:03 resultado '<command-name>/base:criar</command-name> "name":"Skill"'
printf '{"type":"assistant","cwd":"/x","name":"Skill","mess' >>"$conversas/a.jsonl"

contar
confere "$s" 0 "conta e sai com 0"
confere "$(sed -n 1p "$tmp/saida")" "Período: da v1.1.0 ($dia) até agora" "sem --versao: da última versão, sem a tag principal, até agora"
confere "$(sed -n 2p "$tmp/saida")" "Conversas abertas neste repositório: 2, a mais antiga de $dia" "diz quantas conversas há, sem os subagentes"
confere "$(de criar-pr)" 1 "só a chamada depois da versão; a de outro plugin não entra"
confere "$(de revisor)" 5 "agente: clone, nome antigo da ferramenta, worktree, worktree apagada e subagente; outro repositório não; retomada não conta em dobro"
confere "$(de criar)" 2 "skill digitada como comando conta, e a só citada, não"
confere "$(de planejar-qa)" 0 "quem não foi chamado aparece com zero"
confere "$(grep -c 'general-purpose\|SEGREDO\|outro-plugin' "$tmp/saida" "$tmp/erro" | cut -d: -f2 | paste -sd, -)" "0,0" "nada do conteúdo nem de fora do plugin sai"
confere "$(grep -v '^ *0 ' "$tmp/saida" | sed -n '/^Skills/,/^$/p' | sed -n 2p | tr -s ' ')" " 2 criar" "as mais chamadas vêm primeiro"
confere "$(grep -c 'há mais de' "$tmp/erro")" 0 "período recente: sem o aviso do prazo de limpeza"
echo >>"$conversas/a.jsonl" # fecha a linha cortada
usos a.jsonl 07:00:08 "$tmp/ensaio apagado" Agent general-purpose
contar
confere "$(grep '^  ' "$tmp/erro")" "  $tmp/nunca existiu" "avisa só da pasta que sumiu; a worktree apagada, o outro clone e o agente de fora do plugin, não"
usos a.jsonl 07:00:09 "$tmp/nunca existiu/sub" Agent base:revisor
usos a.jsonl 07:00:10 "$tmp/nunca existiu mais" Agent base:revisor
contar
confere "$(grep -c '^  ' "$tmp/erro"),$(de revisor)" "2,5" "a subpasta da que sumiu não se repete no aviso"
contar --pasta "$tmp/nunca existiu/"
confere "$(de revisor),$(grep '^  ' "$tmp/erro")" "7,  $tmp/nunca existiu mais" "--pasta soma a pasta renomeada e as de dentro dela, e não a de nome parecido"
contar --pasta "$tmp/nunca existiu" --pasta "$tmp/nunca existiu mais"
confere "$(de revisor),$(cat "$tmp/erro")" "8," "--pasta repetida soma as duas, e o aviso some"

contar --versao v1.1.0
confere "$(de criar-pr),$(de revisor)" "2,0" "--versao: só o que está entre as duas versões, com o fuso convertido"
confere "$(sed -n 1p "$tmp/saida")" "Período: da v1.0.0 ($dia) até a v1.1.0" "e diz o período"
contar --versao v1.0.0
confere "$s,$(de criar-pr)" "0,1" "primeira versão: conta desde o começo"
confere "$(sed -n 1p "$tmp/saida")" "Período: do começo do repositório até a v1.0.0" "e diz que é do começo"

confere "$(grep -c 'há mais de' "$tmp/erro")" 0 "repositório recente, sem versão anterior: sem o aviso do prazo"

# Conversa mais velha que o prazo de limpeza do Claude Code
GIT_AUTHOR_DATE=2020-01-01T00:00:00Z GIT_COMMITTER_DATE=2020-01-01T00:00:00Z git -C "$tmp/outro" commit -q --allow-empty -m a
(cd "$tmp/outro" && sh "$plugin/bin/usos-contar") >"$tmp/saida" 2>"$tmp/erro"
confere "$(sed -n 1p "$tmp/saida"),$(grep -c 'há mais de 30 dias' "$tmp/erro"),$(de revisor)" "Período: do começo do repositório até agora,1,1" "sem versão nenhuma e com o primeiro commit antigo: avisa que pode faltar"
git -C "$tmp/outro" tag v0.1.0
(cd "$tmp/outro" && sh "$plugin/bin/usos-contar") >"$tmp/saida" 2>"$tmp/erro"
confere "$(grep -c 'há mais de 30 dias' "$tmp/erro"),$(de revisor)" "1,1" "período mais antigo que o prazo: avisa que pode faltar, e conta o que há"
confere "$(sed -n 2p "$tmp/saida")" "Conversas abertas neste repositório: 0" "conversa aberta em outra pasta: a chamada feita aqui conta mesmo assim"
echo '{"cleanupPeriodDays":99999}' >"$CLAUDE_CONFIG_DIR/settings.json"
(cd "$tmp/outro" && sh "$plugin/bin/usos-contar") >/dev/null 2>"$tmp/erro"
confere "$(grep -c 'há mais de' "$tmp/erro")" 0 "prazo maior nas configurações: sem aviso"

rm -r "$conversas"; mkdir -p "$conversas"
usos c.jsonl 07:00:00 "$tmp/outro" Skill base:criar-pr
contar
confere "$s" 3 "só conversa de outro repositório: sai com 3"
usos d.jsonl 07:00:00 "$repo" Read nada
contar
confere "$s,$(de criar-pr),$(de revisor)" "0,0,0" "conversa sem nenhuma chamada: zeros de verdade"
contar --versao v1.1.0
confere "$s" 3 "conversa que começou depois da versão: sai com 3"

contar --versao v9.9.9
confere "$s$(grep -c 'v9.9.9 não existe neste clone' "$tmp/erro")" 11 "versão que não existe: erro"
confere "$(grep -c 'git fetch --tags --force' "$tmp/erro")" 1 "versão que não existe: sugere buscar as tags com --force"
contar --versao
confere "$s" 1 "--versao sem valor: erro"
contar --pasta relativa
confere "$s" 1 "--pasta sem o caminho completo: erro"
contar --pasta
confere "$s" 1 "--pasta sem valor: erro"
contar --xis
confere "$s" 1 "opção desconhecida: erro"
(cd "$tmp" && sh "$plugin/bin/usos-contar") >/dev/null 2>"$tmp/erro"
confere "$?$(grep -c 'dentro do clone' "$tmp/erro")" 11 "fora de um clone: erro"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
