#!/bin/sh
# Testes do conferir-codigo-de-saida-e-passos.sh, com arquivos de teste de mentira.
# Uso: sh testes/unitarios/testar-conferir-codigo-de-saida-e-passos.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-codigo-de-saida-e-passos.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
rodar() { # linhas do arquivo de mentira; deixa o código em $codigo e o número de avisos em $avisos
  printf '%s\n' "$@" >"$tmp/caso.sh"
  codigo=0; saida=$(sh "$cmd" "$tmp/caso.sh") || codigo=$?
  avisos=$(printf '%s\n' "$saida" | grep -c '^aviso:')
}

# shellcheck disable=SC2016 # o $? e o $(...) são o texto dos arquivos de mentira
for linha in 'cmd; confere $? 0 "x"' 'confere $? 0 "x"' 'cmd; status=$?' 'status=$?' 'if [ $? -eq 0 ]; then :; fi' \
  'confere "$(cmd; echo $?)" 0 "x"' 'cmd || s=$?; confere $? 0 "x"'; do
  rodar 'set -eu' "$linha"
  confere "$codigo $avisos" "1 1" "com set -e, acusa: $linha"
done
for linha in 's=0; cmd || s=$?' 'cmd && s=0 || s=$?' 'cmd || codigo="$?"' 'echo "o \$? se perde"' '# confere $? 0'; do
  rodar 'set -eu' "$linha"
  confere "$codigo $avisos" "0 0" "com set -e, aceita: $linha"
done
rodar '  set -e' 'cmd; s=$?'
confere "$codigo $avisos" "1 1" "set -e recuado também liga a conferência"
rodar 'set -u' 'cmd; confere $? 0 "x"'
confere "$codigo $avisos" "0 0" "sem set -e, aceita o \$? na linha"
rodar 'set -eu' 'set +e' 'cmd; confere $? 0 "x"' 'set -e' 'cmd; s=$?'
confere "$codigo $avisos" "1 1" "set +e desliga a conferência até o set -e seguinte"
case "$saida" in *"caso.sh:5:"*) s=sim ;; *) s=não ;; esac
confere "$s" sim "o aviso diz o arquivo e a linha"

for linha in "sed -n '/^7\\. \\*\\*Nome/,/^## /p' f" "sed -n '/^7\\./,/x/p' f" "grep -q '^7[.] ' f" "sed -n '/^(7|8)\\. /p' f" \
  "for frase in '9. **Nome**, obrigatório'; do :; done" 'grep -qF "12. **Nome**" f' "exige skill '^10\\. ' '^## ' 'x'" \
  "grep -F '^9. **Nome**' f" "awk '/9. **Nome**/' f"; do
  rodar "$linha"
  confere "$codigo $avisos" "1 1" "acusa o passo pelo número: $linha"
done
for linha in "sed -n '/^[0-9]*\\. \\*\\*Nome/,/^[0-9]*\\. /p' f" "sed -n '/^## 4\\. Criar/,/x/p' f" '1. **Só entra o que foi consultado.**' \
  "grep -q '^2\\.36' f" "grep -q '^192\\.168' f" "# o passo '^7\\. ' mudou"; do
  rodar "$linha"
  confere "$codigo $avisos" "0 0" "aceita: $linha"
done

printf 'true\n' >"$tmp/limpo.sh"
printf '%s\n' "grep -q '^7\\. ' f" >"$tmp/a.sh"
cp "$tmp/a.sh" "$tmp/b.sh"
codigo=0; saida=$(sh "$cmd" "$tmp/limpo.sh" "$tmp/a.sh") || codigo=$?
confere "$codigo $(printf '%s\n' "$saida" | grep -c '^aviso:')" "1 1" "o arquivo limpo não encerra a conferência dos seguintes"
codigo=0; saida=$(sh "$cmd" "$tmp/a.sh" "$tmp/limpo.sh" "$tmp/b.sh") || codigo=$?
confere "$codigo $(printf '%s\n' "$saida" | grep -c '^aviso:')" "1 2" "acusa todos os arquivos com defeito, e não só o primeiro"

codigo=0; sh "$cmd" >/dev/null 2>&1 || codigo=$?
confere "$codigo" 2 "sem arquivo, é erro de uso"
codigo=0; sh "$cmd" "$tmp/nao-existe.sh" >/dev/null 2>&1 || codigo=$?
confere "$codigo" 2 "arquivo que não existe é erro"
mkdir "$tmp/falsos"; printf '#!/bin/sh\nexit 3\n' >"$tmp/falsos/awk"; chmod +x "$tmp/falsos/awk"
printf 'true\n' >"$tmp/caso.sh"
codigo=0; PATH="$tmp/falsos:$PATH" sh "$cmd" "$tmp/caso.sh" >/dev/null 2>&1 || codigo=$?
confere "$codigo" 2 "falha do awk não vira aprovação"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
