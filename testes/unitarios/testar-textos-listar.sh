#!/bin/sh
# Testa o comando textos-listar em repositórios de exemplo.
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/plugins/base/bin/textos-listar"
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado "%s", obtido "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
g() { git -C "$repo" -c user.name=Teste -c user.email=teste@example.com "$@"; }
gravar() { g add -A; g commit -q -m "$1"; }
novo() { repo="$dir/$1"; mkdir -p "$repo"; g init -q -b main; }
texto() { mkdir -p "$(dirname "$repo/$1")"; printf '%s\n' "$2" >"$repo/$1"; }
# acrescenta uma linha ao arquivo numa branch nova, a partir da main
mudar() { g switch -q -C "$1" main; mkdir -p "$(dirname "$repo/$2")"; printf '%s\n' "$3" >>"$repo/$2"; gravar mudanca; }
lista() { (cd "$repo" && sh "$cmd" "$@" 2>"$dir/erro"); }
caminhos() { lista "$@" | cut -f2 | tr '\n' ' '; }
motivo() { lista --base main | awk -F '\t' -v a="$1" '$2 == a { print $3 }'; }
procurados() { lista "$@" >/dev/null; cat "$dir/erro"; }
linhas() { printf '%s\n' "$@"; }

novo comum
texto p/skills/assar-pao/SKILL.md "name: assar-pao"
texto p/skills/assar-pao/scripts/forno.sh "# usado pela assar-pao"
texto p/skills/assar-pao-doce/SKILL.md "name: assar-pao-doce"
texto p/skills/lavar-louca/SKILL.md "$(linhas 'name: lavar-louca' 'Antes, a assar-pao.')"
texto p/agents/provador.md "name: provador"
texto p/agents/README.md "os agentes"
# shellcheck disable=SC2016 # as crases fazem parte do texto
texto PADROES.md "$(linhas 'Regra.' 'A `assar-pao` vem antes do `provador`.' 'Nada.' 'Outra vez a base:assar-pao, + a assar-pao.')"
texto modelos/CLAUDE.md "use a skill assar-pao"
texto modelos/documentacoes/diagramas/a.md "assar-pao no modelo"
texto modelos/testes/a.sh "# assar-pao no modelo"
texto modelos/CHANGELOG.md "assar-pao no modelo"
texto documentacoes/ação.md "assar-pao — com acento"
texto documentacoes/diagramas/fluxo.md "assar-pao"
texto documentacoes/diagramas-antigos.md "assar-pao"
texto documentacoes/especificacoes/s.md "assar-pao"
texto testes/t.sh "# assar-pao"
texto CHANGELOG.md "- assar-pao"
texto CHANGELOG.md.bak "- assar-pao"
texto parecido.md "$(linhas 'assar-pao-doce' 'nao-assar-pao' 'assar-paozinho' 'assar-pao_2' 'assar-pao2' '_assar-pao' 'xassar-pao' 'Xassar-pao' '2assar-pao' 'assar-paoX' 'Assar-Pao' 'assar pao')"
texto misto.md "assar-pao-doce antes da assar-pao"
texto dobrado.md "assar-paoassar-pao"
texto sem-nome.md "deixe o pão esfriar antes de cortar"
texto longo.md "$(linhas 1 assar-pao 3 4 5 6 7 8 9 assar-pao)"
texto testes-antigos.md "assar-pao"
texto CHANGELOG-md "assar-pao"
printf 'assar-pao\000\001' >"$repo/assar-pao.bin"
gravar inicio

mudar skill p/skills/assar-pao/SKILL.md "Deixe esfriar."
confere "$(caminhos --base main)" "p/skills/assar-pao/SKILL.md CHANGELOG-md CHANGELOG.md.bak PADROES.md documentacoes/ação.md documentacoes/diagramas-antigos.md longo.md misto.md modelos/CHANGELOG.md modelos/CLAUDE.md modelos/documentacoes/diagramas/a.md modelos/testes/a.sh p/skills/lavar-louca/SKILL.md testes-antigos.md CHANGELOG.md documentacoes/diagramas/fluxo.md documentacoes/especificacoes/s.md testes/t.sh " "skill mudada: o arquivo dela, os textos que a citam e, no fim, os de outro passo; nome só parecido, maiúscula, arquivo binário e texto sem o nome ficam de fora"
confere "$(lista --base main | cut -f1 | uniq -c | tr -s ' ' | tr '\n' ';')" " 14 ler; 4 outro passo;" "os dois grupos, sem se misturar; só as pastas da raiz são de outro passo"
confere "$(lista --base main | head -n 1)" "$(printf 'ler\tp/skills/assar-pao/SKILL.md\té assar-pao')" "a linha traz o grupo, o caminho e o motivo; a skill que cita a si mesma não conta, nem o script dela"
confere "$(motivo PADROES.md)" "cita assar-pao (2, 4)" "as linhas da citação, cada uma uma vez, com o nome entre crases, com base: antes e com vírgula depois"
confere "$(motivo longo.md)" "cita assar-pao (2, 10)" "linhas em ordem de número, também com dois algarismos"
confere "$(motivo misto.md)" "cita assar-pao (1)" "o nome parecido antes, na mesma linha, não esconde o certo"
confere "$(motivo documentacoes/ação.md)" "cita assar-pao (1)" "caminho e texto com acento"
confere "$(procurados --base main)" "nomes procurados: assar-pao" "a saída de erro traz os nomes procurados"

mudar script p/skills/assar-pao/scripts/forno.sh "echo quente"
confere "$(procurados --base main)" "nomes procurados: assar-pao" "arquivo da pasta da skill mudado vale como a skill"
mudar copia copia/p/skills/assar-pao/scripts/forno.sh "echo quente"
confere "$(procurados --base main)" "a branch não muda nem cita skill ou agente: a comparação é só a busca pelo assunto" "pasta de mesmo nome em outro lugar não é a da skill"
g switch -q -C falsos main
for falso in p/skills/forno/notas.md p/velha/forno/SKILL.md p/agents/forno.txt p/agents/forno.md.bak p/agents/forno-md; do texto "$falso" "forno forno-md forno.md forno."; done
gravar falsos
confere "$(procurados --base main)" "a branch não muda nem cita skill ou agente: a comparação é só a busca pelo assunto" "arquivo que só parece de skill ou de agente, pela pasta ou pelo nome"
mudar parecida p/skills/assar-pao-doce/SKILL.md "Açúcar."
confere "$(caminhos --base main)" "p/skills/assar-pao-doce/SKILL.md misto.md parecido.md " "skill de nome maior não traz a de nome menor"

mudar agente p/agents/provador.md "Prove a assar-pao."
confere "$(procurados --base main)" "nomes procurados: assar-pao provador" "agente mudado e skill citada na linha nova"
confere "$(motivo p/agents/provador.md)" "é provador; cita assar-pao (2)" "arquivo do agente que também cita outro nome"
confere "$(motivo PADROES.md)" "cita assar-pao (2, 4), provador (2)" "dois nomes no mesmo texto"
confere "$(lista --base main | head -n 3 | cut -f2 | tr '\n' ' ')" "p/agents/provador.md p/skills/assar-pao/SKILL.md CHANGELOG-md " "os arquivos das skills e dos agentes vêm primeiro"

mudar regra PADROES.md "Toda lavar-louca espera."
confere "$(lista --base main)" "$(printf 'ler\tp/skills/lavar-louca/SKILL.md\té lavar-louca\nler\tPADROES.md\tcita lavar-louca (5)')" "skill só citada na linha nova; a citada em linha que não mudou (provador) não conta"
mudar mais PADROES.md "++ lavar-louca"
confere "$(procurados --base main)" "nomes procurados: lavar-louca" "linha nova que começa com ++ não é confundida com o cabeçalho do diff"
mudar leia p/agents/README.md "os agentes de novo"
confere "$(procurados --base main)" "a branch não muda nem cita skill ou agente: a comparação é só a busca pelo assunto" "README da pasta dos agentes não é agente"
mudar junto PADROES.md "$(linhas 'Veja o diff dela.' 'E a lavar-louca.')"
confere "$(procurados --base main)" "nomes procurados: lavar-louca" "a palavra diff no meio de uma linha nova não encerra as linhas novas"
g switch -q -C nova-regra main
echo "Regra sem nome." >>"$repo/PADROES.md"; texto z/a@@lavar-louca.md "Outra."; texto z/lavar-louca.md "Mais uma."; gravar mudanca
confere "$(lista --base main)|$(cat "$dir/erro")" "|a branch não muda nem cita skill ou agente: a comparação é só a busca pelo assunto" "nome só no caminho do arquivo, no cabeçalho do diff, não conta"
g switch -q -C tirada main; sed '4d' "$repo/PADROES.md" >"$dir/t"; cat "$dir/t" >"$repo/PADROES.md"; gravar tira
confere "$(procurados --base main)" "a branch não muda nem cita skill ou agente: a comparação é só a busca pelo assunto" "linha retirada não conta"
s=0; lista --base main >/dev/null || s=$?
confere "$s" 0 "lista vazia sai com 0"

g switch -q -C apagada main; g rm -q -r p/skills/lavar-louca; gravar apaga
texto sobra.md "chame a lavar-louca"; gravar sobra
confere "$(caminhos --base main)" "sobra.md " "skill apagada: aparece quem ainda a cita"
g switch -q -C renomeada main; g mv p/skills/lavar-louca p/skills/secar-louca; gravar renomeia
confere "$(procurados --base main)" "nomes procurados: lavar-louca secar-louca" "skill que mudou de nome: o antigo e o novo"
g switch -q -C movido main; g mv PADROES.md regras.md; gravar move
confere "$(procurados --base main)" "a branch não muda nem cita skill ou agente: a comparação é só a busca pelo assunto" "texto só movido não tem linha nova"
g config diff.renames false
confere "$(procurados --base main)" "a branch não muda nem cita skill ou agente: a comparação é só a busca pelo assunto" "texto só movido, com diff.renames desligado"
g config --unset diff.renames
g switch -q -C isolada main; texto p/agents/sozinho.md "name: sozinho"; gravar novo
confere "$(lista --base main)" "$(printf 'ler\tp/agents/sozinho.md\té sozinho')" "agente novo que ninguém cita"
g switch -q -C some main; g rm -q p/agents/provador.md PADROES.md; gravar some
confere "$(lista --base main)|$(cat "$dir/erro")" "|$(linhas 'nomes procurados: provador' 'nenhum texto cita esses nomes')" "agente apagado que ninguém mais cita: a lista vazia é dita"

g switch -q main; printf 'Espere.\n' >>"$repo/p/skills/lavar-louca/SKILL.md"; gravar "a main andou"
g switch -q regra
confere "$(procurados --base main)" "nomes procurados: lavar-louca" "branch atrás da main"
g switch -q parecida
confere "$(procurados --base main)" "nomes procurados: assar-pao-doce" "o que só a branch de destino mudou não conta"
echo "provador" >>"$repo/misto.md"
confere "$(procurados --base main)" "$(linhas 'aviso: há mudança fora de commit, e ela não conta' 'nomes procurados: assar-pao-doce')" "mudança fora de commit é avisada"
confere "$(procurados --base main --ate agente)" "nomes procurados: assar-pao provador" "com --ate, a pasta de trabalho não é lida nem avisada"
g checkout -q -- misto.md; echo "assar-pao-doce" >"$repo/solto.md"
confere "$(procurados --base main | head -n 1)|$(caminhos --base main)" "aviso: há mudança fora de commit, e ela não conta|p/skills/assar-pao-doce/SKILL.md misto.md parecido.md " "arquivo fora de commit é avisado e não conta"
rm "$repo/solto.md"

esperado=$(g switch -q agente; lista --base main)
g switch -q parecida
confere "$(lista --base main --ate agente)" "$esperado" "--ate lê outra branch, sem trocar a que está em uso"
esperado_regra=$(lista --base main --ate regra)
repo_inteiro=$repo; repo="$repo/p"
g config diff.relative true; g config grep.column true; g config color.ui always; g config grep.lineNumber false; g config grep.patternType perl; g config diff.noprefix true; g config diff.external true
confere "$(lista --base main --ate agente)" "$esperado" "de dentro de uma subpasta, com a configuração do git mudada"
confere "$(lista --base main --ate regra)" "$esperado_regra" "a linha nova fora da subpasta também conta"
repo=$repo_inteiro
g switch -q -C antes-do-acento main; texto p/a.md "chame o prova(ção)"; gravar antes
g switch -q -C acento; texto "p/agents/prova(ção).md" "Prove."; gravar novo
confere "$(lista --base antes-do-acento)" "$(printf 'ler\tp/agents/prova(ção).md\té prova(ção)\nler\tp/a.md\tcita prova(ção) (1)')" "nome de agente com acento e parêntese"

erro_de() { s=0; lista "$@" >"$dir/saida" || s=$?; printf '%s|%s|%s' "$s" "$(cat "$dir/saida")" "$(tail -n 1 "$dir/erro")"; }
confere "$(erro_de --base nao-existe)" "2||erro: branch ou commit não encontrado: nao-existe" "branch de destino que não existe"
confere "$(erro_de --base main --ate nao-existe)" "2||erro: branch ou commit não encontrado: nao-existe" "--ate que não existe"
confere "$(erro_de --base 'main^{tree}')" "2||erro: branch ou commit não encontrado: main^{tree}" "--base que não é commit"
confere "$(erro_de)" "2||erro: informe --base, a branch de destino do PR" "sem --base"
confere "$(erro_de --base)" "2||erro: a opção --base precisa de um valor" "--base sem valor"
confere "$(erro_de --base main --ate "")" "2||erro: a opção --ate precisa de um valor" "--ate vazio"
confere "$(erro_de --outra)" "2||erro: opção desconhecida: --outra" "opção desconhecida"
g checkout -q --orphan avulsa; echo x >"$repo/x"; gravar avulsa
confere "$(erro_de --base main)" "2||erro: não consegui comparar main com HEAD" "branches sem história em comum"

# repositório sem skill nem agente próprios, como o de um livro: valem os nomes do plugin
novo livro; texto PADROES.md "Regra."; texto CLAUDE.md "O revisor-de-codigo lê o diff."; gravar inicio
mudar plugin PADROES.md "Antes do PR, o revisor-de-codigo e a github-criar-pr."
confere "$(lista --base main)|$(cat "$dir/erro")" "$(printf 'ler\tCLAUDE.md\tcita revisor-de-codigo (1)\nler\tPADROES.md\tcita github-criar-pr (2), revisor-de-codigo (2)')|nomes procurados: github-criar-pr revisor-de-codigo" "skill e agente do plugin, que não têm arquivo no repositório"
mkdir -p "$dir/so/bin"; cp "$cmd" "$dir/so/bin/"
confere "$(s=0; (cd "$repo" && sh "$dir/so/bin/textos-listar" --base main 2>&1) || s=$?; echo "$s")" "$(printf 'erro: não achei as skills e os agentes do plugin em %s\n2' "$(cd "$dir/so" && pwd)")" "comando copiado para fora do plugin"

repo="$dir/fora"; mkdir -p "$repo"
confere "$(GIT_CEILING_DIRECTORIES="$dir"; export GIT_CEILING_DIRECTORIES; erro_de --base main)" "2||erro: rode dentro de um repositório git" "fora de um repositório"

repo="$dir/comum"; g switch -q agente; mkdir -p "$dir/temporaria" "$dir/so-mktemp"
printf '#!/bin/sh\nexec "%s" -d "%s/XXXXXX"\n' "$(command -v mktemp)" "$dir/temporaria" >"$dir/so-mktemp/mktemp"; chmod +x "$dir/so-mktemp/mktemp"
(cd "$repo" && PATH="$dir/so-mktemp:$PATH" sh "$cmd" --base main >/dev/null 2>&1)
confere "$(ls "$dir/temporaria")" "" "a pasta temporária é apagada no fim"

# a falha de uma ferramenta no meio da leitura não vira lista vazia
repo="$dir/comum"; g switch -q agente
mkdir -p "$dir/bin"
for nome in git awk sort mktemp paste cut; do
  # FALHA é "ferramenta N": falha a chamada de número N, contada nas que têm o argumento ARGUMENTO, se houver
  cat >"$dir/bin/$nome" <<FIM
#!/bin/sh
if [ "\${FALHA%% *}" = $nome ]; then
  conta=\${ARGUMENTO:+nao}
  for a in "\$@"; do [ "\$a" != "\${ARGUMENTO:-}" ] || conta=""; done
  if [ -z "\$conta" ]; then
    echo x >>"$dir/vezes"
    [ "\$(grep -c x "$dir/vezes")" -ne "\${FALHA#* }" ] || exit 128
  fi
fi
exec "$(command -v "$nome")" "\$@"
FIM
  chmod +x "$dir/bin/$nome"
done
com_falha() { # ferramenta, número da chamada e argumento que ela tem
  : >"$dir/vezes"; s=0
  (cd "$repo" && FALHA="$1 $2" ARGUMENTO="${3:-}" PATH="$dir/bin:$PATH" sh "$cmd" --base main >"$dir/saida" 2>"$dir/erro") || s=$?
  printf '%s|%s|%s' "$s" "$(cat "$dir/saida")" "$(tail -n 1 "$dir/erro")"
}
confere "$(com_falha nenhuma 1)" "0|$esperado|nomes procurados: assar-pao provador" "com as ferramentas simuladas e sem falha, a lista é a mesma"
confere "$(com_falha mktemp 1)" "2||erro: não consegui criar a pasta temporária" "mktemp com falha"
confere "$(com_falha git 4 rev-parse)" "2||erro: não consegui ler HEAD" "git rev-parse com falha"
confere "$(com_falha git 1 status)" "2||erro: não consegui ver se há mudança fora de commit" "git status com falha"
confere "$(com_falha git 1 ls-tree)" "2||erro: não consegui listar os arquivos de $(g rev-parse HEAD)" "git ls-tree com falha no commit da branch"
confere "$(com_falha git 2 ls-tree)" "2||erro: não consegui listar os arquivos de $(g merge-base main HEAD)" "git ls-tree com falha no commit de onde a branch saiu"
confere "$(com_falha git 1 --no-renames)" "2||erro: não consegui comparar main com HEAD" "git diff dos nomes com falha"
confere "$(com_falha git 1 --find-renames)" "2||erro: não consegui comparar main com HEAD" "git diff das linhas com falha"
confere "$(com_falha git 1 grep)" "2||erro: não consegui buscar os nomes em HEAD" "git grep com falha"
for vez in 1 2 3 4 5 6; do confere "$(com_falha awk "$vez")" "2||erro: não consegui montar a lista" "awk com falha na chamada $vez"; done
for nome in paste cut; do confere "$(com_falha "$nome" 1)" "2||erro: não consegui montar a lista" "$nome com falha"; done
for vez in 1 2 3; do confere "$(com_falha sort "$vez")" "2||erro: não consegui montar a lista" "sort com falha na chamada $vez"; done

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
