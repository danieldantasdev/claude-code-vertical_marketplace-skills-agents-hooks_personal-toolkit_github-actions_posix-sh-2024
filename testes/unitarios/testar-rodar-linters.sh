#!/bin/sh
# Testes do rodar-linters.sh, com um shellcheck e um actionlint simulados no PATH.
# Uso: sh testes/unitarios/testar-rodar-linters.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/rodar-linters.sh"
falso=$(mktemp -d)
sem=$(mktemp -d)
trap 'rm -rf "$falso" "$sem"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# Ferramentas simuladas: registram os argumentos e saem com o código de $falso/saida
for f in shellcheck actionlint; do
  cat >"$falso/$f" <<'FIM'
#!/bin/sh
if [ "$*" = --version ]; then
  versao=$(cat "$(dirname "$0")/versao" 2>/dev/null)
  [ -n "$versao" ] || { echo 'erro interno' >&2; exit 1; }
  printf 'ShellCheck - shell script analysis tool\nversion: %s\nlicense: GNU General Public License, version 3\nwebsite: https://www.shellcheck.net\n' "$versao"
  exit 0
fi
if [ "$*" = -version ]; then
  versao=$(cat "$(dirname "$0")/versao-actionlint" 2>/dev/null)
  [ -n "$versao" ] || { echo 'erro interno' >&2; exit 1; }
  printf '%s\ninstalled by downloading from release page\nbuilt with go1.26.1 compiler for linux/amd64\n' "$versao"
  exit 0
fi
printf '%s\n' "$*" >>"$(dirname "$0")/args-$(basename "$0")"
exit "$(cat "$(dirname "$0")/saida" 2>/dev/null || echo 0)"
FIM
  chmod +x "$falso/$f"
done
# PATH sem as ferramentas, só com o que o script precisa
for f in sh find xargs cat dirname basename git sort grep sed printf env; do
  p=$(command -v "$f") && ln -s "$p" "$sem/$f" 2>/dev/null
done
cd "$raiz" || exit 1
fixada=$(sed -n 's/^versao_fixada=//p' "$cmd")
echo "$fixada" >"$falso/versao"
fixada_al=$(sed -n 's/^versao_fixada_actionlint=//p' "$cmd")
echo "$fixada_al" >"$falso/versao-actionlint"

echo 0 >"$falso/saida"
PATH="$falso:$PATH" sh "$cmd" shellcheck >/dev/null 2>&1; confere "$?" 0 "shellcheck limpo passa"
confere "$(grep -c -- '--shell=sh' "$falso/args-shellcheck")" 1 "roda o shellcheck em POSIX sh, como o CI"
confere "$(grep -c 'testes/unitarios/testar-rodar-linters.sh' "$falso/args-shellcheck")" 1 "confere os .sh do repositório"
confere "$(grep -c 'plugins/base/bin/changelog-versao' "$falso/args-shellcheck")" 1 "confere os comandos do bin/"

saida=$(PATH="$falso:$PATH" sh "$cmd" shellcheck 2>"$falso/erro")
confere "$saida" "shellcheck $fixada" "mostra a versão do shellcheck"
confere "$(cat "$falso/erro")" "" "com a versão do CI, não avisa"

echo 0.0.1 >"$falso/versao"
saida=$(PATH="$falso:$PATH" sh "$cmd" shellcheck 2>"$falso/erro"); estado=$?
confere "$estado" 0 "com outra versão, passa"
confere "$saida" "shellcheck 0.0.1" "mostra a versão diferente"
confere "$(cat "$falso/erro")" "aviso: o CI usa o shellcheck $fixada, e o daqui é 0.0.1; o resultado pode ser diferente" "com outra versão, avisa"

: >"$falso/versao"
saida=$(PATH="$falso:$PATH" sh "$cmd" shellcheck 2>"$falso/erro")
confere "$saida" "shellcheck de versão desconhecida" "sem ler a versão, diz isso"
confere "$(cat "$falso/erro")" "aviso: o CI usa o shellcheck $fixada, e o daqui é desconhecido; o resultado pode ser diferente" "sem ler a versão, avisa"
echo "$fixada" >"$falso/versao"

echo 1 >"$falso/saida"
PATH="$falso:$PATH" sh "$cmd" shellcheck >/dev/null 2>&1; confere "$?" 1 "aviso do shellcheck falha"

echo 0 >"$falso/saida"
PATH="$falso:$PATH" sh "$cmd" actionlint >/dev/null 2>&1; confere "$?" 0 "actionlint limpo passa"
confere "$(grep -c '.github/workflows/changelog.yml' "$falso/args-actionlint")" 1 "confere os workflows do repositório"
echo 1 >"$falso/saida"
PATH="$falso:$PATH" sh "$cmd" actionlint >/dev/null 2>&1; confere "$?" 1 "erro do actionlint falha"

echo 0 >"$falso/saida"
saida=$(PATH="$falso:$PATH" sh "$cmd" actionlint 2>"$falso/erro")
confere "$saida" "actionlint $fixada_al" "mostra a versão do actionlint"
confere "$(cat "$falso/erro")" "" "com o actionlint do CI, não avisa"
echo "v$fixada_al" >"$falso/versao-actionlint"
saida=$(PATH="$falso:$PATH" sh "$cmd" actionlint 2>"$falso/erro")
confere "$saida" "actionlint $fixada_al" "o v do go install não conta como outra versão"
confere "$(cat "$falso/erro")" "" "com o v na frente, não avisa"
echo 0.0.1 >"$falso/versao-actionlint"
saida=$(PATH="$falso:$PATH" sh "$cmd" actionlint 2>"$falso/erro"); estado=$?
confere "$estado" 0 "com outro actionlint, passa"
confere "$(cat "$falso/erro")" "aviso: o CI usa o actionlint $fixada_al, e o daqui é 0.0.1; o resultado pode ser diferente" "com outro actionlint, avisa"
: >"$falso/versao-actionlint"
saida=$(PATH="$falso:$PATH" sh "$cmd" actionlint 2>"$falso/erro")
confere "$saida" "actionlint de versão desconhecida" "sem ler a versão do actionlint, diz isso"
confere "$(cat "$falso/erro")" "aviso: o CI usa o actionlint $fixada_al, e o daqui é desconhecido; o resultado pode ser diferente" "sem ler a versão do actionlint, avisa"
echo "$fixada_al" >"$falso/versao-actionlint"

# A imagem do loop não enxerga o rodar-linters.sh, e a versão dela tem de ser a mesma
dockerfile="$raiz/codigos-fontes/plugins/base/loop/Dockerfile"
confere "$(sed -n 's/^ARG SHELLCHECK_VERSAO=//p' "$dockerfile")" "$fixada" "a imagem do loop usa o shellcheck do CI"
# Os passos do CI, um de cada vez: o de cada verificador lê a versão daqui e confere a soma
passo() { awk -v nome="      - name: $1" '$0 == nome { dentro = 1; print; next } /^      - / { dentro = 0 } dentro' "$raiz/.github/workflows/ci.yml"; }
sc=$(passo "Instalar o ShellCheck na versão fixada")
al=$(passo "Validar workflows (actionlint)")
confere "$(printf '%s\n' "$sc" | grep -c "sed -n 's/^versao_fixada=//p' codigos-fontes/workflows/rodar-linters.sh")" 1 "o CI lê daqui a versão do shellcheck"
confere "$(printf '%s\n' "$al" | grep -c "sed -n 's/^versao_fixada_actionlint=//p' codigos-fontes/workflows/rodar-linters.sh")" 1 "o CI lê daqui a versão do actionlint"
for p in "$sc" "$al"; do
  confere "$(printf '%s\n' "$p" | grep -cE '^ +SOMA: [0-9a-f]{64}$')" 1 "o passo do CI tem a soma"
  confere "$(printf '%s\n' "$p" | grep -c '| sha256sum -c -$')" 1 "o passo do CI confere a soma"
done
# shellcheck disable=SC2016 # o texto procurado é o comando do CI, com a variável literal
confere "$(printf '%s\n' "$al" | grep -c '^          "$RUNNER_TEMP/actionlint" -color ')" 1 "o CI roda o actionlint que baixou e conferiu"

# O RUN do ShellCheck da imagem, executado com uname, curl, sha256sum, tar e rm simulados
imagem="$falso/imagem"
mkdir "$imagem"
cat >"$imagem/uname" <<'FIM'
#!/bin/sh
cat "$(dirname "$0")/arquitetura"
FIM
cat >"$imagem/curl" <<'FIM'
#!/bin/sh
printf '%s\n' "$*" >>"$(dirname "$0")/curl.args"
FIM
cat >"$imagem/sha256sum" <<'FIM'
#!/bin/sh
cat >"$(dirname "$0")/soma.lida"
exit "$(cat "$(dirname "$0")/soma.saida")"
FIM
cat >"$imagem/tar" <<'FIM'
#!/bin/sh
printf '%s\n' "$*" >>"$(dirname "$0")/tar.args"
FIM
printf '#!/bin/sh\n:\n' >"$imagem/rm"
chmod +x "$imagem/uname" "$imagem/curl" "$imagem/sha256sum" "$imagem/tar" "$imagem/rm"
bloco=$(awk '/^ARG SHELLCHECK_VERSAO=/ { achou = 1; next } achou && /^RUN / { dentro = 1; sub(/^RUN /, "") } dentro { print; if ($0 !~ /\\$/) exit }' "$dockerfile")
# instalar ARQUITETURA [SAIDA_DO_SHA256SUM]
instalar() {
  rm -f "$imagem/curl.args" "$imagem/tar.args" "$imagem/soma.lida"
  printf '%s\n' "$1" >"$imagem/arquitetura"
  printf '%s\n' "${2:-0}" >"$imagem/soma.saida"
  saida=$(SHELLCHECK_VERSAO=9.9.9 PATH="$imagem:$PATH" sh -c "$bloco" 2>&1); estado=$?
}
url=https://github.com/koalaman/shellcheck/releases/download/v9.9.9/shellcheck-v9.9.9.linux
soma_ci=$(printf '%s\n' "$sc" | sed -n 's/^ *SOMA: //p')

instalar x86_64
confere "$estado" 0 "a imagem instala em x86_64"
confere "$(grep -c "$url.x86_64.tar.xz" "$imagem/curl.args")" 1 "baixa a versão pedida para x86_64"
confere "$(cat "$imagem/soma.lida")" "$soma_ci  /tmp/shellcheck.tar.xz" "a soma do x86_64 é a que o CI prova"
confere "$(grep -c 'shellcheck-v9.9.9/shellcheck' "$imagem/tar.args")" 1 "extrai o shellcheck"
instalar aarch64
confere "$estado" 0 "a imagem instala em aarch64"
confere "$(grep -c "$url.aarch64.tar.xz" "$imagem/curl.args")" 1 "baixa a versão pedida para aarch64"
confere "$(grep -cE '^[0-9a-f]{64}  /tmp/shellcheck.tar.xz$' "$imagem/soma.lida")" 1 "confere uma soma em aarch64"
confere "$(grep -c "$soma_ci" "$imagem/soma.lida")" 0 "a soma do aarch64 não é a do x86_64"
instalar aarch64 1
confere "$estado" 1 "soma errada interrompe a construção"
confere "$([ -f "$imagem/tar.args" ] && echo extraiu || echo não)" não "soma errada não instala"
instalar riscv64
confere "$estado" 1 "arquitetura sem soma interrompe a construção"
confere "$saida" "erro: sem soma do ShellCheck para a arquitetura riscv64" "diz qual arquitetura falta"
confere "$([ -f "$imagem/curl.args" ] && echo baixou || echo não)" não "sem soma, não baixa"

# A regra 13 da arquitetura roda o script com a saída descartada, e o aviso de versão tem de passar
regra13=$(sed -n '/^# 13\./,/^# 14\./p' testes/arquiteturas/testar-estrutura.sh)
rodar_regra13() {
  PATH="$falso:$PATH" sh -c 'ok() { printf "ok    %s\n" "$1"; }; falha() { printf "FALHA %s\n" "$1"; }
eval "$1"' sh "$regra13" 2>&1
}
echo 0 >"$falso/saida"
echo 0.0.1 >"$falso/versao"
confere "$(rodar_regra13 | grep -c "^aviso: o CI usa o shellcheck $fixada, e o daqui é 0.0.1")" 1 "a arquitetura mostra o aviso de versão"
confere "$(rodar_regra13 | grep -c '^ok    shellcheck limpo$')" 1 "com o aviso, a arquitetura passa"
echo "$fixada" >"$falso/versao"
confere "$(rodar_regra13 | grep -c '^aviso:')" 0 "com a versão do CI, a arquitetura não avisa"
echo 0.0.1 >"$falso/versao-actionlint"
confere "$(rodar_regra13 | grep -c "^aviso: o CI usa o actionlint $fixada_al, e o daqui é 0.0.1")" 1 "a arquitetura mostra o aviso do actionlint"
echo "$fixada_al" >"$falso/versao-actionlint"

sh "$cmd" outro >/dev/null 2>&1; confere "$?" 2 "recusa ferramenta desconhecida"
sh "$cmd" >/dev/null 2>&1; confere "$?" 2 "exige o nome da ferramenta"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
