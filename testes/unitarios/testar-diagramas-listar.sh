#!/bin/sh
# Testa o comando diagramas-listar em repositórios de exemplo.
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/diagramas-listar"
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado "%s", obtido "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
g() { git -C "$repo" -c user.name=Teste -c user.email=teste@example.com "$@"; }
diagrama() { # caminho a partir de documentacoes/diagramas/, linha Descreve (sem o rótulo) e data
  mkdir -p "$repo/documentacoes/diagramas/$(dirname "$1")"
  printf '# Título\n\n- **Tipo:** processo\n- **Descreve:** %s\n- **Última conferência:** %s\n' "$2" "$3" >"$repo/documentacoes/diagramas/$1"
}
gravar() { g add -A; g commit -q -m "$1"; }
novo() { repo="$dir/$1"; mkdir -p "$repo"; g init -q -b main; }
# muda os arquivos dados numa branch nova, a partir da main
mudar() {
  g switch -q -C "$1" main; shift
  for arquivo in "$@"; do mkdir -p "$(dirname "$repo/$arquivo")"; echo mudou >>"$repo/$arquivo"; done
  gravar mudanca
}
lista() { (cd "$repo" && sh "$cmd" "$@" 2>"$dir/erro"); }
nomes() { lista "$@" | cut -f1 | sed 's|^documentacoes/diagramas/||' | tr '\n' ' '; }

novo comum
mkdir -p "$repo/codigo/pasta" "$repo/outros"
echo a >"$repo/codigo/a.sh"; echo b >"$repo/codigo/pasta/b.sh"; echo c >"$repo/outros/ação.md"; echo d >"$repo/solto.txt"
# shellcheck disable=SC2016 # as crases fazem parte da linha
{
  diagrama contexto/arquivo.md '`outros/x.md`, `codigo/a.sh`' 2026-01-01
  diagrama processos/pasta.md '`codigo/pasta/`' 2026-01-02
  diagrama processos/pasta-sem-barra.md '`codigo/pasta`' 2026-01-03
  diagrama dados/acento.md '`outros/ação.md`' 2026-01-04
  diagrama estados/raiz.md '`codigo/`, `codigo/pasta/b.sh`, `outros/`' 2026-01-05
  printf '# Índice\n\n- **Descreve:** `codigo/`\n' >"$repo/documentacoes/diagramas/README.md"
}
gravar inicio

mudar arquivo codigo/a.sh
confere "$(nomes --base main)" "contexto/arquivo.md estados/raiz.md " "arquivo citado, na segunda posição, e a pasta que o contém; o índice fica de fora"
confere "$(lista --base main | head -n 1)" "$(printf 'documentacoes/diagramas/contexto/arquivo.md\tconferido em 2026-01-01\tcita codigo/a.sh')" "a linha traz o caminho, a data e o que o diagrama cita"

mudar pasta codigo/pasta/b.sh
confere "$(nomes --base main)" "estados/raiz.md processos/pasta-sem-barra.md processos/pasta.md " "pasta citada, com e sem a barra no fim"
confere "$(lista --base main | head -n 1 | cut -f3)" "cita codigo/, codigo/pasta/b.sh" "a linha traz todos os caminhos que o diagrama cita e a mudança toca"

mudar dois codigo/pasta/b.sh codigo/pasta/c.sh
confere "$(lista --base main | tail -n 1 | cut -f3)" "cita codigo/pasta/" "dois arquivos mudados na mesma pasta: ela aparece uma vez"

mudar parecido codigo/a.sh.bak codigo/pasta-nova/b.sh codigos/a.sh sub/codigo/a.sh sub/codigo/pasta/b.sh
confere "$(nomes --base main)" "estados/raiz.md " "caminho só parecido não vale (sufixo, começo da pasta e pasta de mesmo nome em outro lugar)"

mudar acento outros/ação.md
confere "$(nomes --base main)" "dados/acento.md estados/raiz.md " "caminho com acento"

mudar nada solto.txt
confere "$(nomes --base main)" "" "arquivo que nenhum diagrama cita: lista vazia"
s=0; lista --base main >/dev/null || s=$?
confere "$s" 0 "lista vazia sai com 0"
confere "$(cat "$dir/erro")" "nenhum diagrama tocado" "a lista vazia é dita na saída de erro"

g switch -q -C diagrama main
alvo="$repo/documentacoes/diagramas/contexto/arquivo.md"
sed 's/# Título/# Outro título/; s/2026-01-01/2026-02-01/' "$alvo" >"$dir/t"; cp "$dir/t" "$alvo"
gravar mudanca
confere "$(lista --base main)" "$(printf 'documentacoes/diagramas/contexto/arquivo.md\tconferido em 2026-02-01\tmudou na branch')" "diagrama mudado, com a data da branch"
echo mudou >>"$repo/codigo/a.sh"; gravar mais
confere "$(lista --base main | head -n 1 | cut -f3)" "mudou na branch; cita codigo/a.sh" "diagrama mudado que também cita o que mudou"

g switch -q -C sem-crases main
# shellcheck disable=SC2016 # as crases fazem parte da linha
diagrama dados/organização.md 'codigo/a.sh, `solto.txt`' 2026-01-06; diagrama dados/sem-crases.md 'codigo/a.sh' 2026-01-07
echo desenho >"$repo/documentacoes/diagramas/dados/figura.svg"; gravar diagramas
confere "$(nomes --base main)" "dados/organização.md dados/sem-crases.md " "diagrama novo, com acento no nome; o arquivo que não é .md fica de fora"
g switch -q -C sem-crases-2; echo mudou >>"$repo/codigo/a.sh"; gravar mudanca
confere "$(nomes --base sem-crases)" "contexto/arquivo.md estados/raiz.md " "caminho fora de crases não conta"
lista --base sem-crases >/dev/null
confere "$(cat "$dir/erro")" 'aviso: documentacoes/diagramas/dados/sem-crases.md não tem caminho entre crases na linha "Descreve:", e só aparece aqui quando ele mesmo muda' "linha Descreve sem crases é avisada"

g switch -q -C parecidos main
# shellcheck disable=SC2016 # as crases fazem parte da linha
diagrama dados/repetido.md '`solto.txt`' 2026-01-08
# shellcheck disable=SC2016
printf -- '- **Descreve:** `codigo/a.sh`\n- **Última conferência:** 2025-01-01\n' >>"$repo/documentacoes/diagramas/dados/repetido.md"
# shellcheck disable=SC2016
diagrama dados/barras.md '`outros//`' 2026-01-09
gravar diagramas
mudar_de() { g switch -q -C "$2" "$1"; mkdir -p "$(dirname "$repo/$3")"; echo mudou >>"$repo/$3"; gravar mudanca; }
mudar_de parecidos p1 modelos/documentacoes/diagramas/contexto/arquivo.md
confere "$(nomes --base parecidos)" "" "arquivo com o caminho do diagrama no fim, dentro de outra pasta, não é o diagrama"
mudar_de parecidos p2 documentacoes/diagramas/contexto/arquivoXmd
confere "$(nomes --base parecidos)" "" "o ponto do nome do diagrama não vale por qualquer letra"
mudar_de parecidos p3 solto.txt
confere "$(lista --base parecidos)" "$(printf 'documentacoes/diagramas/dados/repetido.md\tconferido em 2026-01-08\tcita solto.txt')" "linha repetida no arquivo: valem a primeira data e o primeiro Descreve"
mudar_de parecidos p4 codigo/a.sh
confere "$(nomes --base parecidos)" "contexto/arquivo.md estados/raiz.md " "o segundo Descreve não conta"
mudar_de parecidos p5 outros/ação.md
confere "$(nomes --base parecidos)" "dados/acento.md dados/barras.md estados/raiz.md " "pasta citada com duas barras no fim"

g switch -q -C renomeado main; g mv codigo/a.sh solto.sh; gravar renomeia
confere "$(nomes --base main)" "contexto/arquivo.md estados/raiz.md " "arquivo citado que mudou de lugar"
g switch -q -C apagado main; g rm -q documentacoes/diagramas/contexto/arquivo.md codigo/a.sh; gravar apaga
confere "$(nomes --base main)" "estados/raiz.md " "arquivo citado apagado conta, e o diagrama apagado na branch não"

g switch -q main; echo d >>"$repo/codigo/a.sh"; gravar "a main andou"
g switch -q nada
confere "$(nomes --base main)" "" "o que só a branch de destino mudou não conta"
aviso="aviso: há mudança fora de commit, e ela não conta"
saida_de() { s=0; lista "$@" >"$dir/saida" || s=$?; printf '%s|%s|%s' "$s" "$(cat "$dir/saida")" "$(cat "$dir/erro")"; }
so_o_vazio="0||nenhum diagrama tocado"
com_aviso=$(printf '0||%s\nnenhum diagrama tocado' "$aviso")
confere "$(saida_de --base main)" "$so_o_vazio" "com tudo em commit, não há aviso"
echo solto >>"$repo/codigo/pasta/b.sh"
confere "$(saida_de --base main)" "$com_aviso" "mudança fora de commit não conta, e é avisada"
confere "$(saida_de --base main --ate nada)" "$com_aviso" "--ate com o nome da branch em uso também avisa"
confere "$(saida_de --base main --ate nada~1)" "$so_o_vazio" "--ate que aponta outro commit não avisa"
g add codigo/pasta/b.sh
confere "$(saida_de --base main)" "$com_aviso" "mudança já no git add, mas fora de commit, é avisada"
g reset -q --hard
echo novo >"$repo/codigo/novo.sh"
confere "$(saida_de --base main)" "$com_aviso" "arquivo novo ainda não rastreado é avisado"
g config status.showUntrackedFiles no
confere "$(saida_de --base main)" "$com_aviso" "arquivo novo é avisado mesmo com o git configurado para não mostrá-lo"
g config --unset status.showUntrackedFiles
repo_inteiro=$repo; repo="$repo/outros"
confere "$(saida_de --base main)" "$com_aviso" "de dentro de uma subpasta, a mudança de outra pasta é avisada"
repo=$repo_inteiro
rm "$repo/codigo/novo.sh"
g switch -q arquivo; lista --base main >"$dir/limpa"; echo solto >>"$repo/solto.txt"
confere "$(saida_de --base main)" "0|$(cat "$dir/limpa")|$aviso" "com diagrama tocado, o aviso não muda a lista"
g checkout -q -- solto.txt; g switch -q nada

confere "$(nomes --base main --ate pasta)" "estados/raiz.md processos/pasta-sem-barra.md processos/pasta.md " "--ate lê outra branch, sem trocar a que está em uso"
confere "$(lista --base main --ate diagrama | head -n 1 | cut -f2)" "conferido em 2026-02-01" "--ate lê os diagramas da outra branch, e não os da pasta"
confere "$(nomes --base main --ate sem-crases)" "dados/organização.md dados/sem-crases.md " "--ate traz o diagrama que só existe na outra branch"
repo_inteiro=$repo; repo="$repo/codigo"
confere "$(nomes --base main --ate pasta)" "estados/raiz.md processos/pasta-sem-barra.md processos/pasta.md " "de dentro de uma subpasta, a lista é a mesma"
g config diff.relative true
confere "$(nomes --base main --ate pasta)" "estados/raiz.md processos/pasta-sem-barra.md processos/pasta.md " "de dentro de uma subpasta, com diff.relative ligado"
repo=$repo_inteiro
g config --unset diff.relative

g switch -q -C sem-descreve main; printf '# Título\n' >"$repo/documentacoes/diagramas/dados/novo.md"; gravar novo
confere "$(lista --base main)" "$(printf 'documentacoes/diagramas/dados/novo.md\tsem data de conferência\tmudou na branch')" "diagrama sem data"
lista --base main >/dev/null
confere "$(cat "$dir/erro")" 'aviso: documentacoes/diagramas/dados/novo.md não tem caminho entre crases na linha "Descreve:", e só aparece aqui quando ele mesmo muda' "diagrama sem a linha Descreve é avisado"

erro_de() { s=0; lista "$@" >"$dir/saida" || s=$?; printf '%s|%s|%s' "$s" "$(cat "$dir/saida")" "$(head -n 1 "$dir/erro")"; }
confere "$(erro_de --base nao-existe)" "2||erro: branch ou commit não encontrado: nao-existe" "branch de destino que não existe"
confere "$(erro_de --base main --ate nao-existe)" "2||erro: branch ou commit não encontrado: nao-existe" "--ate que não existe"
confere "$(erro_de)" "2||erro: informe --base, a branch de destino do PR" "sem --base"
confere "$(erro_de --base)" "2||erro: a opção --base precisa de um valor" "--base sem valor"
confere "$(erro_de --base main --ate "")" "2||erro: a opção --ate precisa de um valor" "--ate vazio"
confere "$(erro_de --outra)" "2||erro: opção desconhecida: --outra" "opção desconhecida"
g switch -q -C arvore main
confere "$(erro_de --base 'main^{tree}')" "2||erro: branch ou commit não encontrado: main^{tree}" "--base que não é commit"
g checkout -q --orphan avulsa; echo x >"$repo/x"; gravar avulsa
confere "$(erro_de --base main)" "2||erro: não consegui comparar main com HEAD" "branches sem história em comum"

novo sem-pasta; echo a >"$repo/a"; gravar inicio; mudar x a
confere "$(erro_de --base main)" "0||o repositório não tem documentacoes/diagramas/" "repositório sem a pasta de diagramas"

repo="$dir/fora"; mkdir -p "$repo"
confere "$(GIT_CEILING_DIRECTORIES="$dir"; export GIT_CEILING_DIRECTORIES; erro_de --base main)" "2||erro: rode dentro de um repositório git" "fora de um repositório"

# a falha do git no meio da leitura não vira lista vazia
repo="$dir/comum"; g switch -q arquivo
mkdir -p "$dir/bin"
real=$(command -v git)
cat >"$dir/bin/git" <<FIM_GIT
#!/bin/sh
for a in "\$@"; do [ "\$a" != "\${FALHA:-}" ] || exit 128; done
exec "$real" "\$@"
FIM_GIT
chmod +x "$dir/bin/git"
com_falha() { s=0; (cd "$repo" && FALHA=$1 PATH="$dir/bin:$PATH" sh "$cmd" --base main >"$dir/saida" 2>"$dir/erro") || s=$?; printf '%s|%s|%s' "$s" "$(cat "$dir/saida")" "$(cat "$dir/erro")"; }
confere "$(com_falha ls-tree)" "2||erro: não consegui listar os diagramas de HEAD" "git ls-tree com falha"
com_falha status >"$dir/resultado"
confere "$(cat "$dir/erro")" "aviso: não consegui ver se há mudança fora de commit" "git status com falha é avisado"
confere "$(cut -d'|' -f1 "$dir/resultado" | head -n 1)$(cut -f1 "$dir/saida" | head -n 1)" "0documentacoes/diagramas/contexto/arquivo.md" "git status com falha não muda a lista nem o código de saída"
confere "$(com_falha show)" "2||erro: não consegui ler documentacoes/diagramas/contexto/arquivo.md" "git show com falha"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
