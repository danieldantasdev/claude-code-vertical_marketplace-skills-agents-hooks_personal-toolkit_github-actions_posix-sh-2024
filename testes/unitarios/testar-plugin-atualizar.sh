#!/bin/sh
# Testes do comando plugin-atualizar, com um claude simulado no PATH (com modo de falha) e o jq de verdade.
# Uso: sh testes/unitarios/testar-plugin-atualizar.sh
set -u

raiz_repo=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz_repo/codigos-fontes/plugins/base/bin/plugin-atualizar"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# claude simulado: grava "pasta|argumentos" em chamadas. Falha com saída 1 quando a pasta ou os
# argumentos contêm CLAUDE_FALHA_EM; ele não mexe no installed_plugins.json (o teste o prepara).
mkdir "$tmp/bin"
cat >"$tmp/bin/claude" <<'CLAUDE'
#!/bin/sh
printf '%s|%s\n' "$(pwd)" "$*" >>"$CHAMADAS"
if [ -n "${CLAUDE_FALHA_EM:-}" ]; then
  case "$(pwd)|$*" in *"$CLAUDE_FALHA_EM"*) exit 1 ;; esac
fi
# Como o claude de verdade, o install grava o registro da pasta atual (quando INSTALA_EM diz o arquivo)
if [ -n "${INSTALA_EM:-}" ]; then
  case "$*" in
    "plugin install "*)
      novo=$(jq --arg p "$3" --arg d "$(pwd -P)" --arg s "$5" --arg v "${VERSAO_INSTALADA:-2.18.0}" \
        '.plugins[$p] += [{scope: $s, projectPath: $d, version: $v}]' "$INSTALA_EM") &&
        printf '%s\n' "$novo" >"$INSTALA_EM" ;;
  esac
fi
exit 0
CLAUDE
chmod +x "$tmp/bin/claude"
PATH="$tmp/bin:$PATH"
export PATH
CHAMADAS="$tmp/chamadas"
export CHAMADAS

# Repositório do plugin: tem codigos-fontes/plugins/base/.claude-plugin/plugin.json com o nome e a versão
central="$tmp/central"
mkdir -p "$central/codigos-fontes/plugins/base/.claude-plugin"
printf '%s\n' '{"name":"base","version":"2.18.0"}' >"$central/codigos-fontes/plugins/base/.claude-plugin/plugin.json"
outro="$tmp/outro"
mkdir -p "$outro"

livro="$tmp/livro um"
mkdir -p "$livro"
sumiu="$tmp/worktree-apagado"

instalados="$tmp/installed_plugins.json"
cat >"$instalados" <<JSON
{"version":2,"plugins":{
 "base@danieldantasdev":[
  {"scope":"user","version":"2.18.0"},
  {"scope":"project","projectPath":"$livro","version":"2.18.0"},
  {"scope":"project","projectPath":"$sumiu","version":"2.16.0"}],
 "outro@danieldantasdev":[{"scope":"user","version":"1.0.0"}]}}
JSON

roda() { : >"$CHAMADAS"; sh "$cmd" --raiz "$1" --instalados "$instalados" 2>&1; }

# Caminho feliz: atualiza o marketplace, o escopo de usuário e o projeto que existe; pula o que sumiu
saida=$(roda "$central")
confere "$?" 0 "sai com 0 quando tudo atualiza"
confere "$(cat "$CHAMADAS")" "$(pwd)|plugin marketplace update danieldantasdev
$(pwd)|plugin update base@danieldantasdev --scope user
$livro|plugin update base@danieldantasdev --scope project" "atualiza o marketplace, o usuário e só o projeto que existe, na pasta dele (caminho com espaço)"
confere "$(printf '%s\n' "$saida" | grep -c "worktree-apagado.*não existe mais")" 1 "avisa do projeto que não existe mais, sem reinstalar nele"
confere "$(printf '%s\n' "$saida" | tail -1)" "Reinicie as sessões abertas do Claude Code para aplicar a versão nova." "termina avisando que as sessões abertas precisam reiniciar"

# Fora do repositório do plugin não mexe em nada
saida=$(roda "$outro")
confere "$?" 0 "fora do repositório do plugin, sai com 0"
confere "$(wc -c <"$CHAMADAS" | tr -d ' ')" 0 "fora do repositório do plugin, não chama o claude"
confere "$(printf '%s\n' "$saida" | head -1)" "aviso: $outro não é o repositório do plugin base; nada a atualizar" "fora do repositório do plugin, avisa em português"

# Plugin que não está instalado: nada a fazer
printf '%s\n' '{"version":2,"plugins":{"outro@danieldantasdev":[{"scope":"user","version":"1.0.0"}]}}' >"$tmp/vazio.json"
: >"$CHAMADAS"
saida=$(sh "$cmd" --raiz "$central" --instalados "$tmp/vazio.json" 2>&1)
confere "$?" 0 "plugin não instalado: sai com 0"
confere "$(wc -c <"$CHAMADAS" | tr -d ' ')" 0 "plugin não instalado: não chama o claude"

# Falha do marketplace: sai com 1 e não segue para os escopos
saida=$(CLAUDE_FALHA_EM="marketplace update" roda "$central")
confere "$?" 1 "falha ao atualizar o marketplace: sai com 1"
confere "$(grep -c 'plugin update' "$CHAMADAS")" 0 "falha ao atualizar o marketplace: não atualiza os escopos"
confere "$(printf '%s\n' "$saida" | grep -c '^erro: não consegui atualizar o marketplace danieldantasdev')" 1 "falha ao atualizar o marketplace: mensagem em português"

# Falha de um escopo: os outros continuam e o comando sai com 1
saida=$(CLAUDE_FALHA_EM="--scope user" roda "$central")
confere "$?" 1 "falha em um escopo: sai com 1"
confere "$(grep -c 'plugin update' "$CHAMADAS")" 2 "falha em um escopo: tenta os outros mesmo assim"
confere "$(printf '%s\n' "$saida" | grep -c '^erro: não consegui atualizar o escopo user')" 1 "falha em um escopo: diz qual foi"
confere "$(printf '%s\n' "$saida" | grep -c '^Reinicie')" 0 "falha em um escopo: não manda reiniciar como se tivesse dado certo"
confere "$(printf '%s\n' "$saida" | tail -1)" "erro: 1 problema(s) ao atualizar o plugin base@danieldantasdev; corrija e rode de novo" "falha em um escopo: termina dizendo para corrigir e rodar de novo"

# Versão que não chegou: o release ainda não existia quando o comando rodou
cat >"$tmp/velho.json" <<JSON
{"version":2,"plugins":{"base@danieldantasdev":[{"scope":"user","version":"2.17.0"},{"scope":"project","projectPath":"$livro","version":"2.18.0"}]}}
JSON
: >"$CHAMADAS"
saida=$(sh "$cmd" --raiz "$central" --instalados "$tmp/velho.json" 2>&1)
confere "$?" 1 "versão instalada diferente da esperada: sai com 1"
confere "$(printf '%s\n' "$saida" | grep -c '^erro: o escopo user ficou na versão 2.17.0, e o plugin.json tem 2.18.0')" 1 "versão diferente: diz a versão que ficou e a esperada"
confere "$(printf '%s\n' "$saida" | grep -c 'ficou na versão')" 1 "versão diferente: acusa só o escopo que ficou velho"

# O projeto que sumiu não conta como versão velha (ele já fica de fora das atualizações)
confere "$(sh "$cmd" --raiz "$central" --instalados "$instalados" 2>&1 | grep -c 'ficou na versão')" 0 "projeto que sumiu não é acusado de versão velha"

# Ferramentas que faltam: falha aberto, avisa e não bloqueia
sem_claude=$(mktemp -d)
for f in sh cat jq; do ln -s "$(command -v "$f")" "$sem_claude/$f" 2>/dev/null; done
aviso=$(PATH="$sem_claude" "$sem_claude/sh" "$cmd" --raiz "$central" --instalados "$instalados" 2>&1)
confere "$?" 0 "sem o claude, sai com 0"
confere "$aviso" "aviso: claude não encontrado; atualização do plugin pulada" "sem o claude, avisa em português"
rm -rf "$sem_claude"
sem_jq=$(mktemp -d)
for f in sh cat; do ln -s "$(command -v "$f")" "$sem_jq/$f" 2>/dev/null; done
ln -s "$tmp/bin/claude" "$sem_jq/claude"
aviso=$(PATH="$sem_jq" "$sem_jq/sh" "$cmd" --raiz "$central" --instalados "$instalados" 2>&1)
confere "$?" 0 "sem o jq, sai com 0"
confere "$aviso" "aviso: jq não encontrado; atualização do plugin pulada" "sem o jq, avisa em português"
rm -rf "$sem_jq"

# jq que falha a partir da chamada N: cada leitura tem de dar saída 2 com mensagem, nunca lista vazia com saída 0
jq_real=$(command -v jq)
mkdir "$tmp/jq-falso"
cat >"$tmp/jq-falso/jq" <<JQ
#!/bin/sh
n=\$(cat "$tmp/jq-chamadas" 2>/dev/null || echo 0)
n=\$((n + 1))
echo "\$n" >"$tmp/jq-chamadas"
if [ -n "\${JQ_FALHA_A_PARTIR_DE:-}" ] && [ "\$n" -ge "\$JQ_FALHA_A_PARTIR_DE" ]; then exit 3; fi
exec "$jq_real" "\$@"
JQ
chmod +x "$tmp/jq-falso/jq"
rm -f "$tmp/jq-chamadas"
PATH="$tmp/jq-falso:$PATH" roda "$central" >/dev/null
total_jq=$(cat "$tmp/jq-chamadas")
confere "$([ "$total_jq" -ge 6 ] && echo sim)" sim "o jq simulado conta as chamadas do caminho feliz ($total_jq)"
n=1
while [ "$n" -le "$total_jq" ]; do
  : >"$CHAMADAS"
  saida=$(JQ_FALHA_A_PARTIR_DE=$n PATH="$tmp/jq-falso:$PATH" sh "$cmd" --raiz "$central" --instalados "$instalados" 2>&1 >/dev/null)
  codigo=$?
  confere "$codigo" 2 "jq que falha a partir da chamada $n: sai com 2"
  confere "$(printf '%s\n' "$saida" | grep -c '^erro: não consegui')" 1 "jq que falha a partir da chamada $n: diz o que não leu"
  n=$((n + 1))
done

# Arquivo de plugins instalados ilegível ou ausente
printf '%s\n' 'isto não é json' >"$tmp/quebrado.json"
sh "$cmd" --raiz "$central" --instalados "$tmp/quebrado.json" >/dev/null 2>&1
confere "$?" 2 "installed_plugins.json que não é JSON: sai com 2"
saida=$(sh "$cmd" --raiz "$central" --instalados "$tmp/nao-existe.json" 2>&1)
confere "$?" 0 "sem installed_plugins.json: sai com 0"
confere "$saida" "aviso: $tmp/nao-existe.json não existe; nada a atualizar" "sem installed_plugins.json: avisa em português"

# Valores vazios ou inesperados
sem_versao="$tmp/sem-versao"
mkdir -p "$sem_versao/codigos-fontes/plugins/base/.claude-plugin"
printf '%s\n' '{"name":"base"}' >"$sem_versao/codigos-fontes/plugins/base/.claude-plugin/plugin.json"
: >"$CHAMADAS"
sh "$cmd" --raiz "$sem_versao" --instalados "$instalados" >/dev/null 2>&1
confere "$?" 2 "plugin.json sem versão: sai com 2"
confere "$(wc -c <"$CHAMADAS" | tr -d ' ')" 0 "plugin.json sem versão: não atualiza nada"
for opcao in --raiz --instalados --plugin; do
  sh "$cmd" "$opcao" "" >/dev/null 2>&1
  confere "$?" 2 "recusa $opcao com valor vazio"
done
cat >"$tmp/sem-versao.json" <<JSON
{"version":2,"plugins":{"base@danieldantasdev":[{"scope":"user"}]}}
JSON
saida=$(sh "$cmd" --raiz "$central" --instalados "$tmp/sem-versao.json" 2>&1)
confere "$?" 1 "instalação sem versão no installed_plugins.json: sai com 1"
confere "$(printf '%s\n' "$saida" | grep -c '^erro: o escopo user ficou na versão , e o plugin.json tem 2.18.0')" 1 "instalação sem versão: diz que a versão veio vazia"
cat >"$tmp/escopos.json" <<JSON
{"version":2,"plugins":{"base@danieldantasdev":[{"scope":"local","projectPath":"$livro","version":"2.18.0"},{"scope":"managed","version":"2.18.0"}]}}
JSON
saida=$(roda "$central" >/dev/null; sh "$cmd" --raiz "$central" --instalados "$tmp/escopos.json" 2>&1)
confere "$(cat "$CHAMADAS" | grep -c "^$livro|plugin update base@danieldantasdev --scope local$")" 1 "escopo local: atualiza na pasta do projeto, com --scope local"
confere "$(printf '%s\n' "$saida" | grep -c '^pulado: escopo managed não é atualizado')" 1 "escopo gerenciado: pula e diz por quê"
confere "$(grep -c 'managed' "$CHAMADAS")" 0 "escopo gerenciado: não chama o claude"

# Caminho de projeto com tab, aspas e barra invertida: a pasta é achada e atualizada, e não "some"
estranho=$(printf '%s/a\tb'"'"'c"d\\e' "$tmp")
mkdir -p "$estranho"
jq -n --arg p "$estranho" '{version:2,plugins:{"base@danieldantasdev":[{scope:"project",projectPath:$p,version:"2.18.0"}]}}' >"$tmp/estranho.json"
saida=$(sh "$cmd" --raiz "$central" --instalados "$tmp/estranho.json" 2>&1)
confere "$?" 0 "caminho com tab, aspas e barra invertida: sai com 0"
confere "$(grep -cF "$estranho|plugin update base@danieldantasdev --scope project" "$CHAMADAS")" 1 "caminho com tab, aspas e barra invertida: atualiza na pasta certa"
confere "$(printf '%s\n' "$saida" | grep -c 'não existe mais')" 0 "caminho com tab, aspas e barra invertida: não vira \"não existe mais\""

# git que falha, sem --raiz: não é o repositório do plugin, avisa e não mexe em nada
mkdir "$tmp/git-falso"
printf '#!/bin/sh\nexit 1\n' >"$tmp/git-falso/git"
chmod +x "$tmp/git-falso/git"
: >"$CHAMADAS"
saida=$(PATH="$tmp/git-falso:$PATH" sh "$cmd" --instalados "$instalados" 2>&1)
confere "$?" 0 "git que falha: sai com 0"
confere "$(wc -c <"$CHAMADAS" | tr -d ' ')" 0 "git que falha: não chama o claude"
confere "$(printf '%s\n' "$saida" | head -1)" "aviso: esta pasta não é o repositório do plugin base; nada a atualizar" "git que falha: avisa em português"

# Pasta renomeada, com um atalho no nome antigo (o claude segue o atalho até a pasta verdadeira)
base_real=$(CDPATH='' cd -- "$tmp" && pwd -P)
mkdir "$base_real/novo um" "$base_real/novo dois"
ln -s "novo um" "$base_real/antigo um"
ln -s "novo dois" "$base_real/antigo dois"
atalhos="$tmp/atalhos.json"
grava_atalhos() {
  jq -n --arg a "$base_real/antigo um" --arg b "$base_real/antigo dois" --arg n "$base_real/novo um" \
    '{version:2,plugins:{"base@danieldantasdev":[
      {scope:"project",projectPath:$a,version:"2.17.0"},
      {scope:"project",projectPath:$n,version:"2.18.0"},
      {scope:"project",projectPath:$b,version:"2.17.0"}]}}' >"$atalhos"
}
grava_atalhos
: >"$CHAMADAS"
saida=$(INSTALA_EM="$atalhos" sh "$cmd" --raiz "$central" --instalados "$atalhos" 2>&1)
confere "$?" 0 "atalho: sai com 0 com o registro antigo para trás"
confere "$(grep -c 'antigo' "$CHAMADAS")" 0 "atalho: não roda o claude pelo atalho"
confere "$(grep -c "^$base_real/novo um|plugin update base@danieldantasdev --scope project$" "$CHAMADAS")" 1 "atalho com registro na pasta verdadeira: atualiza só o dela"
confere "$(grep -c "^$base_real/novo um|plugin install" "$CHAMADAS")" 0 "atalho com registro na pasta verdadeira: não reinstala"
confere "$(grep -c "^$base_real/novo dois|plugin install base@danieldantasdev --scope project$" "$CHAMADAS")" 1 "atalho sem registro na pasta verdadeira: instala nela"
confere "$(printf '%s\n' "$saida" | grep -c 'antigo um é um atalho para .*novo um, que tem registro próprio')" 1 "atalho: diz qual registro ficou para trás"
confere "$(printf '%s\n' "$saida" | grep -c 'pasta verdadeira do atalho .*antigo dois')" 1 "atalho instalado: diz de que atalho veio"

grava_atalhos
saida=$(VERSAO_INSTALADA=2.17.0 INSTALA_EM="$atalhos" sh "$cmd" --raiz "$central" --instalados "$atalhos" 2>&1)
confere "$?" 1 "atalho: versão que não chegou na pasta verdadeira sai com 1"
confere "$(printf '%s\n' "$saida" | grep -c 'novo dois ficou na versão 2.17.0, e o plugin.json tem 2.18.0')" 1 "atalho: diz a pasta que ficou velha"

grava_atalhos
saida=$(CLAUDE_FALHA_EM="plugin install" sh "$cmd" --raiz "$central" --instalados "$atalhos" 2>&1)
confere "$?" 1 "atalho: instalação que falha sai com 1"
confere "$(printf '%s\n' "$saida" | grep -c '^erro: não consegui instalar o escopo project em .*novo dois')" 1 "atalho: diz onde não instalou"

# Uso
sh "$cmd" --outra >/dev/null 2>&1
confere "$?" 2 "recusa opção desconhecida"
sh "$cmd" --plugin >/dev/null 2>&1
confere "$?" 2 "recusa opção sem valor"
sh "$cmd" --plugin base --raiz "$central" --instalados "$instalados" >/dev/null 2>&1
confere "$?" 2 "recusa --plugin sem o marketplace (nome@marketplace)"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
