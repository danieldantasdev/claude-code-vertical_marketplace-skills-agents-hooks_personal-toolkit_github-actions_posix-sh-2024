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
confere "$(grep -c '| sha256sum -c -' "$dockerfile")" 1 "a imagem do loop confere a soma"
confere "$(grep -cE '^ +(x86_64|aarch64)\) soma=[0-9a-f]{64} ;;' "$dockerfile")" 2 "a imagem do loop tem a soma das duas arquiteturas"

# O CI baixa as versões do script e confere a soma de cada arquivo
ci="$raiz/.github/workflows/ci.yml"
confere "$(grep -c "sed -n 's/^versao_fixada=//p' codigos-fontes/workflows/rodar-linters.sh" "$ci")" 1 "o CI lê daqui a versão do shellcheck"
confere "$(grep -c "sed -n 's/^versao_fixada_actionlint=//p' codigos-fontes/workflows/rodar-linters.sh" "$ci")" 1 "o CI lê daqui a versão do actionlint"
confere "$(grep -cE '^ +SOMA: [0-9a-f]{64}$' "$ci")" 2 "o CI tem a soma dos dois verificadores"
confere "$(grep -c '| sha256sum -c -$' "$ci")" 2 "o CI confere a soma dos dois"

saida=$(PATH="$sem" sh "$cmd" shellcheck 2>&1); estado=$?
confere "$estado" 2 "sem o shellcheck, falha"
confere "$saida" "erro: shellcheck não encontrado (instale com: brew install shellcheck)" "mensagem em português sem o shellcheck"
saida=$(PATH="$sem" sh "$cmd" shellcheck --opcional 2>&1); estado=$?
confere "$estado" 0 "sem o shellcheck e com --opcional, passa"
confere "$saida" "aviso: shellcheck não encontrado; conferência pulada (instale com: brew install shellcheck)" "avisa que pulou"
PATH="$sem" sh "$cmd" actionlint --opcional >/dev/null 2>&1; confere "$?" 0 "sem o actionlint e com --opcional, passa"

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
