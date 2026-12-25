#!/bin/sh
# Testes do conferir-versao-do-plugin.sh e do bloco da skill github-mesclar-pr que atualiza o número do
# plugin ao fechar a versão: o bloco é extraído do SKILL.md e rodado num repositório de mentira.
# Uso: sh testes/unitarios/testar-conferir-versao-do-plugin.sh
set -u
raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-versao-do-plugin.sh"
skill="$raiz/codigos-fontes/plugins/base/skills/github-mesclar-pr/SKILL.md"
command -v jq >/dev/null 2>&1 || { echo "aviso: jq não encontrado; teste pulado"; exit 0; }
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
repo="$tmp/com espaço"
loja="$repo/.claude-plugin/marketplace.json"
manifesto="$repo/plugins/base/.claude-plugin/plugin.json"

montar() { # tudo na 1.2.0, a última fechada; a 1.1.0 vem depois dela
  rm -rf "$repo"
  mkdir -p "$repo/.claude-plugin" "$repo/plugins/base/.claude-plugin"
  printf '%s\n' '# Histórico' '' '## [Não lançado]' '' '### Corrigido' '- corrige algo' '' \
    '## [1.2.0] · Tema - 2026-02-01' '' '- item' '' '## [1.1.0] · Outro - 2026-01-01' '' '- item' >"$repo/CHANGELOG.md"
  printf '%s\n' '{' '  "name": "loja",' '  "plugins": [' '    {' '      "name": "base",' '      "source": "./plugins/base",' \
    '      "version": "1.2.0"' '    }' '  ],' '  "metadata": {' '    "version": "1.2.0"' '  }' '}' >"$loja"
  printf '%s\n' '{' '  "name": "base",' '  "version": "1.2.0",' '  "description": "ação da versão 1.2.0"' '}' >"$manifesto"
}
trocar() { jq "$2" "$1" >"$tmp/t" && cat "$tmp/t" >"$1"; }
caso() { # status, trecho esperado na saída e descrição
  saida=$(sh "$cmd" "$repo" 2>&1)
  confere $? "$1" "$3: status"
  case "$saida" in *"$2"*) confere 1 1 "$3: mensagem" ;; *) confere "$saida" "$2" "$3: mensagem" ;; esac
}

montar
confere "$(sh "$cmd" "$repo" 2>&1; echo $?)" 0 "tudo na última versão fechada passa, sem saída"
sed 's/^## \[1\.2\.0\].*/## [1.3.0] · Novo - 2026-03-01/' "$repo/CHANGELOG.md" >"$tmp/t" && cat "$tmp/t" >"$repo/CHANGELOG.md"
caso 1 "é a 1.3.0" "versão fechada com o plugin no número anterior"
confere "$(sh "$cmd" "$repo" | wc -l | tr -d ' ')" 3 "acusa os três lugares"
montar; trocar "$manifesto" '.version = "1.1.0"'
caso 1 "plugins/base/.claude-plugin/plugin.json: versão 1.1.0" "só o plugin.json atrasado"
montar; trocar "$loja" '.plugins[0].version = "1.1.0"'
caso 1 "(plugin base): versão 1.1.0" "só a entrada do marketplace atrasada"
montar; trocar "$loja" '.metadata.version = "1.1.0"'
caso 1 "(metadata): versão 1.1.0" "só o metadata atrasado"
montar; trocar "$loja" 'del(.metadata.version)'
caso 1 "(metadata): versão null" "metadata sem versão"
montar; trocar "$manifesto" '.version = "1.3.0"'
caso 1 "versão 1.3.0" "plugin adiantado, sem a versão fechada"
externo='.plugins = [{"name": "outro", "source": {"source": "github", "repo": "dono/outro"}, "version": "9.9.9"}] + .plugins'
montar; trocar "$loja" "$externo"
confere "$(sh "$cmd" "$repo" 2>&1; echo $?)" 0 "plugin de outro repositório fica de fora"
montar; rm "$manifesto"
caso 2 "não foi possível ler" "plugin.json ausente"
montar; echo '{' >"$loja"
caso 2 "não foi possível ler" "marketplace.json inválido"
montar; trocar "$loja" '.plugins = []'
caso 2 "nenhum plugin" "marketplace sem plugin"
montar; rm "$repo/CHANGELOG.md"
caso 2 "não foi possível ler CHANGELOG.md" "sem CHANGELOG"
montar; echo '## [Não lançado]' >"$repo/CHANGELOG.md"
caso 2 "nenhuma versão fechada" "CHANGELOG sem versão fechada"

# o bloco sh da skill que atualiza o número, rodado depois do changelog-versao, como a skill manda
sed -n '/^[0-9]*\. \*\*Fechar a versão no último PR/,/^## /p' "$skill" |
  awk '/^ *```sh$/ { dentro = 1; bloco = ""; next } /^ *```$/ { if (dentro && bloco ~ /marketplace\.json/) { printf "%s", bloco; exit } dentro = 0 } dentro { bloco = bloco $0 "\n" }' >"$tmp/bloco.sh"
if [ -s "$tmp/bloco.sh" ]; then
  fechar() { (cd "$repo" && sh "$raiz/codigos-fontes/plugins/base/bin/changelog-versao" --fechar "$1" --tema Novo >/dev/null && sh "$tmp/bloco.sh"); }
  montar; cp "$loja" "$tmp/loja"; cp "$manifesto" "$tmp/manifesto"
  fechar v1.3.0 >/dev/null 2>&1; confere $? 0 "bloco da skill: status"
  caso 0 "" "bloco da skill: o plugin fica na versão fechada"
  sed 's/"version": "1\.2\.0"/"version": "1.3.0"/' "$tmp/loja" | cmp -s - "$loja"; confere $? 0 "bloco da skill: só o número muda no marketplace.json"
  sed 's/"version": "1\.2\.0"/"version": "1.3.0"/' "$tmp/manifesto" | cmp -s - "$manifesto"; confere $? 0 "bloco da skill: só o número muda no plugin.json"
  montar; trocar "$loja" 'del(.metadata)'
  fechar v1.3.0 >/dev/null 2>&1
  confere "$(jq -c .metadata "$loja")" null "bloco da skill: não cria o campo que não existe"
  montar; echo '{' >"$manifesto"
  saida=$(fechar v1.3.0 2>&1); confere $? 1 "bloco da skill: arquivo que o jq não lê para com erro"
  case "$saida" in *"não foi atualizado em ./plugins/base/"*) confere 1 1 "bloco da skill: diz qual arquivo falhou" ;; *) confere "$saida" aviso "bloco da skill: diz qual arquivo falhou" ;; esac
  confere "$(cat "$manifesto")" "{" "bloco da skill: arquivo que o jq não lê fica como estava"
  montar; trocar "$loja" "$externo"
  fechar v1.3.0 >/dev/null 2>&1
  confere "$(jq -r '[.plugins[].version] | join(" ")' "$loja")" "9.9.9 1.3.0" "bloco da skill: não muda o plugin de outro repositório"
  caso 0 "" "bloco da skill: atualiza o plugin do repositório que vem depois do de outro"
  montar
  fechar v1.1.5 >/dev/null 2>&1; confere $? 0 "bloco da skill: versão menor que a última: status"
  caso 0 "" "bloco da skill: versão menor que a última não rebaixa o plugin"
  montar; echo '## [Não lançado]' >"$repo/CHANGELOG.md"; cp "$loja" "$tmp/loja"
  if (cd "$repo" && sh "$tmp/bloco.sh") >/dev/null 2>&1; then situacao=seguiu; elif cmp -s "$tmp/loja" "$loja"; then situacao=parou; else situacao="mudou o arquivo"; fi
  confere "$situacao" parou "bloco da skill: sem versão fechada, para sem mudar nada"
  montar; rm -r "$repo/.claude-plugin"
  confere "$(fechar v1.3.0 2>&1; echo $?)" 0 "bloco da skill: repositório sem plugin não muda nem falha"
else
  confere vazio bloco "a github-mesclar-pr atualiza o número do plugin ao fechar a versão"
fi

[ "$falhas" -eq 0 ] || { echo "$falhas caso(s) falharam"; exit 1; }
echo "Todos os casos passaram"
