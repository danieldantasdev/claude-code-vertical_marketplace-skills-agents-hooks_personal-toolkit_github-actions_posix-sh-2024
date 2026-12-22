#!/bin/sh
# Testa o adotar-arquivos.sh com um kit de verdade (montar-kit.sh) e repositórios temporários:
# tipo, plano, cópia sem sobrescrever, substituição pedida e o risco de release do publicar.yml.
# Uso: sh testes/unitarios/testar-adotar-arquivos.sh
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
skills="$raiz/codigos-fontes/plugins/base/skills"
adotar="$skills/github-adotar-repositorio/adotar-arquivos.sh"
montar="$skills/github-criar-repositorio/montar-kit.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
# Os repositórios temporários não herdam a configuração do git da máquina
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_NOSYSTEM=1
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
roda() { sh "$adotar" "$@" 2>"$tmp/erro"; }
sai() { if roda "$@" >/dev/null; then echo 0; else echo 1; fi; }
novo() { rm -rf "${tmp:?}/$1"; mkdir -p "$tmp/$1"; printf '%s\n' "$tmp/$1"; }
estado() { awk -F '\t' -v c="$2" '$2 == c { print $1 ($3 == c ? "" : ":" $3) }' "$1"; }
quantos() { grep -c "^$2	" "$1" || true; }

kit="$tmp/kit"
sh "$montar" --destino "$kit" --licenca agpl-3.0 --nome loja --descricao "uma loja" >/dev/null
livro="$tmp/kit-livro"
sh "$montar" --destino "$livro" --tipo livro/quarto --licenca reservados --nome livro --descricao "um livro" >/dev/null

# tipo
r=$(novo vazio)
confere "$(roda tipo "$r")" "" "repositório sem indício: nenhum tipo"
r=$(novo dotnet); mkdir -p "$r/src"; : >"$r/src/Loja.csproj"; mkdir -p "$r/node_modules/x"; : >"$r/node_modules/x/package.json"
confere "$(roda tipo "$r")" backend/dotnet "csproj: dotnet, e o package.json de node_modules não conta"
: >"$r/package.json"
confere "$(roda tipo "$r" | tr '\n' ' ')" "backend/dotnet frontend/node " "dois indícios: os dois tipos"
r=$(novo quarto); printf 'project:\n  type: book\n' >"$r/_quarto.yml"
confere "$(roda tipo "$r")" livro/quarto "_quarto.yml de livro"
r=$(novo site); printf 'project:\n  type: website\n' >"$r/_quarto.yml"
confere "$(roda tipo "$r")" "" "_quarto.yml de site não é livro"

# repositório vazio: tudo em criar; rodar de novo: tudo igual
r=$(novo limpo)
roda plano "$r" "$kit" >"$tmp/p1"
confere "$(grep -vc '^criar	' "$tmp/p1" || true)" 0 "repositório vazio: tudo em criar"
# shellcheck disable=SC2046 # os caminhos do kit não têm espaço
roda criar "$r" "$kit" $(cut -f2 "$tmp/p1") >/dev/null
confere "$([ -x "$r/.githooks/pre-push" ] && echo sim || echo não)" sim "o pre-push mantém a permissão de execução"
roda plano "$r" "$kit" >"$tmp/p2"
confere "$(grep -vc '^igual	' "$tmp/p2" || true)" 0 "segunda execução: nada a criar nem a perguntar"

# arquivos que já existem, inclusive com outra grafia
r=$(novo antigo); mkdir -p "$r/docs" "$r/.github"
printf 'minha licença\n' >"$r/LICENSE.md"
printf 'meu leia-me\n' >"$r/readme.MD"
printf 'bin/\n' >"$r/.gitignore"
printf 'contribua\n' >"$r/docs/CONTRIBUTING.md"
printf 'modelo\n' >"$r/.github/PULL_REQUEST_TEMPLATE.md"
printf 'ajuda\n' >"$r/docs/README.md"
cp "$kit/SECURITY.md" "$r/SECURITY.md"
roda plano "$r" "$kit" >"$tmp/p3"
confere "$(estado "$tmp/p3" LICENSE)" difere:LICENSE.md "LICENSE.md faz o papel da LICENSE"
confere "$(estado "$tmp/p3" README.md)" difere:readme.MD "readme.MD faz o papel do README, e o de docs/ não"
confere "$(estado "$tmp/p3" CONTRIBUTING.md)" difere:docs/CONTRIBUTING.md "CONTRIBUTING em docs/"
confere "$(estado "$tmp/p3" .github/pull_request_template.md)" difere:.github/PULL_REQUEST_TEMPLATE.md "modelo de PR em maiúsculas"
confere "$(estado "$tmp/p3" .gitignore)" difere ".gitignore diferente"
confere "$(estado "$tmp/p3" SECURITY.md)" igual "arquivo igual ao do kit"
confere "$(estado "$tmp/p3" SUPPORT.md)" criar "arquivo que falta"

# criar nunca sobrescreve, e a recusa não copia nada
confere "$(sai criar "$r" "$kit" SUPPORT.md .gitignore)" 1 "criar recusa arquivo que difere"
confere "$([ -e "$r/SUPPORT.md" ] && echo sim || echo não)" não "com recusa, nem o outro é copiado"
confere "$(cat "$r/.gitignore")" bin/ "o .gitignore continua"
confere "$(sai criar "$r" "$kit" LICENSE)" 1 "criar recusa a segunda licença"
confere "$(sai substituir "$r" "$kit" SUPPORT.md)" 1 "substituir recusa arquivo que falta"
printf 'x\n' >"$tmp/fora.md"
confere "$(sai criar "$r" "$kit" ../fora.md)" 1 "caminho que sai do kit é recusado, mesmo existindo"
confere "$(sai criar "$r" "$kit" ./LICENSE)" 1 "./LICENSE não contorna a licença que já existe"
roda substituir "$r" "$kit" LICENSE >/dev/null
confere "$(cmp -s "$kit/LICENSE" "$r/LICENSE.md" && echo sim || echo não)" sim "substituir troca o arquivo no nome que ele já tinha"
confere "$(find "$r" -maxdepth 1 -iname 'license*' | wc -l | tr -d ' ')" 1 "continua uma licença só"

# bloqueados: link, pasta no lugar de arquivo e ADR001 próprio
r=$(novo barrado); mkdir -p "$r/documentacoes/registros-de-decisao-de-arquitetura" "$r/SUPPORT.md" "$tmp/fora"
: >"$r/documentacoes/registros-de-decisao-de-arquitetura/ADR001-usa-postgres.md"
ln -s "$tmp/fora" "$r/.github"
ln -s "$tmp/fora/alvo" "$r/.gitignore"
roda plano "$r" "$kit" >"$tmp/p4"
confere "$(estado "$tmp/p4" .github/CODEOWNERS)" bloqueado "pasta que é link"
confere "$(estado "$tmp/p4" .gitignore)" bloqueado "arquivo que é link quebrado"
confere "$(estado "$tmp/p4" SUPPORT.md)" bloqueado "pasta com o nome do arquivo"
confere "$(estado "$tmp/p4" documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md | cut -d: -f1)" bloqueado "ADR001 que já existe"
confere "$(sai criar "$r" "$kit" .github/CODEOWNERS)" 1 "não grava através de link"
printf 'meu\n' >"$tmp/fora/meu"; ln -s "$tmp/fora/meu" "$r/SUPPORT.md/SUPPORT.md"
confere "$(sai criar "$r" "$kit" SUPPORT.md)" 1 "criar recusa pasta no lugar"
confere "$(cat "$tmp/fora/meu")" meu "arquivo de fora continua como estava"
confere "$(find "$tmp/fora" -type f | wc -l | tr -d ' ')" 1 "nada novo fora do repositório"

# outras grafias, caminho com espaço, data diferente e arquivo ignorado
r=$(novo "com espaco"); printf 'a\n' >"$r/LICENSE-MIT"; printf 'n\n' >"$r/README"; printf 'm\n' >"$r/README.md"
sed 's/[0-9]\{4\}-[0-9]\{2\}-[0-9]\{2\}/2020-01-02/' "$kit/documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md" >"$tmp/adr"
mkdir -p "$r/documentacoes/registros-de-decisao-de-arquitetura" "$r/.claude"
cp "$tmp/adr" "$r/documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md"
git -C "$r" init -q; printf '.claude/\n' >"$r/.gitignore"; printf '{}\n' >"$r/.claude/settings.json"
roda plano "$r" "$kit" >"$tmp/p6"
confere "$(estado "$tmp/p6" LICENSE)" difere:LICENSE-MIT "LICENSE-MIT é uma licença"
confere "$(estado "$tmp/p6" README.md)" difere "o nome exato vale antes das outras grafias"
confere "$(estado "$tmp/p6" documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md)" igual "diferença só de data conta como igual"
confere "$(estado "$tmp/p6" .claude/settings.json)" bloqueado "arquivo ignorado pelo git"
confere "$(sai substituir "$r" "$kit" .claude/settings.json)" 1 "arquivo ignorado não é substituído"
confere "$(sai criar "$r" "$kit" SUPPORT.md)" 0 "copia em caminho com espaço"
ln -s "$r" "$tmp/atalho"; : >"$r/package.json"
confere "$(roda tipo "$tmp/atalho")" frontend/node "repositório acessado por link"

r=$(novo pastas); mkdir "$r/license" "$r/support"
roda plano "$r" "$kit" >"$tmp/p9"
confere "$(estado "$tmp/p9" LICENSE | cut -d: -f1)" bloqueado "pasta license/ no lugar do LICENSE"
confere "$(estado "$tmp/p9" SUPPORT.md)" criar "pasta support/ não é o SUPPORT.md"
confere "$(sai criar "$r" "$kit" LICENSE)" 1 "nada é gravado dentro de license/"

# livro fora de codigos-fontes/: o projeto Quarto e os workflows de livro do kit não entram
r=$(novo livro-na-raiz); printf 'project:\n  type: book\n' >"$r/_quarto.yml"
roda plano "$r" "$livro" >"$tmp/p7"
confere "$(estado "$tmp/p7" codigos-fontes/_quarto.yml)" "" "sem _quarto.yml em codigos-fontes/, o do kit não entra"
confere "$(estado "$tmp/p7" .github/workflows/publicar.yml)" bloqueado "o publicar de livro fica bloqueado"
confere "$(estado "$tmp/p7" .github/workflows/livro.yml)" bloqueado "o livro.yml fica bloqueado"
r=$(novo livro-no-lugar); mkdir -p "$r/codigos-fontes"; printf 'meu\n' >"$r/codigos-fontes/_quarto.yml"
roda plano "$r" "$livro" >"$tmp/p8"
confere "$(estado "$tmp/p8" codigos-fontes/_quarto.yml) $(estado "$tmp/p8" .github/workflows/livro.yml)" "difere criar" "livro em codigos-fontes/: os dois entram"

# livro: o conteúdo de exemplo fica de fora; o que configura o livro entra
r=$(novo livro-antigo); mkdir -p "$r/codigos-fontes"; printf 'meu\n' >"$r/codigos-fontes/_quarto.yml"
roda plano "$r" "$livro" >"$tmp/p5"
confere "$(grep -c '	codigos-fontes/\(index\|referencias\|capitulos\)' "$tmp/p5" || true)" 0 "livro: sem capítulos de exemplo"
confere "$(estado "$tmp/p5" codigos-fontes/templates/ajustar-epub.sh)" criar "livro: o ajustar-epub.sh entra"
confere "$(quantos "$tmp/p5" bloqueado)" 0 "livro: nada bloqueado"

# publicar: o merge criaria a tag da última versão do CHANGELOG?
r=$(novo versao); git -C "$r" init -q -b main
confere "$(roda publicar "$r")" "sem risco" "sem CHANGELOG"
printf '## [Não lançado]\n' >"$r/CHANGELOG.md"
confere "$(roda publicar "$r")" "sem risco" "CHANGELOG sem versão fechada"
printf '## [Não lançado]\n\n## [1.4.0] - 2025-03-10\n\n## [1.3.0] - 2025-01-01\n' >"$r/CHANGELOG.md"
confere "$(roda publicar "$r")" "risco v1.4.0" "versão sem tag"
git -C "$r" commit -q --allow-empty -m a
git -C "$r" tag v1.4.01
confere "$(roda publicar "$r")" "risco v1.4.0" "tag parecida não conta"
git -C "$r" tag -a -m v v1.4.0
confere "$(roda publicar "$r")" "sem risco" "versão com tag anotada"
git -C "$r" remote add origin "$tmp/nao-existe"
confere "$(sai publicar "$r")" 1 "origin ilegível: erro, e não \"sem risco\""
git init -q --bare "$tmp/remoto.git"; git -C "$r" remote set-url origin "$tmp/remoto.git"
confere "$(roda publicar "$r")" "risco v1.4.0" "a tag que vale é a do origin"
git -C "$r" push -q origin v1.4.0
confere "$(roda publicar "$r")" "sem risco" "tag no origin"

confere "$(sai plano "$r" "$tmp/vazio")" 1 "kit que não foi montado: erro"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
