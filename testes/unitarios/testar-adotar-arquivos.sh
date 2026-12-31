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

# pasta do projeto, e o ci.yml que passaria sem testar nada
node="$tmp/kit-node"
sh "$montar" --destino "$node" --tipo frontend/node --licenca reservados --nome app --descricao "um app" >/dev/null
r=$(novo raiz); : >"$r/package.json"
confere "$(roda pasta "$r" frontend/node)" . "projeto na raiz"
roda plano "$r" "$node" >"$tmp/c1"
confere "$(estado "$tmp/c1" .github/workflows/ci.yml)" bloqueado "código na raiz: o ci de codigos-fontes/ fica bloqueado"
confere "$(sai criar "$r" "$node" .github/workflows/ci.yml)" 1 "o ci bloqueado não é copiado"
certo="$tmp/kit-raiz"
sh "$montar" --destino "$certo" --tipo frontend/node --licenca reservados --nome app --descricao "um app" --pasta-ci . >/dev/null
confere "$(grep -c '^ *pasta: "\."$' "$certo/.github/workflows/ci.yml")" 1 "--pasta-ci aponta o ci para a raiz"
roda plano "$r" "$certo" >"$tmp/c2"
confere "$(estado "$tmp/c2" .github/workflows/ci.yml)" criar "com a pasta certa, o ci entra"
r=$(novo no-lugar); mkdir -p "$r/codigos-fontes"; : >"$r/codigos-fontes/package.json"; : >"$r/package.json"
confere "$(roda pasta "$r" frontend/node | tr '\n' ' ')" ". codigos-fontes " "raiz e codigos-fontes/ com projeto: a skill pergunta"
roda plano "$r" "$node" >"$tmp/c3"
confere "$(estado "$tmp/c3" .github/workflows/ci.yml)" criar "projeto em codigos-fontes/: o ci padrão entra"
r=$(novo sub); mkdir -p "$r/minha app"; : >"$r/minha app/package.json"
confere "$(roda pasta "$r" frontend/node)" "minha app" "uma pasta só, com espaço"
sh "$montar" --destino "$tmp/kit-sub" --tipo frontend/node --licenca reservados --nome app --descricao "um app" --pasta-ci "minha app" >/dev/null
roda plano "$r" "$tmp/kit-sub" >"$tmp/c4"
confere "$(estado "$tmp/c4" .github/workflows/ci.yml)" criar "ci apontando para pasta com espaço"
mkdir -p "$r/outra"; : >"$r/outra/package.json"
confere "$(roda pasta "$r" frontend/node | wc -l | tr -d ' ')" 2 "duas pastas: a skill pergunta"
r=$(novo sem-projeto)
confere "$(roda pasta "$r" frontend/node)" "" "sem projeto, sem pasta"
roda plano "$r" "$node" >"$tmp/c5"
confere "$(estado "$tmp/c5" .github/workflows/ci.yml)" criar "sem projeto, o ci padrão entra"
r=$(novo solucao); mkdir -p "$r/src/Loja"; : >"$r/Loja.sln"; : >"$r/src/Loja/Loja.csproj"
confere "$(roda pasta "$r" backend/dotnet)" . "dotnet: a solução vale antes dos projetos"
sh "$montar" --destino "$tmp/kit-net" --tipo backend/dotnet --licenca reservados --nome app --descricao "um app" >/dev/null
roda plano "$r" "$tmp/kit-net" >"$tmp/c6"
confere "$(estado "$tmp/c6" .github/workflows/ci.yml)" bloqueado "dotnet: solução na raiz bloqueia o ci de codigos-fontes/"

# o que não pode pegar: ferramenta à parte, arquivo ignorado e raiz chamada bin
r=$(novo ferramenta); mkdir -p "$r/codigos-fontes" "$r/tools/gen"; : >"$r/codigos-fontes/App.csproj"; : >"$r/tools/gen/Gen.sln"
confere "$(roda pasta "$r" backend/dotnet | tr '\n' ' ')" "codigos-fontes tools/gen " "solução de ferramenta não esconde o projeto"
r=$(novo ignorados); git -C "$r" init -q; printf 'dist/\n.next/\n' >"$r/.gitignore"; mkdir -p "$r/dist" "$r/web/.next"
: >"$r/dist/package.json"; : >"$r/web/package.json"; : >"$r/web/.next/package.json"
confere "$(roda pasta "$r" frontend/node)" web "package.json ignorado pelo git não conta"
r=$(novo bin); : >"$r/package.json"
confere "$(roda pasta "$r" frontend/node)" . "raiz chamada bin não é podada"

# pasta do CI: normalizada, e recusada quando mudaria o YAML
for escrita in "./app" "app/"; do
  sh "$montar" --destino "$tmp/kit-norm" --tipo frontend/node --licenca mit --nome a --descricao b --pasta-ci "$escrita" >/dev/null
  confere "$(grep -c '^ *pasta: "app"$' "$tmp/kit-norm/.github/workflows/ci.yml")" 1 "--pasta-ci $escrita vira app"
done
for ruim in 'a"b' 'a\b'; do
  confere "$(sh "$montar" --destino "$tmp/kit-ruim" --tipo frontend/node --licenca mit --nome a --descricao b --pasta-ci "$ruim" >/dev/null 2>&1 && echo 0 || echo 1)" 1 "--pasta-ci $ruim é recusado"
done

# repositório criado pelo kit: a adoção não quer trocar o ADR001
r=$(novo criado); roda plano "$r" "$kit" >"$tmp/k0"
# shellcheck disable=SC2046 # um argumento por caminho, e nenhum do kit tem espaço
roda criar "$r" "$kit" $(cut -f2 "$tmp/k0") >/dev/null
sh "$montar" --destino "$tmp/kit-depois" --licenca agpl-3.0 --nome loja --descricao "uma loja" --adocao sim >/dev/null
roda plano "$r" "$tmp/kit-depois" >"$tmp/k1"
confere "$(grep -vc '^igual	' "$tmp/k1" || true)" 0 "repositório criado pelo kit: tudo igual, inclusive o ADR001"

# o ADR001 da adoção não afirma o que pode não ter sido aplicado; o da criação não muda
sh "$montar" --destino "$tmp/kit-adocao" --licenca reservados --nome app --descricao "um app" --adocao sim >/dev/null
adr=documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md
confere "$(grep -c 'Licença: a do arquivo de licença deste repositório' "$tmp/kit-adocao/$adr")" 1 "adoção: a licença é a do repositório"
confere "$(grep -c 'sem esse arquivo, a publicação é manual' "$tmp/kit-adocao/$adr")" 1 "adoção: o publicar é condicional"
confere "$(grep -c 'nasceu da skill' "$tmp/kit-adocao/$adr")" 0 "adoção: o repositório não nasceu do kit"
confere "$(grep -c 'nasceu da skill' "$kit/$adr")" 1 "criação: o ADR001 continua o mesmo"
confere "$(grep -c '{{' "$tmp/kit-adocao/$adr" || true)" 0 "adoção: sem marcador sobrando"

confere "$(tabela() { grep -o '^| \[ADR[0-9]*\]([^)]*)' "$1"; }; tabela "$tmp/kit-adocao/$adr")" "$(grep -o '^| \[ADR[0-9]*\]([^)]*)' "$kit/$adr")" "os dois ADR001 citam os mesmos registros"

# a maior versão já usada
r=$(novo versoes); git -C "$r" init -q; git -C "$r" commit -q --allow-empty -m x
confere "$(roda versao "$r")" "" "sem tag nem CHANGELOG"
printf '## [1.2.0] - 2024-03-10\n' >"$r/CHANGELOG.md"
confere "$(roda versao "$r")" v1.2.0 "CHANGELOG sem tag"
printf '## [1.0.0] - 2023-01-01\n\n## [1.3.0] - 2024-03-10\n' >"$r/CHANGELOG.md"
confere "$(roda versao "$r")" v1.3.0 "CHANGELOG em ordem crescente: vale a maior"
git -C "$r" tag 1.4.0
confere "$(roda versao "$r")" v1.4.0 "tag sem v"
git -C "$r" tag v0.9.0; git -C "$r" tag v1.10.0
confere "$(roda versao "$r")" v1.10.0 "a tag maior vale, em ordem numérica"

# livro: o conteúdo de exemplo fica de fora; o que configura o livro entra
r=$(novo livro-antigo); mkdir -p "$r/codigos-fontes"; printf 'meu\n' >"$r/codigos-fontes/_quarto.yml"
roda plano "$r" "$livro" >"$tmp/p5"
confere "$(grep -c '	codigos-fontes/\(index\|colecao\|agradecimentos\|sobre-o-autor\|referencias\|capitulos\)' "$tmp/p5" || true)" 0 "livro: sem capítulos de exemplo nem prefácio, coleção, agradecimentos ou Sobre o autor"
confere "$(grep -c '	codigos-fontes/capa/' "$tmp/p5" || true)" 0 "livro: a pasta da capa não vai para um livro que já existe, que pode ter a dele"
confere "$(grep -c 'documentacoes/especificacoes/' "$tmp/p5" || true)" 0 "livro: a especificação em branco não vai para um livro que já existe"
confere "$(estado "$tmp/p5" codigos-fontes/templates/ajustar-epub.sh)" criar "livro: o ajustar-epub.sh entra"
for plano in sumario plano-das-figuras plano-de-lancamento; do
  confere "$(estado "$tmp/p5" "documentacoes/$plano.md")" criar "livro: o $plano.md entra em livro que já existe"
done
r=$(novo livro-com-sumario); mkdir -p "$r/codigos-fontes" "$r/documentacoes"; printf 'meu\n' >"$r/codigos-fontes/_quarto.yml"; printf 'meu\n' >"$r/documentacoes/sumario.md"
roda plano "$r" "$livro" >"$tmp/p9"
confere "$(estado "$tmp/p9" documentacoes/sumario.md)" difere "livro: o sumário que já existe não é sobrescrito sem escolha"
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
