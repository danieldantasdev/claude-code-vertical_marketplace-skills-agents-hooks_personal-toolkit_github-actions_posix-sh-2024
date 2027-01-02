#!/bin/sh
# Testa o comando mudancas-tentar em repositórios de exemplo, com scripts e testes pequenos.
# shellcheck disable=SC2016 # os textos entre aspas simples são trechos de script, para gravar e comparar
set -eu
export LC_ALL=C # o arquivo de exemplo com byte que não é UTF-8 é lido pelo awk daqui

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/mudancas-tentar"
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado "%s", obtido "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
tem() { if grep -qF -- "$1" "$dir/saida"; then s=sim; else s=não; fi; confere "$s" sim "$2"; }
nao_tem() { if grep -qF -- "$1" "$dir/saida"; then s=sim; else s=não; fi; confere "$s" não "$2"; }
g() { git -C "$repo" -c user.name=Teste -c user.email=teste@example.com "$@"; }
gravar() { g add -A; g commit -q -m "$1"; }
# o mktemp do macOS não segue o TMPDIR: este põe tudo numa pasta que o teste pode olhar
mkdir "$dir/temporarios" "$dir/bin"
printf '#!/bin/sh\nexec /usr/bin/mktemp -d "%s/temporarios/XXXXXX"\n' "$dir" >"$dir/bin/mktemp"
chmod +x "$dir/bin/mktemp"
# roda o comando no repositório: a saída fica em $dir/saida, a de erro em $dir/erro e o código em $codigo
roda() { codigo=0; (cd "$repo" && PATH="$dir/bin:$PATH" sh "$cmd" "$@" >"$dir/saida" 2>"$dir/erro") || codigo=$?; }
secao() { awk -v titulo="$1" '/^[^ ]/ { d = index($0, titulo) == 1; next } d' "$dir/saida"; }
condicoes() { secao "Linhas sem mudança tentada" | sed 's/^  //; s/: .*//' | tr '\n' ' '; }
outras() { secao "Outras linhas sem mudança tentada" | sed 's/^  //; s/: .*//' | tr '\n' ' '; }
comecar_lista() { lista="$dir/$1.txt"; : >"$lista"; arquivo=codigos-fontes/soma.sh; teste='sh testes/testar.sh'; }
mudanca() { printf 'arquivo: %s\nteste: %s\n--- original\n%s\n--- estragado\n%s\n--- fim\n' "$arquivo" "$teste" "$1" "$2" >>"$lista"; }

# O script soma dois números; o teste cobre a soma e o erro da letra, e não o do argumento que falta
repo="$dir/repo com espaço"
mkdir -p "$repo/codigos-fontes" "$repo/testes"
g init -q -b main
printf '#!/bin/sh\necho antiga\n[ -z "" ] || exit 9\n' >"$repo/codigos-fontes/antigo.sh"
printf '# Título\n\nO motivo vai no commit, salvo na correção de escrita.\n' >"$repo/regra.md"
printf 'ignorado\n' >"$repo/.gitignore"
gravar inicio
g switch -q -c mudanca
cat >"$repo/codigos-fontes/soma.sh" <<'FIM'
#!/bin/sh
# Soma dois números || exit 1

[ $# -eq 2 ] || exit 1
case $1$2 in
  *[!0-9]*) echo "só números" >&2; exit 1 ;;
esac
if true; then
  resultado=$(($1 + $2))
fi
echo "$resultado"
FIM
chmod +x "$repo/codigos-fontes/soma.sh"
cat >"$repo/testes/testar.sh" <<'FIM'
#!/bin/sh
[ "$(sh codigos-fontes/soma.sh 2 3)" = 5 ] || exit 1
! sh codigos-fontes/soma.sh 2 a || exit 1
FIM
printf 'echo antiga\n' >>"$repo/codigos-fontes/antigo.sh"
printf '#!/usr/bin/env bash\nvalor=1\n' >"$repo/codigos-fontes/sem-extensao"
printf 'if True: pass\n' >"$repo/codigos-fontes/outro.py"
gravar mudanca

# --- só as linhas
roda --base main
confere "$codigo" 3 "sem lista, com linha mudada: sai com 3"
confere "$(condicoes)" "codigos-fontes/soma.sh:4 codigos-fontes/soma.sh:5 codigos-fontes/soma.sh:6 codigos-fontes/soma.sh:8 " "primeiro as linhas com condição, sem comentário, linha vazia, fecho de bloco nem linha antiga"
confere "$(outras)" "codigos-fontes/antigo.sh:4 codigos-fontes/sem-extensao:2 codigos-fontes/soma.sh:9 codigos-fontes/soma.sh:11 " "depois as outras, com o script sem .sh e sem o de testes/ nem o que não é de shell"
tem '  codigos-fontes/soma.sh:4: [ $# -eq 2 ] || exit 1' "a linha traz o arquivo, o número e o texto"
tem '  codigos-fontes/soma.sh:6: *[!0-9]*) echo' "sem o recuo da linha"
nao_tem "Mudanças tentadas" "sem lista, não fala das mudanças tentadas"
confere "$(cat "$dir/erro")" "" "com linha mudada, não diz que nenhum script mudou"
confere "$(ls "$dir/temporarios")" "" "não deixa nada na pasta temporária"

# --- as mudanças
comecar_lista todas
mudanca '[ $# -eq 2 ] || exit 1' ': || exit 1'
mudanca '*[!0-9]*)' '*[!0-9a]*)'
mudanca '$1 + $2' '$1 - $2'
mudanca '&2; exit 1' '&2; exit 0'
printf '\n# comentário da lista\n \t \narquivo: \t codigos-fontes/soma.sh \t \n--- original\n|| sair\n--- estragado\n--- fim\n' >>"$lista"
roda --base main --lista "$lista"
confere "$codigo" 1 "mudança que não derruba teste: sai com 1"
tem "Mudanças tentadas: 5, e 3 derrubam o teste" "conta as tentadas e as que derrubam"
confere "$(secao "Mudanças que não provam nada")" '  o teste não cai: codigos-fontes/soma.sh:4: [ $# -eq 2 ] || exit 1 → : || exit 1 [linha 3 da lista; sh testes/testar.sh]
  o texto original não foi achado: codigos-fontes/soma.sh: || sair →  [linha 33 da lista; sh testes/testar.sh]' "lista a que não derruba e a que não achou o texto, com o motivo e o lugar"
confere "$(secao "Mudanças que derrubam o teste" | cut -d: -f1,2 | tr -d ' ' | tr '\n' ' ')" "codigos-fontes/soma.sh:6 codigos-fontes/soma.sh:9 codigos-fontes/soma.sh:6 " "lista as que derrubam, com a linha"
confere "$(condicoes)" "codigos-fontes/soma.sh:5 codigos-fontes/soma.sh:8 " "a linha tocada sai da lista; a da mudança que não achou o texto não conta"

comecar_lista cobre
mudanca '$1 + $2' '$1 - $2'
g switch -q -c pequena main
roda --base main --ate mudanca
tem "codigos-fontes/soma.sh:4: " "com --ate, lê o commit pedido, e não o da branch atual"
mkdir -p "$repo/testes"
printf '#!/bin/sh\necho "$(($1 + $2))"\n' >"$repo/codigos-fontes/soma.sh"
printf '[ "$(sh codigos-fontes/soma.sh 2 3)" = 5 ]\n' >"$repo/testes/testar.sh"
gravar pequena
roda --base main --lista "$lista"
confere "$codigo" 0 "todas derrubam e nenhuma linha sobra: sai com 0"
confere "$(cat "$dir/saida")" 'Mudanças tentadas: 1, e 1 derrubam o teste
Mudanças que derrubam o teste (1):
  codigos-fontes/soma.sh:2: $1 + $2 → $1 - $2 [linha 3 da lista; sh testes/testar.sh]' "sem nada faltando, a saída só traz o que derrubou"
confere "$(cat "$dir/erro")" "" "e nada na saída de erro"
roda --base main
confere "$codigo $(condicoes)$(outras)" "3 codigos-fontes/soma.sh:2 " "só com linha sem condição, sai com 3"
printf '#!/bin/sh\n[ -n "$1" ]\n' >"$repo/codigos-fontes/soma.sh"
roda --base main
confere "$codigo $(condicoes)|$(outras)" "3 codigos-fontes/soma.sh:2 |" "só com linha com condição, sai com 3"
g checkout -q codigos-fontes/soma.sh

# --- que linha tem condição, que linha só fecha um bloco e que arquivo é script
g switch -q -c aparencia main
{
  for palavra in if elif while until case for test set trap exit return break continue next grep sed awk jq head tail cut sort uniq tr find gsub sub match index; do
    printf '%s a\na;%s\n' "$palavra" "$palavra"
  done
  printf '%s\n' 'a | b' 'a [b' 'a !b' 'a ~ b' 'a && b' 'a == b' 'a >&2' 'a ? b : c' '${a:-b}' '${a:=b}' '${a-b}' '${a#b}' '${a%b}' '${a?b}' '${a+b}' 'a) b=1'
} >"$repo/com.sh"
printf '%s\n' 'gif a' 'ifa a' 'a_if a' 'a if_' 'a & b' 'a = b' 'a > 2' 'a?b' '${a}-b' 'a() b' 'done <a' 'fi a' 'a ;;' 'echo "\347"' >"$repo/sem.sh"
printf 'echo "\347"\n' >>"$repo/sem.sh"
{ printf '%s\n' 'then' 'do' 'done' 'fi' 'else' 'esac' '{' '}' '(' ')' ';;' 'fi;' 'done ;;' 'fi  ' '  # a' '' '  '; printf '\t}\t;;\t\n'; } >"$repo/nada.sh"
gravar aparencia
codigo=0
(cd "$repo" && LC_ALL=C.UTF-8 sh "$cmd" --base main >"$dir/saida" 2>"$dir/erro") || codigo=$?
confere "$codigo $(grep -c 'sem.sh:' "$dir/saida") $(cat "$dir/erro")" "3 15 " "num terminal em UTF-8, lê até o fim o texto que não é UTF-8"
roda --base main
confere "$(condicoes | tr ' ' '\n' | grep -c '^com')" "$(wc -l <"$repo/com.sh" | tr -d ' ')" "cada palavra e cada sinal de condição põe a linha na primeira lista"
confere "$(outras | tr ' ' '\n' | grep -c '^sem')" "$(wc -l <"$repo/sem.sh" | tr -d ' ')" "a linha que só se parece com uma condição ou com um fecho fica na segunda"
nao_tem "nada.sh" "a linha que só abre ou fecha um bloco, a de comentário e a vazia não aparecem"
# a configuração do git de quem roda não muda o que se lê
g switch -q -c configurado
sed -e '2s/$/ x/' -e '5s/$/ x/' "$repo/sem.sh" >"$dir/t"; cp "$dir/t" "$repo/sem.sh"
g mv com.sh renomeado.sh; echo 'a b' >>"$repo/renomeado.sh"
echo 'sem.sh diff=trocado' >"$repo/.gitattributes"
gravar configurado
roda --base aparencia
confere "$(condicoes)$(outras)" "renomeado.sh:$(wc -l <"$repo/renomeado.sh" | tr -d ' ') sem.sh:2 sem.sh:5 " "do arquivo renomeado e do mudado em duas linhas, só o que mudou"
cp "$dir/saida" "$dir/sem-configuracao"
printf '[diff]\n\texternal = true\n\tnoprefix = true\n\trenames = false\n\tinterHunkContext = 5\n[color]\n\tui = always\n[diff "trocado"]\n\ttextconv = wc -c\n' >"$dir/configuracao"
(cd "$repo" && GIT_CONFIG_GLOBAL="$dir/configuracao" sh "$cmd" --base aparencia >"$dir/saida" 2>&1) || true
confere "$(diff "$dir/sem-configuracao" "$dir/saida")" "" "a configuração do git de quem roda não muda a saída"
g switch -q -c scripts main
mkdir -p "$repo/codigos-fontes/testes" "$repo/testes"
n=0
for primeira in '#!/bin/sh' '#!/usr/bin/env bash' '#!/bin/dash -e' '#!/usr/bin/ksh' '#!/bin/zsh'; do n=$((n + 1)); printf '%s\nx=1\n' "$primeira" >"$repo/sim-$n"; done
for primeira in '#!/usr/bin/fish' '#!/bin/shx' '# #!/bin/sh' '#!/usr/bin/env python3' 'texto /bin/sh'; do n=$((n + 1)); printf '%s\n#!/bin/sh\nx=1\n' "$primeira" >"$repo/nao-$n"; done
echo 'x=1' >"$repo/codigos-fontes/testes/dentro.sh"; echo 'x=1' >"$repo/testes/fora.sh"; echo 'x=2' >"$repo/com ação.sh"
gravar scripts
roda --base main
confere "$(outras)" "codigos-fontes/testes/dentro.sh:1 com ação.sh:1 sim-1:2 sim-2:2 sim-3:2 sim-4:2 sim-5:2 " "só entra script de shell, pelo nome ou pela primeira linha, com espaço e acento no nome, e só o testes/ da raiz fica de fora"
g switch -q pequena

# --- o teste que já cai
printf 'for n in 1 2 3 4 5 6 7 8 9 10 11; do echo "linha $n"; done; exit 1\n' >"$repo/testes/ja-cai.sh"
comecar_lista ja-cai
mudanca '$1 + $2' '$1 - $2'
teste='sh testes/ja-cai.sh'
mudanca '$1 + $2' '$1 * $2'
roda --base main --lista "$lista"
confere "$codigo" 2 "teste que já cai antes da mudança: sai com 2"
confere "$(cat "$dir/saida")" "" "e nada aparece como tentado nem como derrubado"
confere "$(cat "$dir/erro")" 'O teste já cai na cópia sem mudança: sh testes/ja-cai.sh
  linha 2
  linha 3
  linha 4
  linha 5
  linha 6
  linha 7
  linha 8
  linha 9
  linha 10
  linha 11
erro: nenhuma mudança foi tentada: com o teste caindo antes dela, todas pareceriam derrubá-lo' "e diz qual teste e o fim do que ele imprimiu"
rm "$repo/testes/ja-cai.sh"

# --- o clone fica igual, também com o teste que grava na pasta em que roda e com mudança fora de commit
g switch -q mudanca
echo segredo >"$repo/ignorado"
echo '# fora de commit' >>"$repo/regra.md"
printf '#!/bin/sh\n[ -n "$1" ]\n' >"$repo/codigos-fontes/novo.sh"
printf 'echo sujo >regra.md; echo novo >criado; git add -A; git -c user.name=T -c user.email=t@example.com commit -qm x; git push -q origin HEAD:refs/heads/invadiu; git tag invadiu; sh testes/testar.sh\n' >"$repo/testes/suja.sh"
retrato() { (cd "$repo" && git status --porcelain --ignored && git for-each-ref && git stash list && git config --list --local && find . -type f ! -name index -exec cksum {} + | sort -k3 && find .git/objects -type f -perm -200); }
retrato >"$dir/antes"
comecar_lista suja
teste='sh testes/suja.sh'
mudanca '$1 + $2' '$1 - $2'
roda --base main --lista "$lista"
retrato >"$dir/depois"
confere "$(diff "$dir/antes" "$dir/depois")" "" "o clone fica igual, com o teste que grava, faz commit e envia"
tem "e 1 derrubam o teste" "e a mudança foi mesmo tentada"
tem "codigos-fontes/novo.sh:2: " "o arquivo fora de commit conta"
(cd "$repo" && GIT_DIR="$repo/.git" GIT_WORK_TREE="$repo" GIT_INDEX_FILE="$repo/.git/index" GIT_COMMON_DIR="$repo/.git" GIT_OBJECT_DIRECTORY="$repo/.git/objects" sh "$cmd" --base main --lista "$lista") >"$dir/saida" 2>&1 || true
tem "e 1 derrubam o teste" "com o repositório passado ao git por variável, como num hook, tenta a mudança"
retrato >"$dir/depois"
confere "$(diff "$dir/antes" "$dir/depois")" "" "e o clone continua igual"
echo pessoal.sh >>"$repo/.git/info/exclude"; printf 'exit 1\n' >"$repo/pessoal.sh"
mkdir "$repo/pasta"; codigo=0
(cd "$repo/pasta" && sh "$cmd" --base main >"$dir/saida" 2>"$dir/erro") || codigo=$?
confere "$codigo $(grep -c 'soma.sh:4: ' "$dir/saida") $(grep -c pessoal.sh "$dir/saida")" "3 1 0" "roda de uma pasta de dentro, e o que o clone ignora só nele fica de fora"
g worktree add -q --detach "$dir/ligada" mudanca
(cd "$dir/ligada" && echo 'echo x' >ligado.sh && sh "$cmd" --base main >"$dir/saida" 2>"$dir/erro") || true
tem "  ligado.sh:1: echo x" "roda num worktree, com o que está fora de commit nele"
roda --base main --ate mudanca
nao_tem "codigos-fontes/novo.sh" "com --ate, só conta o que está no commit"
tem "codigos-fontes/soma.sh:4: " "com --ate, lê o commit pedido"
g switch -q -c outra 2>/dev/null
roda --base mudanca --ate main
confere "$codigo $(cat "$dir/erro")" "0 a branch não muda nenhum script de shell fora de testes/" "sem script mudado: sai com 0 e diz"
g switch -q mudanca

# --- texto repetido e texto de várias linhas
cat >"$repo/codigos-fontes/repetido.sh" <<'FIM'
#!/bin/sh
# [ "$1" = a ] || exit 1
echo comeco
[ "$1" = a ] || exit 1
echo meio
[ "$1" = a ] || exit 1
x=1
x=1
FIM
printf 'sh codigos-fontes/repetido.sh a && ! sh codigos-fontes/repetido.sh b >/dev/null && [ "$(sh codigos-fontes/repetido.sh a)" = "$(printf "comeco\\nmeio")" ]\n' >"$repo/testes/repetido.sh"
comecar_lista repetido
arquivo=codigos-fontes/repetido.sh teste='sh testes/repetido.sh'
mudanca '[ "$1" = a ] || exit 1' ':'
mudanca 'echo comeco
[ "$1" = a ] || exit 1
echo meio' 'echo comeco
[ "$1" = b ] || exit 1
echo meio'
mudanca 'echo meio
[ "$1" = a ] || exit 1' 'echo meio
exit 1
[ "$1" = a ] || exit 1'
mudanca 'x=1
x=1' 'x=1'
roda --base main --lista "$lista"
tem '  o texto original aparece mais de uma vez (linhas 2 4 6): codigos-fontes/repetido.sh: [ "$1" = a ] || exit 1 → : [' "o texto repetido não é tentado, e a saída diz as linhas, inclusive a do comentário"
tem "Mudanças tentadas: 4, e 2 derrubam o teste" "com a linha vizinha, o repetido é tentado"
confere "$(condicoes | tr ' ' '\n' | grep repetido | tr '\n' ' ')" "codigos-fontes/repetido.sh:6 " "só conta como tocada a linha que muda, e não a vizinha nem a do acréscimo"
confere "$(outras | tr ' ' '\n' | grep repetido | tr '\n' ' ')" "codigos-fontes/repetido.sh:3 codigos-fontes/repetido.sh:5 codigos-fontes/repetido.sh:7 " "a vizinha sem condição também não, e das duas iguais só a que saiu conta"
tem "  codigos-fontes/repetido.sh:3: echo comeco (…) → echo comeco (…) [" "do texto de várias linhas aparece a primeira"

# --- caracteres que o shell e o awk leriam, permissão e fim do arquivo
printf '#!/bin/sh\nprintf "%%s" '"'"'a\\tb&c$1`x`'"'"'' >"$repo/codigos-fontes/especial.sh"
chmod 755 "$repo/codigos-fontes/especial.sh"
printf '[ -x codigos-fontes/especial.sh ] && [ "$(tail -c 1 codigos-fontes/especial.sh)" = "'"'"'" ] && tail -c 1 codigos-fontes/especial.sh | grep -q . && [ "$(wc -l <codigos-fontes/especial.sh)" -eq 1 ] && ! grep -qF "\\\\n&&" codigos-fontes/especial.sh\n' >"$repo/testes/especial.sh"
comecar_lista especial
arquivo=codigos-fontes/especial.sh teste='sh testes/especial.sh'
mudanca 'a\tb&c$1`x`' 'a\tb&c$2`x`'
mudanca 'a\tb&c$1`x`' 'a\n&&$1`x`'
roda --base main --lista "$lista"
tem '  o teste não cai: codigos-fontes/especial.sh:2: a\tb&c$1`x` → a\tb&c$2`x` [' "troca o texto ao pé da letra e mantém a permissão e o fim do arquivo sem quebra de linha"
tem "Mudanças tentadas: 2, e 1 derrubam o teste" "e o estragado entra ao pé da letra"
comecar_lista fim-de-linha
teste='[ -z "$(tail -c 1 codigos-fontes/soma.sh)" ]'
mudanca '$1 + $2' '$1 - $2'
roda --base main --lista "$lista"
tem "  o teste não cai: codigos-fontes/soma.sh:9: " "o arquivo que termina em quebra de linha continua assim"

# --- sintaxe
comecar_lista sintaxe
mudanca 'if true; then' 'if true'
mudanca '*[!0-9]*)' '*[!0-9a]*)'
roda --base main --lista "$lista"
confere "$codigo" 1 "texto que quebra a sintaxe: sai com 1"
tem "  o texto estragado quebra a sintaxe do script, e qualquer teste cairia: codigos-fontes/soma.sh:8: if true; then → if true [" "a que quebra a sintaxe não conta como derrubada"
tem "e 1 derrubam o teste" "a que não quebra a sintaxe conta"
printf '#!/bin/zsh\nfor f (a b) echo $f\n' >"$repo/codigos-fontes/de-zsh.sh"
comecar_lista zsh
arquivo=codigos-fontes/de-zsh.sh teste='grep -q echo codigos-fontes/de-zsh.sh'
mudanca 'echo $f' 'print $f'
roda --base main --lista "$lista"
tem "e 1 derrubam o teste" "o script que o sh já não lia não é acusado de sintaxe quebrada"

# --- texto que alguém segue
printf 'grep -qF "salvo na correção de escrita" regra.md\n' >"$repo/testes/regra.sh"
comecar_lista regra
arquivo=regra.md teste='sh testes/regra.sh'
mudanca ', salvo na correção de escrita' ''
mudanca 'vai no commit' 'não vai no commit'
mudanca 'O motivo' 'if ('
roda --base main --lista "$lista"
tem "Mudanças tentadas: 3, e 1 derrubam o teste" "serve às mudanças em texto"
tem "  o teste não cai: regra.md:3: vai no commit → não vai no commit [" "em texto, a que não derruba é listada"
tem "  o teste não cai: regra.md:3: O motivo → if ( [" "a sintaxe só é conferida em script"

# --- o teste roda com o idioma de quem chamou, e o que ele deixa não atrapalha
comecar_lista idioma
teste='[ "${LC_ALL-nenhum}" = C.UTF-8 ] && sh testes/testar.sh'
mudanca '$1 + $2' '$1 - $2'
codigo=0; (cd "$repo" && LC_ALL=C.UTF-8 sh "$cmd" --base main --lista "$lista" >"$dir/saida" 2>&1) || codigo=$?
tem "e 1 derrubam o teste" "o teste recebe o LC_ALL de quem chamou"
comecar_lista sem-idioma
teste='[ "${LC_ALL-nenhum}" = nenhum ] && sh testes/testar.sh'
mudanca '$1 + $2' '$1 - $2'
(cd "$repo" && unset LC_ALL && sh "$cmd" --base main --lista "$lista" >"$dir/saida" 2>&1) || true
tem "e 1 derrubam o teste" "e fica sem ele quando quem chamou não tinha"
comecar_lista trancada
teste='mkdir -p x/y && chmod 555 x/y x && sh testes/testar.sh'
mudanca '$1 + $2' '$1 - $2'
roda --base main --lista "$lista" --limite "100$$"
confere "$codigo $(ls "$dir/temporarios")" "3 " "o teste que deixa pasta sem permissão de escrita não atrapalha, e a pasta é apagada"
sobra=$(ps -A -o pid= -o args= | awk -v linha="sleep 100$$" '{ p = $1; sub(/^ *[0-9]+ +/, ""); if ($0 == linha) print p }')
confere "$sobra" "" "terminado o teste, a contagem do limite não fica rodando"
[ -z "$sobra" ] || printf '%s\n' "$sobra" | xargs kill

# --- passo que falha: sai com 2, diz o que não conseguiu e não deixa nada
git_de_verdade=$(command -v git)
printf '#!/bin/sh\ncase " $* " in *" $GIT_FALHA "*) echo "falha de mentira" >&2; exit 1 ;; esac\nexec "%s" "$@"\n' "$git_de_verdade" >"$dir/bin/git"
chmod +x "$dir/bin/git"
retrato >"$dir/antes"
interno="um passo interno falhou, e nada foi conferido"
while IFS='|' read -r passo mensagem; do
  export GIT_FALHA="$passo"
  roda --base main
  confere "$codigo $(tail -n 1 "$dir/erro")$(ls "$dir/temporarios")" "2 erro: $mensagem" "git $passo com falha"
done <<FIM
clone|não consegui copiar o repositório: falha de mentira
remote|$interno
checkout|não consegui montar a cópia: falha de mentira
add|não consegui copiar a pasta de trabalho: falha de mentira
write-tree|$interno
commit-tree|$interno
reset|$interno
diff|não consegui comparar com main: falha de mentira
repack|$interno
hash-object|não consegui ler codigos-fontes/antigo.sh
FIM
unset GIT_FALHA
rm "$dir/bin/git"
retrato >"$dir/depois"
confere "$(diff "$dir/antes" "$dir/depois")" "" "com passo falhando, o clone também fica igual"
printf '#!/bin/sh\ncase $1 in -R) echo "falha de mentira" >&2; exit 1 ;; esac\nexec /bin/cp "$@"\n' >"$dir/bin/cp"
chmod +x "$dir/bin/cp"
roda --base main --lista "$lista"
confere "$codigo $(cat "$dir/saida" "$dir/erro")" "2 erro: uma das filas de testes parou: falha de mentira" "cópia que falha numa fila"
rm "$dir/bin/cp"
while IFS='|' read -r ferramenta opcao; do
  printf '#!/bin/sh\ncase "$*" in *"%s"*) echo "falha de mentira" >&2; exit 2 ;; esac\nexec %s "$@"\n' "$opcao" "$(command -v "$ferramenta")" >"$dir/bin/$ferramenta"
  chmod +x "$dir/bin/$ferramenta"
  roda --base main --lista "$lista" --limite 5
  confere "$codigo $(grep -c '^erro: ' "$dir/erro") $(grep -c '^O teste' "$dir/erro") $(cat "$dir/saida")" "2 1 0 " "$ferramenta $opcao com falha: diz que nada foi conferido"
  rm "$dir/bin/$ferramenta"
done <<'FIM'
cut|-f1
cut|-f4-
sort|/repetidos
sort|/provas
sed|/testes
sed|/mudancas
awk|-v raiz=
FIM
printf '#!/bin/sh\n[ ! -f "%s" ] || { echo "falha de mentira" >&2; exit 1; }\n[ "$PS_FALHA" = sempre ] || : >"%s"\nexec /bin/ps "$@"\n' "$dir/ps-falha" "$dir/ps-falha" >"$dir/bin/ps"
chmod +x "$dir/bin/ps"
: >"$dir/ps-falha"
export PS_FALHA=sempre
roda --base main
confere "$codigo $(cat "$dir/saida" "$dir/erro")$(ls "$dir/temporarios")" "2 erro: não consegui ler os processos: falha de mentira" "sem ler os processos, para antes de começar"
rm "$dir/ps-falha"
export PS_FALHA=depois
roda --base main --lista "$lista" --limite 5
confere "$codigo $(cat "$dir/saida" "$dir/erro")$(ls "$dir/temporarios")" "2 erro: uma das filas de testes parou: falha de mentira" "o ps que falha no meio não passa por limite de tempo"
unset PS_FALHA
rm "$dir/bin/ps" "$dir/ps-falha"
printf '#!/bin/sh\n/bin/rm "$@"\nexit 1\n' >"$dir/bin/rm"
chmod +x "$dir/bin/rm"
roda --base main --lista "$lista"
confere "$codigo" 3 "a limpeza que falha não muda o resultado"
rm "$dir/bin/rm"
comecar_lista uma-prova
teste="echo x >>\"$dir/vezes\"; sh testes/testar.sh"
mudanca '$1 + $2' '$1 - $2'
mudanca '$1 + $2' '$1 * $2'
roda --base main --lista "$lista"
confere "$(wc -l <"$dir/vezes" | tr -d ' ')" 3 "o teste de duas mudanças é provado uma vez só"

# --- saída fechada: a limpeza não mexe no que não é do comando. Este kill só derruba processo do grupo
# deste teste, e anota o que recusou
printf '#!/bin/sh\nsinal=$1; shift\necho "$sinal" >>"%s"\nmeu=$(ps -o pgid= -p $$)\nfor p; do\n  case $p in "" | *[!0-9]* | 0 | 1) echo "$p" >>"%s"; continue ;; esac\n  grupo=$(ps -o pgid= -p "$p") || continue\n  if [ "$grupo" = "$meu" ]; then /bin/kill "$sinal" "$p"; else echo "$p" >>"%s"; fi\ndone\n' "$dir/sinais" "$dir/recusados" "$dir/recusados" >"$dir/bin/kill"
chmod +x "$dir/bin/kill"
echo solta >"$dir/fora.lista"
fechada() { # descrição e opções; quem lê a saída já terminou, e o comando tem 60 segundos
  descricao=$1; shift
  : >"$dir/recusados"; rm -f "$dir/codigo"
  (
    trap '' PIPE
    cd "$repo"
    {
      saiu=0
      PATH="$dir/bin:$PATH" sh -c 'echo "$$" >"$1"; shift; exec sh "$@"' _ "$dir/numero" "$cmd" "$@" 2>"$dir/erro" || saiu=$?
      echo "$saiu" >"$dir/codigo"
    } | true
  ) &
  aberto=$!
  n=0; while [ ! -s "$dir/codigo" ] && [ "$n" -lt 600 ]; do n=$((n + 1)); sleep 0.1; done
  [ -s "$dir/codigo" ] || { kill -KILL "$(cat "$dir/numero")"; sleep 1; echo preso >"$dir/codigo"; }
  wait "$aberto" 2>/dev/null || :
  confere "$(cat "$dir/codigo") $(tail -n 1 "$dir/erro") $(cat "$dir/recusados")$(ls "$dir/temporarios")" "3 aviso: a conferência terminou, mas a saída foi fechada antes do fim " "$descricao"
}
fechada "saída fechada, sem lista: termina, avisa e não derruba nada de fora" --base main
rm "$dir/sinais"
fechada "e com lista também" --base main --lista "$lista"
confere "$(head -n 3 "$dir/sinais" | tr '\n' ' ')" "-STOP -STOP -KILL " "para os processos antes de encerrá-los"
as_duas() { # código esperado, descrição e opções, com a saída e a de erro fechadas
  esperado=$1; descricao=$2; shift 2
  (cd "$repo" && { saiu=0; PATH="$dir/bin:$PATH" sh "$cmd" "$@" 2>&1 || saiu=$?; echo "$saiu" >"$dir/codigo"; } | true)
  confere "$(cat "$dir/codigo") $(ls "$dir/temporarios")" "$esperado " "$descricao"
}
as_duas 3 "com as duas saídas fechadas, sai com o resultado e apaga a pasta temporária" --base main
as_duas 2 "e com erro também" --base main --lista "$dir/fora.lista"
as_duas 0 "e sem script mudado" --base HEAD --ate HEAD
printf '#!/bin/sh\ncase " $* " in *" repack "*) exit 1 ;; esac\nexec "%s" "$@"\n' "$git_de_verdade" >"$dir/bin/git"
chmod +x "$dir/bin/git"
as_duas 2 "e com passo interno que falha" --base main
(trap '' PIPE; as_duas 2 "e quando quem chama ignora a saída fechada" --base main; [ "$falhas" -eq 0 ]) || falhas=$((falhas + 1))
rm "$dir/bin/git"
rm "$dir/bin/kill"

# --- limite de tempo. Os testes parados terminam sozinhos, para um defeito não prender este teste
printf 'n=0; while [ "$(sh codigos-fontes/soma.sh 2 3)" != 5 ] && [ "$n" -lt 12 ]; do n=$((n + 1)); sleep 1; done\n' >"$repo/testes/laco.sh"
comecar_lista limite
teste='sh testes/laco.sh'
mudanca '$1 + $2' '$1 - $2'
roda --base main --lista "$lista" --limite 2
confere "$codigo" 1 "teste que não termina: sai com 1"
tem "  o teste passou do limite de tempo: codigos-fontes/soma.sh:9: " "e a mudança aparece com o motivo"
espera="15.$$"
parados() { ps -A -o args= | awk -v linha="sleep $espera" '$0 == linha { n++ } END { print n + 0 }'; }
printf 'echo aqui >"%s/onde"; for n in 1 2 3 4 5 6; do sleep %s & done; wait\n' "$dir" "$espera" >"$repo/testes/parado.sh"
comecar_lista parado
teste='sh testes/parado.sh'
mudanca '$1 + $2' '$1 - $2'
roda --base main --lista "$lista" --limite 1
confere "$codigo $(head -n 1 "$dir/erro")" "2 O teste passou do limite de tempo na cópia sem mudança: sh testes/parado.sh" "teste que não termina nem sem mudança: para com 2"
confere "$(parados)" 0 "nenhum processo do teste parado fica rodando"
# a limpeza espera um pouco, para chegar o segundo sinal
printf '#!/bin/sh\ncase $3 in */repositorio) ;; *) : >"%s"; sleep 1 ;; esac\nexec /bin/chmod "$@"\n' "$dir/limpando" >"$dir/bin/chmod"
/bin/chmod +x "$dir/bin/chmod"
for sinal in TERM HUP; do
  rm -f "$dir/onde" "$dir/limpando"
  (cd "$repo" && PATH="$dir/bin:$PATH" exec sh "$cmd" --base main --lista "$lista" >"$dir/saida" 2>"$dir/erro") &
  interrompido=$!
  n=0; while [ ! -s "$dir/onde" ] && [ "$n" -lt 100 ]; do n=$((n + 1)); sleep 0.1; done
  kill -"$sinal" "$interrompido"
  n=0; while [ ! -f "$dir/limpando" ] && [ "$n" -lt 100 ]; do n=$((n + 1)); sleep 0.1; done
  kill -"$sinal" "$interrompido"
  codigo=0; wait "$interrompido" || codigo=$?
  confere "$codigo $(parados) $(ls "$dir/temporarios")$(cat "$dir/saida")$(grep '^erro' "$dir/erro")" "2 0 erro: interrompido antes do fim" "interrompido por $sinal antes das tentativas, sai com 2, diz por quê e não deixa processo nem arquivo, mesmo com um segundo sinal"
done
rm "$dir/bin/chmod"

# --- interrompido no meio: mostra o que já conferiu. Com 6 e 3, cada conta errada leva o teste a um fim: a
# última, *, fica parada, e quatro saem com o código de quem um sinal derrubou
cat >"$repo/testes/interrompe.sh" <<FIM
case \$(sh codigos-fontes/soma.sh 6 3) in
  9 | 0) ;;
  2) exit 129 ;;
  7) exit 130 ;;
  5) exit 137 ;;
  48) exit 143 ;;
  18) : >"$dir/onde"; for n in 1 2 3; do sleep $espera; done ;;
  *) exit 1 ;;
esac
FIM
comecar_lista interrompe
teste='sh testes/interrompe.sh'
for conta in - % / '|' ^ '<<'; do mudanca '$1 + $2' "\$1 $conta \$2"; done
mudanca 'não existe' 'nada'
roda --base main --lista "$lista"
confere "$(head -n 1 "$dir/saida")" "Mudanças tentadas: 7, e 5 derrubam o teste" "sem interrupção, o teste que sai com código de sinal conta como derrubado"
mudanca '$1 + $2' '$1 * $2'
# $1 é o sinal, $2, quem o recebe (o comando, o grupo todo ou a fila de testes e o que ela abriu), $3, o
# arquivo da saída, e $4, o limite de cada teste. O perl abre o grupo e devolve o INT, que o sh ignora no que roda em segundo plano
interromper() {
  rm -f "$dir/onde"
  (cd "$repo" && PATH="$dir/bin:$PATH" exec perl -e 'setpgrp; $SIG{INT} = "DEFAULT"; exec @ARGV' sh "$cmd" --base main ${lista:+--lista "$lista"} --juntas 1 --limite "${4:-60}" >"$3" 2>"$dir/erro") &
  interrompido=$!
  n=0; while [ ! -f "$dir/onde" ] && [ "$n" -lt 200 ]; do n=$((n + 1)); sleep 0.1; done
  case $2 in
    comando) alvo=$interrompido ;;
    grupo) alvo=-$interrompido ;;
    fila) alvo=$(ps -A -o pid= -o ppid= | awk -v p="$interrompido" '
      function descer(p,   i) { for (i = 1; i <= NR; i++) if (pai[i] == p) { print pid[i]; descer(pid[i]) } }
      { pid[NR] = $1; pai[NR] = $2 } END { descer(p) }') ;;
  esac
  # shellcheck disable=SC2086 # um ou mais números
  kill -s "$1" -- $alvo
  codigo=0; wait "$interrompido" || codigo=$?
}
falta() { printf '  codigos-fontes/soma.sh: $1 + $2 → $1 %s $2 [linha %s da lista; sh testes/interrompe.sh]\n' "$1" "$2"; }
for caso in "TERM comando" "INT comando" "TERM grupo" "TERM fila"; do
  interromper "${caso% *}" "${caso#* }" "$dir/saida"
  confere "$codigo $(parados) $(ls "$dir/temporarios")$(cat "$dir/erro")" "2 0 erro: interrompido antes do fim" "$caso: no meio das tentativas, sai com 2 e não deixa nada"
  confere "$(head -n 1 "$dir/saida")" "A conferência não terminou: 3 das 8 mudanças foram conferidas, e faltaram 5" "$caso: diz que não terminou, quantas conferiu e quantas faltaram"
  confere "$(secao "Mudanças que derrubam o teste")" '  codigos-fontes/soma.sh:9: $1 + $2 → $1 - $2 [linha 3 da lista; sh testes/interrompe.sh]' "$caso: mostra a que já derrubou"
  confere "$(secao "Mudanças que não provam nada" | sed 's/: .*//')" "  o teste não cai
  o texto original não foi achado" "$caso: mostra as que já não provaram nada"
  confere "$(secao "Mudanças que faltaram")" "$(falta / 17; falta '|' 24; falta ^ 31; falta '<<' 38; falta '*' 52)" "$caso: a do teste interrompido e a que um sinal derrubou faltam, e não derrubam"
  nao_tem "sem mudança tentada" "$caso: não lista as linhas sem mudança, que dependem da conferência inteira"
done
mkfifo "$dir/cano"
(: <"$dir/cano") &
interromper TERM comando "$dir/cano"
confere "$codigo $(parados) $(ls "$dir/temporarios")" "2 0 " "interrompido com a saída fechada, também apaga a pasta temporária"
printf 'case $(sh codigos-fontes/soma.sh 6 3) in 9) ;; 3) sleep %s ;; *) : >"%s"; sleep %s ;; esac\n' "$espera" "$dir/onde" "$espera" >"$repo/testes/demora.sh"
comecar_lista demora
teste='sh testes/demora.sh'
mudanca '$1 + $2' '$1 - $2'
mudanca '$1 + $2' '$1 * $2'
interromper TERM comando "$dir/saida" 3
confere "$codigo $(head -n 1 "$dir/saida")" "2 A conferência não terminou: 1 das 2 mudanças foram conferidas, e faltaram 1" "a que passou do limite antes da interrupção conta como conferida"
tem "  o teste passou do limite de tempo: codigos-fontes/soma.sh:9: " "e aparece com o motivo"
# interrompido depois das tentativas, com um passo parado: o cat que escreve a saída e, sem lista,
# o awk que separa as linhas
cat >"$dir/bin/cat" <<FIM
#!/bin/sh
/bin/cat "\$@" || exit 1
case \$1 in */relatorio) : >"$dir/onde"; sleep 1 ;; esac
FIM
chmod +x "$dir/bin/cat"
comecar_lista fim
mudanca '$1 + $2' '$1 - $2'
interromper TERM comando "$dir/saida"
confere "$codigo $(grep -c 'não terminou' "$dir/saida") $(head -n 1 "$dir/saida")" "2 0 Mudanças tentadas: 1, e 1 derrubam o teste" "interrompido já com a saída escrita, não diz que a conferência não terminou"
rm "$dir/bin/cat"
printf '#!/bin/sh\ncase $* in *condicoes=*) : >"%s"; sleep 1 ;; esac\nexec %s "$@"\n' "$dir/onde" "$(command -v awk)" >"$dir/bin/awk"
chmod +x "$dir/bin/awk"
lista=""
interromper TERM comando "$dir/saida"
confere "$codigo $(cat "$dir/saida")" "2 " "sem lista, a interrupção não mostra mudança nenhuma"
rm "$dir/bin/awk"
# o resultado de um teste some antes do fim
printf 'sh testes/testar.sh && exit 0\nr=$(sh codigos-fontes/soma.sh 6 3)\n[ "$r" = 3 ] || { sleep 3; exit 1; }\n(sleep 1; rm "%s/resultado") >/dev/null 2>&1 &\nexit 1\n' '${PWD%/*}' >"$repo/testes/some.sh"
comecar_lista some
teste='sh testes/some.sh'
mudanca '$1 + $2' '$1 - $2'
mudanca '$1 + $2' '$1 * $2'
roda --base main --lista "$lista"
confere "$codigo $(cat "$dir/saida")$(tail -n 1 "$dir/erro")" "2 erro: um passo interno falhou, e nada foi conferido" "sem o resultado de uma das mudanças, não dá a conferência por terminada"

printf 'sleep 2; sh testes/testar.sh || { sleep 3; exit 1; }\n' >"$repo/testes/lento.sh"
comecar_lista lento
teste='sh testes/lento.sh'
mudanca '$1 + $2' '$1 - $2'
roda --base main --lista "$lista"
tem "e 1 derrubam o teste" "sem --limite, o teste lento tem tempo de terminar"

# --- vários ao mesmo tempo, cada um na sua cópia: um espera a marca do outro, fora da cópia
cat >"$repo/testes/encontro.sh" <<FIM
r=\$(sh codigos-fontes/soma.sh 6 3); [ "\$r" != 9 ] || exit 0
: >"$dir/marca.\$r"; n=0
while [ ! -f "$dir/marca.3" ] || [ ! -f "$dir/marca.18" ]; do n=\$((n + 1)); [ "\$n" -lt 40 ] || exit 0; sleep 0.1; done
exit 1
FIM
comecar_lista encontro
teste='sh testes/encontro.sh'
mudanca '$1 + $2' '$1 - $2'
mudanca '$1 + $2' '$1 * $2'
roda --base main --lista "$lista"
tem "e 2 derrubam o teste" "roda várias ao mesmo tempo, e uma não vê a mudança da outra"
rm -f "$dir"/marca.*
printf '#!/bin/sh\n/bin/mkdir "$@" 2>/dev/null || [ -d "$1" ]\n' >"$dir/bin/mkdir"
chmod +x "$dir/bin/mkdir"
roda --base main --lista "$lista"
confere "$(cat "$dir/erro")$(head -n 1 "$dir/saida")" "Mudanças tentadas: 2, e 2 derrubam o teste" "com o mkdir que aceita a pasta que já existe, duas filas não pegam a mesma"
rm "$dir/bin/mkdir" "$dir"/marca.*
roda --base main --lista "$lista" --juntas 1
tem "e 1 derrubam o teste" "com --juntas 1, uma de cada vez"

# --- arquivos iguais e arquivo renomeado
gravar pendente
g switch -q -C iguais main
mkdir -p "$repo/copia" "$repo/testes"
printf '#!/bin/sh\n[ -n "$1" ]\necho a\n' >"$repo/codigos-fontes/igual.sh"; cp "$repo/codigos-fontes/igual.sh" "$repo/copia/igual.sh"
printf 'sh copia/igual.sh a && ! sh copia/igual.sh | grep -q b\n' >"$repo/testes/igual.sh"
g mv codigos-fontes/antigo.sh codigos-fontes/nome-novo.sh
printf 'echo mais\n' >>"$repo/codigos-fontes/nome-novo.sh"
gravar iguais
roda --base main
confere "$(condicoes)|$(outras)" "codigos-fontes/igual.sh:2, igual em copia/igual.sh |codigos-fontes/igual.sh:3, igual em copia/igual.sh codigos-fontes/nome-novo.sh:4 " "o arquivo igual aparece uma vez, e o renomeado, só com o que mudou"
comecar_lista iguais
arquivo=copia/igual.sh teste='sh testes/igual.sh'
mudanca 'echo a' 'echo b'
roda --base main --lista "$lista"
confere "$(outras)" "codigos-fontes/nome-novo.sh:4 " "a mudança tentada num arquivo vale para o igual a ele"

# --- lista malformada e opções
errado() { # texto da lista, mensagem e descrição
  printf '%b' "$1" >"$dir/errada.txt"
  roda --base main --lista "$dir/errada.txt"
  confere "$codigo $(cat "$dir/erro")" "2 erro: $2" "$3"
}
inicio='arquivo: copia/igual.sh\nteste: true\n'
errado '' "linha 0 da lista: nenhuma mudança a tentar" "lista vazia"
errado 'teste: true\n--- original\n' 'linha 2 da lista: falta o "arquivo:" antes do texto' "sem arquivo"
errado 'arquivo: a\n--- original\n' 'linha 2 da lista: falta o "teste:" antes do texto' "sem teste"
errado 'arquivo: \n' 'linha 1 da lista: "arquivo:" sem valor' "arquivo sem valor"
errado 'teste:\n' 'linha 1 da lista: "teste:" sem valor' "teste sem valor"
errado "${inicio}echo a\n" "linha 3 da lista: não entendi: echo a" "linha solta"
errado "$inicio--- original\necho a\n--- original\n" 'linha 5 da lista: um texto começou sem o "--- fim" do anterior' "original dentro de outro"
errado "$inicio--- estragado\n" 'linha 3 da lista: "--- estragado" sem o "--- original" antes' "estragado sem original"
errado "$inicio--- original\necho a\n--- fim\n" 'linha 5 da lista: "--- fim" sem o "--- estragado" antes' "fim sem estragado"
errado "$inicio--- original\n--- estragado\na\n--- fim\n" 'linha 6 da lista: o texto original está vazio' "original vazio"
errado "$inicio--- original\necho a\n--- estragado\necho a\n--- fim\n" 'linha 7 da lista: o texto estragado é igual ao original' "estragado igual ao original"
errado "$inicio--- original\necho a\n--- estragado\necho b\n" 'linha 6 da lista: falta o "--- fim" do texto começado na linha 3' "sem fim"
bloco='teste: true\n--- original\na\n--- estragado\nb\n--- fim\n'
echo a >"$dir/fora.txt"; ln -s "$dir/fora.txt" "$repo/atalho.txt"; ln -s "$dir" "$repo/pasta-atalho"
for caminho in nao-existe.sh ../fora.txt "$dir/fora.txt" atalho.txt pasta-atalho/fora.txt copia; do
  errado "arquivo: $caminho\n$bloco" "linha 3 da lista: o arquivo não está no repositório: $caminho" "arquivo recusado: ${caminho##*/}"
done
confere "$(cat "$dir/fora.txt")" a "o arquivo de fora não muda"

opcao() { mensagem=$1; descricao=$2; shift 2; roda "$@"; confere "$codigo $(cat "$dir/erro")" "2 erro: $mensagem" "$descricao"; }
opcao "informe --base, a branch de destino do PR" "sem --base"
opcao "a opção --base precisa de um valor" "--base sem valor" --base
opcao "a opção --lista precisa de um valor" "--lista vazia" --base main --lista ""
echo '# nada' >"$dir/fechada.txt"; chmod 000 "$dir/fechada.txt"
opcao "não consegui ler a lista: $dir/fechada.txt" "lista sem permissão de leitura" --base main --lista "$dir/fechada.txt"
opcao "não consegui ler a lista: $dir" "pasta no lugar da lista" --base main --lista "$dir"
opcao "não consegui ler a lista: nao-existe" "lista que não existe" --base main --lista nao-existe
opcao "a opção --juntas precisa de um número inteiro maior que zero" "--juntas 0" --base main --juntas 0
opcao "a opção --limite precisa de um número inteiro maior que zero" "--limite com letra" --base main --limite 5s
opcao "branch ou commit não encontrado: sumida" "--base que não existe" --base sumida
opcao "branch ou commit não encontrado: sumida" "--ate que não existe" --base main --ate sumida
opcao "opção desconhecida: --outra" "opção desconhecida" --outra
codigo=0; (cd "$dir" && sh "$cmd" --base main 2>"$dir/erro") || codigo=$?
confere "$codigo $(cat "$dir/erro")" "2 erro: rode dentro de um repositório git" "fora de um repositório"
g switch -q --orphan solta; echo a >"$repo/a.sh"; gravar solta
roda --base main
confere "$codigo $(cut -d: -f1,2 "$dir/erro" | head -n 1)" "2 erro: não consegui comparar com main" "branch sem começo em comum"
roda --ajuda
confere "$codigo" 0 "--ajuda sai com 0"
tem "O que não vê:" "a ajuda diz o que o comando não vê"
tem "- a linha tocada por uma mudança pode ter outra condição, que ninguém tentou;" "a ajuda diz que a linha tocada pode ter outra condição"
tem "- só lê linha de script de shell" "a ajuda diz que só lê script de shell"
nao_tem "Processo e descendentes" "a ajuda para no fim do cabeçalho"

[ "$falhas" -eq 0 ] || { echo "$falhas caso(s) falharam"; exit 1; }
echo "Todos os casos passaram"
