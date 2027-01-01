#!/bin/sh
# Simula a criação de um repositório em cada modelo (sem tocar no GitHub) e confere o resultado:
# estrutura de pastas, arquivos de comunidade, marcadores preenchidos e commit único.
# Uso: sh testes/integracoes/testar-criar-repositorio.sh [pasta-de-saída]
set -eu

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script="$raiz/codigos-fontes/plugins/base/skills/github-criar-repositorio/criar-repositorio.sh"
saida=${1:-}
if [ -z "$saida" ]; then
  saida=$(mktemp -d)
  trap 'rm -rf "$saida"' EXIT
fi
# qualquer arquivo movido, criado ou mudado no repositório daqui em diante fica mais novo que a marca,
# ou deixa a pasta dele mais nova, mesmo que volte ao lugar
mkdir -p "$saida"
marca="$saida/marca"
: >"$marca"
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
existe() { [ -e "$1/$2" ] && echo sim || echo não; }

for tipo in comum backend/dotnet frontend/node livro/quarto; do
  destino="$saida/$tipo"
  if [ "$tipo" = comum ]; then opcao_tipo=""; else opcao_tipo="--tipo $tipo"; fi
  # shellcheck disable=SC2086 # opcao_tipo vazio some de propósito
  sh "$script" --nome "teste_$(printf %s "$tipo" | tr / -)" --descricao "teste" $opcao_tipo --destino "$destino" --visibilidade privado --simular >/dev/null 2>&1 && s=0 || s=$?
  confere "$s" 0 "$tipo: simulação roda"

  for item in codigos-fontes documentacoes/registros-de-decisao-de-arquitetura/README.md \
    documentacoes/glossario.md PADROES.md \
    testes/unitarios testes/integracoes testes/arquiteturas \
    LICENSE README.md CLAUDE.md CHANGELOG.md CONTRIBUTING.md CODE_OF_CONDUCT.md SECURITY.md SUPPORT.md \
    .gitignore .github/CODEOWNERS .github/FUNDING.yml .github/pull_request_template.md \
    .github/workflows/changelog.yml .github/workflows/estrutura.yml .githooks/pre-push; do
    confere "$(existe "$destino" "$item")" sim "$tipo: $item"
  done
  confere "$(grep -c 'modelo-estrutura.yml@v2$' "$destino/.github/workflows/estrutura.yml")" 1 "$tipo: o estrutura.yml chama o modelo-estrutura.yml@v2"
  confere "$(grep -c '{{' "$destino/.github/workflows/estrutura.yml" || true)" 0 "$tipo: o estrutura.yml não deixa marcador {{...}}"

  restantes=$(find "$destino" -mindepth 1 -maxdepth 1 -exec basename {} \; | grep -Ev '^(\.[^.].*|[A-Z_]+\.md|LICENSE|codigos-fontes|documentacoes|testes)$' || true)
  confere "${restantes:-nenhuma}" nenhuma "$tipo: raiz só com codigos-fontes, documentacoes, testes e arquivos de raiz"
  confere "$(grep -rlE '\{\{[A-Z_]+\}\}' "$destino" --exclude-dir=.git | head -1)" "" "$tipo: marcadores preenchidos"
  confere "$(git -C "$destino" rev-list --count HEAD)" 1 "$tipo: commit único"

  # Workflows finos: cada um só chama o repositório central pela tag v2 (ADR008 e ADR009)
  for wf in "$destino"/.github/workflows/*.yml; do
    nome_wf="$tipo: $(basename "$wf")"
    usos=$(grep -cE '^ +uses:' "$wf" || true)
    usos_v2=$(grep -cE '^ +uses: danieldantasdev/claude-code-vertical_[^/]+/\.github/workflows/modelo-[a-z-]+\.yml@v2$' "$wf" || true)
    confere "$( [ "$usos" -ge 1 ] && [ "$usos" -eq "$usos_v2" ] && echo sim || echo não)" sim "$nome_wf só chama modelo- do repositório central pela tag v2"
    confere "$(grep -cE '^ +(runs-on|steps):' "$wf" || true)" 0 "$nome_wf sem passos copiados"
  done
done

for tipo in comum backend/dotnet frontend/node livro/quarto; do
  confere "$(existe "$saida/$tipo" .github/workflows/publicar.yml)" sim "$tipo: publicar.yml (CD) depois do merge na main"
done
confere "$(grep -c 'modelo-ci-dotnet.yml@v2' "$saida/backend/dotnet/.github/workflows/ci.yml")" 1 "backend/dotnet: ci.yml chama o modelo-ci-dotnet.yml"
confere "$(grep -c 'caminho: codigos-fontes' "$saida/backend/dotnet/.github/workflows/ci.yml")" 1 "backend/dotnet: CI em codigos-fontes/"
confere "$(grep -c 'modelo-ci-node.yml@v2' "$saida/frontend/node/.github/workflows/ci.yml")" 1 "frontend/node: ci.yml chama o modelo-ci-node.yml"
confere "$(grep -c 'pasta: codigos-fontes' "$saida/frontend/node/.github/workflows/ci.yml")" 1 "frontend/node: CI em codigos-fontes/"
confere "$(existe "$saida/comum" .github/workflows/ci.yml)" não "sem tipo: sem CI de linguagem"
confere "$(existe "$saida/livro/quarto" .github/workflows/ci.yml)" não "livro/quarto: sem CI de linguagem (o livro.yml faz o build)"

# Rótulos: área: código e área: ci não são comuns; vêm do tipo ou do sem-tipo
rotulos="$(dirname "$script")/rotulos"
area() { cut -f1 "$rotulos/$1.tsv" | grep -cx "área: $2" || true; }
confere "$(area comum código)$(area comum ci)" 00 "comuns sem área: código nem área: ci"
confere "$(area comum documentação)" 1 "comuns com área: documentação (rótulo da tarefa inicial)"
confere "$(area sem-tipo código)$(area sem-tipo ci)" 11 "sem-tipo com área: código e área: ci"
confere "$(area livro/quarto ci)" 0 "livro/quarto sem área: ci"
for tipo in backend/dotnet frontend/node; do
  confere "$(area "$tipo" código)$(area "$tipo" ci)$(area "$tipo" testes)" 111 "$tipo com área: código, ci e testes"
done
# shellcheck disable=SC2016 # o ${tipo:-sem-tipo} é texto procurado no script, não deve expandir aqui
confere "$(grep -c 'aplicar-rotulos.sh" "$dono/$nome" "${tipo:-sem-tipo}" ' "$script")" 1 "repositório sem --tipo recebe os rótulos sem-tipo"
confere "$(grep -c 'modelo-livro-quarto.yml@v2' "$saida/livro/quarto/.github/workflows/publicar.yml")" 1 "livro/quarto: publicar.yml gera o EPUB e o PDF do release"
confere "$(grep -c 'tags:' "$saida/livro/quarto/.github/workflows/livro.yml" || true)" 0 "livro/quarto: livro.yml só roda nos PRs"
confere "$(grep -c 'modelo-verificar-links.yml@v2' "$saida/livro/quarto/.github/workflows/verificar-links.yml")" 1 "livro/quarto: verificar-links.yml chama o modelo de verificação"
confere "$(grep -c 'pull_request' "$saida/livro/quarto/.github/workflows/verificar-links.yml" || true)" 0 "livro/quarto: verificar-links.yml nunca roda em PR"
confere "$(grep -c -E 'schedule:|workflow_dispatch:' "$saida/livro/quarto/.github/workflows/verificar-links.yml")" 2 "livro/quarto: verificar-links.yml roda por agenda e à mão"
confere "$(existe "$saida/backend/dotnet" codigos-fontes/.gitignore)" sim "backend/dotnet: .gitignore do .NET em codigos-fontes/"
confere "$(grep -c '^node_modules/$' "$saida/frontend/node/codigos-fontes/.gitignore")" 1 "frontend/node: .gitignore do Node em codigos-fontes/"
confere "$(existe "$saida/livro/quarto" codigos-fontes/_quarto.yml)" sim "livro/quarto: projeto Quarto em codigos-fontes/"
confere "$(grep -c 'pasta: codigos-fontes' "$saida/livro/quarto/.github/workflows/livro.yml")" 2 "livro/quarto: os dois jobs do workflow apontam para codigos-fontes/"
confere "$(grep -c 'modelo-testes-livro.yml@v2' "$saida/livro/quarto/.github/workflows/livro.yml")" 1 "livro/quarto: livro.yml chama o modelo de testes"
ligadas=$(sed -n 's/^      conferencias: //p' "$saida/livro/quarto/.github/workflows/livro.yml")
confere "$ligadas" "termos aspas siglas versoes fontes referencias avisos" "livro/quarto: livro.yml liga as sete conferências que passam num livro vazio"
confere "$(existe "$saida/livro/quarto" documentacoes/publicacao-kdp.md)" sim "livro/quarto: traz o publicacao-kdp.md"
espec=documentacoes/especificacoes/especificacao-do-livro.md
confere "$(existe "$saida/livro/quarto" "$espec")" sim "livro/quarto: traz o modelo de especificação"
for secao in 'Público' 'O que o leitor aprende' 'Fora do escopo' 'Nível de matemática' 'Partes e capítulos' 'Decisões' 'Perguntas abertas'; do
  confere "$(grep -cx "## $secao" "$saida/livro/quarto/$espec")" 1 "livro/quarto: a especificação tem a seção $secao"
done
for campo in 'Quem lê' 'O que o leitor já precisa saber' 'Notação da época' Objetivo Fontes 'Exemplo ou figura' Matemática; do
  confere "$(grep -c "^- \*\*$campo:\*\*" "$saida/livro/quarto/$espec")" 1 "livro/quarto: a especificação tem o campo $campo"
done
for campo in 'Issue-mãe' 'Situação' 'Aprovada pelo autor em' Descreve; do
  confere "$(grep -c "^- \*\*$campo:\*\*" "$saida/livro/quarto/$espec")" 1 "livro/quarto: a especificação tem o cabeçalho $campo, como as specs"
done
for coluna in 'O que é demonstrado' 'O que é só mostrado com exemplo' 'O que o leitor precisa saber antes' 'Imagem (tipo)'; do
  confere "$(grep -c "^|.*| $coluna " "$saida/livro/quarto/$espec")" 1 "livro/quarto: a especificação tem a coluna $coluna"
done
confere "$(grep -c '(preencher)' "$saida/livro/quarto/$espec" | awk '{ print ($1 > 0) }')$(grep '^É a spec do livro' "$saida/livro/quarto/$espec" | grep -c '(preencher')" 10 "livro/quarto: preenchida, a especificação não deixa marcador na instrução"
confere "$(grep -c '^\[documentacoes/especificacoes/especificacao-do-livro.md\]' "$saida/livro/quarto/CLAUDE.md")" 1 "livro/quarto: o CLAUDE.md aponta para a especificação"
confere "$(grep -c '^Preencher a especificação' "$raiz/codigos-fontes/plugins/base/skills/github-criar-repositorio/lista-do-que-mudar/livro-quarto.txt")" 1 "livro/quarto: a lista do que mudar pede para preencher a especificação"
for campo in Coleção Saga Volume; do
  confere "$(sed -n '/^## Coleção, saga e volume$/,/^## Público$/p' "$saida/livro/quarto/$espec" | grep -c "^- \*\*$campo:\*\* (preencher")" 1 "livro/quarto: a especificação tem o campo $campo"
done
confere "$(sed -n '/^- /p' "$saida/livro/quarto/codigos-fontes/colecao.qmd" | sed '4,$d')" '- **Coleção (preencher o número):** (preencher o nome)
- **Saga (preencher o número):** (preencher o nome)
- **Volume:** (preencher o título e o subtítulo)' "livro/quarto: a página pede o número da coleção e o da saga, e o volume nasce sem número"
confere "$(grep -c '^- \*\*Número confirmado pelo autor em:\*\* ainda não (sem a data, o número não aparece' "$saida/livro/quarto/$espec")" 1 "livro/quarto: o número do volume nasce sem a confirmação do autor"
confere "$(sed -n '/^    - index.qmd$/{n;p;}' "$saida/livro/quarto/codigos-fontes/_quarto.yml")" "    - colecao.qmd" "livro/quarto: a página da coleção vem logo depois do prefácio"
confere "$(sed -n '/^    - colecao.qmd$/{n;p;n;p;}' "$saida/livro/quarto/codigos-fontes/_quarto.yml" | tr -d ' ' | tr '\n' ' ')" "-agradecimentos.qmd -sobre-o-autor.qmd " "livro/quarto: depois da coleção vêm os agradecimentos e o Sobre o autor"
autor="$saida/livro/quarto/codigos-fontes/sobre-o-autor.qmd"
confere "$(grep -c '^# Sobre o autor {.unnumbered}$' "$autor")$(grep -o '(preencher' "$autor" | wc -l | tr -d ' ')$(grep -c 'Este livro faz parte da saga \*(preencher)\*\.$' "$autor")$(grep -c 'volume [0-9]' "$autor" || true)" 1110 "livro/quarto: o Sobre o autor nasce escrito, só com a saga por preencher e sem número de volume"
prefacio="$saida/livro/quarto/codigos-fontes/index.qmd"
confere "$(grep -oE '^(\(preencher: (a pergunta|por que|a saga|a ordem|o que o leitor)|Uma história)' "$prefacio" | tr '\n' '|')$(grep -c . "$prefacio")" "(preencher: a pergunta|(preencher: por que|(preencher: a saga|Uma história|(preencher: a ordem|(preencher: o que o leitor|7" "livro/quarto: o prefácio traz as seis partes do roteiro, na ordem"
# o texto que o autor vai seguir é conferido inteiro, linha por linha
while IFS=: read -r arquivo linha; do
  confere "$(grep -cxF -- "$linha" "$saida/livro/quarto/$arquivo")" 1 "livro/quarto: $arquivo traz a linha \"$(printf '%s' "$linha" | cut -c1-60)\""
done <<'X'
codigos-fontes/index.qmd:# Prefácio {.unnumbered}
codigos-fontes/index.qmd:(preencher: a pergunta que o livro responde, a partir do que o leitor usa ou vê no dia a dia)
codigos-fontes/index.qmd:(preencher: por que o autor escreveu este livro, só com o que ele disser)
codigos-fontes/index.qmd:(preencher: a saga, sem o número do volume, o que este livro conta e o que fica para outro volume; em livro fora das sagas, só o que ele conta e o que fica de fora)
codigos-fontes/index.qmd:Uma história como esta tem muito a contar e muito a esquecer. Por isso o livro adota uma regra: toda data, número e afirmação sobre o que aconteceu vem de uma fonte que foi consultada, e a fonte está citada. Quando uma fonte não existe ou não foi possível consultá-la, o texto diz isso em vez de preencher o vazio. Quando o livro interpreta, ele avisa que é interpretação. O que as pessoas pensavam ou queriam só aparece quando elas mesmas o disseram em público.
codigos-fontes/index.qmd:(preencher: a ordem dos capítulos, o que cada um traz e o que há nos apêndices)
codigos-fontes/index.qmd:(preencher: o que o leitor precisa saber antes, tirado da seção Público da especificação)
codigos-fontes/agradecimentos.qmd:# Agradecimentos {.unnumbered}
codigos-fontes/agradecimentos.qmd:Agradeço à minha esposa, Evellin de Oliveira, companheira de muitos anos, que me acompanha desde o começo. Ela ouviu trechos deste livro, mais de uma vez, e me apoiou nas muitas noites de escrita. (preencher: confirmar com o autor que ela ouviu trechos deste livro e apagar esta marca; se não ouviu, a frase fica "Ela me apoiou nas muitas noites de escrita.") Ela é parte essencial da minha vida, e este livro também é dela.
codigos-fontes/agradecimentos.qmd:Agradeço a (preencher: quem criou o que o livro conta, com o que cada pessoa fez e o capítulo que traz a história).
codigos-fontes/agradecimentos.qmd:Agradeço a (preencher: as empresas, os museus, as bibliotecas ou as instituições que criaram, guardam ou abriram o material consultado; se não houver, apagar o parágrafo).
codigos-fontes/agradecimentos.qmd:Agradeço também a (preencher: a comunidade que estuda, usa ou mantém o assunto; se não houver, apagar o parágrafo).
codigos-fontes/agradecimentos.qmd:Agradeço aos meus professores, que me ensinaram a perguntar antes de responder e a ir atrás das fontes. Há muito do que aprendi com eles nestas páginas.
codigos-fontes/agradecimentos.qmd:Agradeço, por fim, a você, que lê. Espero que este livro mostre que até o que hoje parece natural nasceu de uma pergunta, de uma discussão e de uma escolha.
CLAUDE.md:- **Agradecimentos e "Sobre o autor":** `codigos-fontes/agradecimentos.qmd` e `codigos-fontes/sobre-o-autor.qmd`, antes do primeiro capítulo. O texto do "Sobre o autor" é o mesmo em todos os livros, e o CI avisa se difere; só a saga muda, sem o número do volume; nos agradecimentos, só muda o que nasce marcado para preencher.
X
# shellcheck disable=SC2016 # crases do Markdown
confere "$(sed -n '/^## Antes de enviar o livro$/,/^## No dia da publicação$/p' "$saida/livro/quarto/documentacoes/plano-de-lancamento.md" | grep -cxF '| Prefácio, coleção (em volume de saga), agradecimentos e "Sobre o autor", em `codigos-fontes/`, sem nenhum `(preencher` | autor | capítulos escritos |')" 1 "livro/quarto: o plano de lançamento confere essas páginas antes do envio"
# livro fora das sagas: seguida a instrução da especificação, o livro continua inteiro e a saga não sobra
avulso="$saida/livro-avulso"
cp -R "$saida/livro/quarto" "$avulso"
rm "$avulso/codigos-fontes/colecao.qmd"
sed '/^    - colecao.qmd$/d' "$saida/livro/quarto/codigos-fontes/_quarto.yml" >"$avulso/codigos-fontes/_quarto.yml"
sed 's/ Este livro faz parte da saga .*$//' "$saida/livro/quarto/codigos-fontes/sobre-o-autor.qmd" >"$avulso/codigos-fontes/sobre-o-autor.qmd"
confere "$(sh "$raiz/codigos-fontes/testes-de-livro/regra-03-capitulos.sh" "$avulso" codigos-fontes >/dev/null 2>&1 && echo passa || echo falha)" passa "livro/quarto: fora das sagas, a regra 3 dos capítulos passa"
confere "$(grep -c '(preencher' "$avulso/codigos-fontes/sobre-o-autor.qmd" || true)$(grep -c 'autor de sagas sobre a história' "$avulso/codigos-fontes/sobre-o-autor.qmd")" 01 "livro/quarto: fora das sagas, o Sobre o autor não deixa nada por preencher"
s=0; sh "$raiz/codigos-fontes/workflows/conferir-estrutura-do-projeto.sh" --aviso "$avulso" >"$saida/avulso.out" 2>&1 || s=$?
confere "$s $(grep -oE 'codigos-fontes/[a-z-]+\.qmd' "$saida/avulso.out" | sort -u | tr '\n' ' ')" "0 codigos-fontes/agradecimentos.qmd codigos-fontes/index.qmd " "livro/quarto: fora das sagas, a conferência acusa só o prefácio e os agradecimentos"
confere "$(sh "$raiz/codigos-fontes/testes-de-livro/regra-03-capitulos.sh" "$saida/livro/quarto" codigos-fontes >/dev/null 2>&1 && echo passa || echo falha)" passa "livro/quarto: a regra 3 dos capítulos passa com a página da coleção"
confere "$(grep -c '^## As sagas da coleção {.unnumbered .unlisted}$' "$saida/livro/quarto/codigos-fontes/colecao.qmd")" 1 "livro/quarto: a página lista as sagas da coleção"
confere "$(sed -n '/^## As sagas da coleção/,$p' "$saida/livro/quarto/codigos-fontes/colecao.qmd" | grep -c '^Esta era a lista em (preencher o mês e o ano); ter o nome nela não quer dizer que a saga já tivesse livro publicado\.$')" 1 "livro/quarto: junto da lista, a página diz que estar nela não quer dizer ter livro publicado"
confere "$(grep -c 'nem todas as sagas tinham livro publicado' "$saida/livro/quarto/codigos-fontes/colecao.qmd")" 0 "livro/quarto: a página não traz a frase que sugeria livro já publicado"
confere "$(grep -c '^| Coleção | (preencher; aparece na capa' "$saida/livro/quarto/documentacoes/publicacao-kdp.md")$(grep -c '^| Série e volume | (preencher: a saga, .*só depois do sim do autor) |$' "$saida/livro/quarto/documentacoes/publicacao-kdp.md")" 11 "livro/quarto: a ficha da KDP separa a coleção da série e do volume"
confere "$(grep -c '^| Número do volume confirmado pelo autor (livro de saga): com o sim, gravar a data na especificação' "$saida/livro/quarto/documentacoes/plano-de-lancamento.md")" 1 "livro/quarto: o plano de lançamento pede o sim para o número do volume"
confere "$(grep -c '^Preencher a página da coleção em .*livro fora das sagas, apagá-la' "$raiz/codigos-fontes/plugins/base/skills/github-criar-repositorio/lista-do-que-mudar/livro-quarto.txt")" 1 "livro/quarto: a lista do que mudar pede a página da coleção"
confere "$(sed -n '/^## Estrutura do capítulo$/,/^## Matemática$/p' "$saida/livro/quarto/PADROES.md" | grep -cxF '| Volume de outra saga também só aparece como remissão: a primeira no texto corrido de cada capítulo traz título, volume e saga (como em "*Título*, volume N da saga *Nome da saga*"); nas seguintes basta "volume N" ou, sem número confirmado, o título, e o resumo pode repetir o título e a saga. Volume sem número confirmado é citado sem o número, e a remissão não diz o que o outro livro contém nem se já foi publicado | Ler cada menção a livro de outra saga; o número só vale se a lista das sagas o declara definitivo ou com a data em "Número confirmado pelo autor em", na especificação daquele livro |' )" 1 "livro/quarto: o PADROES.md diz como citar um volume de outra saga"
# shellcheck disable=SC2016
confere "$(sed -n '/^    include-in-header:$/,$p' "$saida/livro/quarto/codigos-fontes/_quarto.yml")" '    include-in-header:
      - text: |
          \usepackage{tikz}
          \AddtoDoHook{heading/branch/star/chapter}{\ancoradocapitulo}
          \newcommand{\ancoradocapitulo}[1]{\phantomsection}
          \renewcommand*{\addparttocentry}[2]{\addtocentrydefault{part}{}{#2}}
          \newcommand{\entreparteenome}{\par\nobreak\vspace{20pt}}
          \ExplSyntaxOn
          \renewcommand{\partlineswithprefixformat}[3]{
            \tl_set:Nn \l_tmpa_tl {#3}
            \regex_replace_all:nnN {\s*·\s*} {\c{entreparteenome}} \l_tmpa_tl
            \tl_use:N \l_tmpa_tl}
          \ExplSyntaxOff
          \newcommand{\arquivocapa}{capa/volume-N/capa.jpg}
          \newcommand{\arquivocontracapa}{capa/volume-N/contracapa.jpg}
          \definecolor{fundocapa}{HTML}{FFFFFF}
          \definecolor{tomrotulo}{HTML}{5B3BB0}
          \definecolor{tomdesenho}{HTML}{5B3BB0}
          \addtokomafont{disposition}{\color{tomrotulo}}
          \usepackage{colortbl}
          \arrayrulecolor{tomdesenho}
          \AtBeginDocument{\IfFileExists{\arquivocapa}{%
            \thispagestyle{empty}%
            \pagecolor{fundocapa}%
            \begin{tikzpicture}[remember picture,overlay]
            \node[inner sep=0pt] at (current page.center) {\includegraphics[height=\paperheight]{\arquivocapa}};
            \end{tikzpicture}%
            \clearpage
            \nopagecolor
            \setcounter{page}{1}}{}}
          \AtEndDocument{\IfFileExists{\arquivocontracapa}{%
            \clearpage
            \thispagestyle{empty}%
            \pagecolor{fundocapa}%
            \begin{tikzpicture}[remember picture,overlay]
            \node[inner sep=0pt] at (current page.center) {\includegraphics[height=\paperheight]{\arquivocontracapa}};
            \end{tikzpicture}%
            \clearpage}{}}' "livro/quarto: o PDF abre com a capa e termina na contracapa quando os arquivos existem"
confere "$(sed -n '/^  pdf:$/,/^    documentclass:/p' "$saida/livro/quarto/codigos-fontes/_quarto.yml" | grep -cx -e '    colorlinks: true' -e '    linkcolor: tomrotulo' -e '    urlcolor: tomrotulo' -e '    citecolor: tomrotulo')" 4 "livro/quarto: os links do PDF saem no tom do rótulo"
confere "$(grep -cxF 'contracapa: capa/volume-N/contracapa.jpg' "$saida/livro/quarto/codigos-fontes/_quarto.yml")" 1 "livro/quarto: a chave da contracapa do EPUB"
confere "$(grep -cF 'epub-cover-image' "$saida/livro/quarto/codigos-fontes/_quarto.yml")" 0 "livro/quarto: o EPUB da KDP sai sem a capa dentro"
# shellcheck disable=SC2016
confere "$(grep -cxF 'Fazer a capa em `codigos-fontes/capa/`, que já traz o `gerar-capa.sh`, os modelos, a fonte e a pasta `volume-N/` com o `dados.env` por preencher, em volume de saga como na seção "Capa" do `documentacoes/livros/README.md` do repositório central, e descomentar a entrada `capa-do-epub` no `livro.yml` e no `publicar.yml`, trocando nela o caminho; no `_quarto.yml`, trocar os caminhos da capa e da contracapa e a cor da capa do PDF' "$raiz/codigos-fontes/plugins/base/skills/github-criar-repositorio/lista-do-que-mudar/livro-quarto.txt")" 1 "livro/quarto: a lista do que mudar pede a capa do PDF"
# shellcheck disable=SC2016
confere "$(grep -cxF -- '- **Capa no PDF e contracapa:** o PDF abre com a capa, e o PDF e o EPUB terminam na contracapa. No `codigos-fontes/_quarto.yml`, trocar o caminho da capa, os dois da contracapa (`contracapa`, do EPUB, e `\arquivocontracapa`, do PDF) e a cor `fundocapa`, a da capa, sem o `#`. Caminho errado não dá aviso: abrir os dois e conferir a primeira e a última página.' "$saida/livro/quarto/CLAUDE.md")" 1 "livro/quarto: o CLAUDE.md fala da capa no PDF"
planos="sumario plano-das-figuras plano-de-lancamento"
for plano in $planos; do
  arquivo=$saida/livro/quarto/documentacoes/$plano.md
  confere "$(existe "$saida/livro/quarto" "documentacoes/$plano.md")" sim "livro/quarto: traz o $plano.md"
  confere "$(grep -c '(preencher' "$arquivo" | awk '{ print ($1 > 0) }')" 1 "livro/quarto: o $plano.md sai com campos por preencher"
  confere "$(grep -c 'C#\|\.NET\|Hejlsberg\|#[0-9]' "$arquivo" || true)" 0 "livro/quarto: o $plano.md não traz dado de outro livro"
  confere "$(grep -c "^| \[documentacoes/$plano.md\]" "$saida/livro/quarto/CLAUDE.md")" 1 "livro/quarto: o CLAUDE.md aponta para o $plano.md"
  confere "$(grep -c "documentacoes/$plano.md" "$raiz/codigos-fontes/plugins/base/skills/github-criar-repositorio/lista-do-que-mudar/livro-quarto.txt" | awk '{ print ($1 > 0) }')" 1 "livro/quarto: a lista do que mudar cita o $plano.md"
done
confere "$(grep -c '^## Milestones$' "$saida/livro/quarto/documentacoes/sumario.md")" 1 "livro/quarto: o sumário tem a seção que a conferência status lê"
st=$(mktemp -d)
sumario="$saida/livro/quarto/documentacoes/sumario.md"
confere "$(sed -n 's/^| \(v[^|]*\) |.*/\1/p' "$sumario" | tr '\n' ';')" "v0.1.0 · Estrutura inicial;v0.2.0 · Parte I;v0.3.0 · Parte II;v0.4.0 · Parte III;v0.5.0 · Apêndices;v0.6.0 · Leitura final;v0.7.0 · Rascunho na KDP;v0.8.0 · Publicação em produção;" "livro/quarto: o sumário nasce com a divisão padrão das entregas"
confere "$(sed -n 's/^milestone="\([^"]*\)".*/\1/p' "$raiz/codigos-fontes/plugins/base/skills/github-criar-repositorio/criar-repositorio.sh")" "$(sed -n 's/^| \(v[^|]*\) |.*/\1/p' "$sumario" | head -n 1)" "livro/quarto: a primeira linha do sumário é a milestone que o repositório novo recebe"
confere "$(grep -c '^| v.*| (preencher a data) |$' "$sumario")" 8 "livro/quarto: toda milestone do sumário pede a data"
confere "$(grep -c '^| v.* · Parte .*(preencher o nome)' "$sumario")" 3 "livro/quarto: toda parte do sumário pede o nome"
cp "$sumario" "$st/sumario.md"
{ printf '| Versão | Tema | Situação |\n| --- | --- | --- |\n'; sed -n 's/^| \(v[^ ]*\) · \([^|]*\) |.*/| \1 | \2 | a fazer |/p' "$sumario" | sed '1s/a fazer/em andamento/'; } >"$st/readme.md"
: >"$st/changelog.md"; printf '## Agora\n\n- v0.1.0 · Estrutura inicial\n' >"$st/roadmap.md"
confere "$(sh "$raiz/codigos-fontes/testes-de-livro/conferir/conferir-status.sh" "$st/readme.md" "$st/changelog.md" "$st/roadmap.md" "$st/sumario.md" >/dev/null 2>&1 && echo passa || echo falha)" passa "livro/quarto: com a primeira milestone em andamento, o sumário passa na conferência status"
for f in sumario readme; do sed -e '/· Parte II/d' -e '/| Parte II/d' -e 's/Parte I |/Capítulos |/' -e 's/Capítulos da parte (preencher o nome)/Todos os capítulos/' -e 's/v0\.5\.0/v0.3.0/' -e 's/v0\.6\.0/v0.4.0/' -e 's/v0\.7\.0/v0.5.0/' -e 's/v0\.8\.0/v0.6.0/' "$st/$f.md" >"$st/$f-curto.md"; done
confere "$(sed -n 's/^| \(v[^|]*\) |.*/\1/p' "$st/sumario-curto.md" | tr '\n' ';')" "v0.1.0 · Estrutura inicial;v0.2.0 · Capítulos;v0.3.0 · Apêndices;v0.4.0 · Leitura final;v0.5.0 · Rascunho na KDP;v0.6.0 · Publicação em produção;" "livro/quarto: o caso do livro curto troca as partes por Capítulos e renumera"
confere "$(sh "$raiz/codigos-fontes/testes-de-livro/conferir/conferir-status.sh" "$st/readme-curto.md" "$st/changelog.md" "$st/roadmap.md" "$st/sumario-curto.md" >/dev/null 2>&1 && echo passa || echo falha)" passa "livro/quarto: o sumário do livro curto passa na conferência status"
rm -rf "$st"
confere "$(grep -c '^| \(Descrição\|Palavras-chave\|Categorias\) |' "$saida/livro/quarto/documentacoes/publicacao-kdp.md" | tr -d ' ')" 3 "livro/quarto: o publicacao-kdp.md tem os campos que o plano de lançamento manda conferir"
confere "$(grep -c '(plano-das-figuras.md)\|(../plano-das-figuras.md)' "$saida/livro/quarto/$espec")" 1 "livro/quarto: a especificação aponta para o plano das figuras"
confere "$(grep -c 'O ASIN não é anotado' "$saida/livro/quarto/documentacoes/plano-de-lancamento.md")" 1 "livro/quarto: o plano de lançamento não manda anotar o ASIN"
# os tipos de figura da especificação são os da linha "Figura de matemática" do PADROES.md
for tipo in 'figura geométrica' 'reta numérica' 'gráfico de função' 'árvore' 'grafo' 'algoritmo passo a passo'; do
  confere "$(grep '^| Figura de matemática |' "$saida/livro/quarto/PADROES.md" | grep -ciw "$tipo" | awk '{ print ($1 > 0) }')$(grep -c "$tipo" "$saida/livro/quarto/$espec")" 11 "livro/quarto: o tipo de figura $tipo está no PADROES.md e na especificação"
done
for dg in conteineres/da-fonte-ao-livro processos/da-tarefa-ao-release sequencias/publicar-depois-do-merge processos/do-epub-ao-painel-da-kdp; do
  confere "$(existe "$saida/livro/quarto" "documentacoes/diagramas/$dg.md")" sim "livro/quarto: traz o diagrama $dg"
done
confere "$(grep -c '{{[A-Z_]*}}' "$saida"/livro/quarto/documentacoes/diagramas/*/*.md "$saida/livro/quarto/documentacoes/diagramas/README.md" | grep -vc ':0$' || true)" 0 "livro/quarto: os diagramas não deixam marcador {{NOME}}"
confere "$(grep -c 'blob/main/documentacoes/diagramas/processos/da-tarefa-ao-release.md' "$saida/livro/quarto/documentacoes/diagramas/processos/da-tarefa-ao-release.md")" 1 "livro/quarto: da-tarefa-ao-release aponta para o diagrama do central"
confere "$(sh "$raiz/codigos-fontes/testes-de-livro/regra-08-diagramas.sh" "$saida/livro/quarto" >/dev/null 2>&1 && echo passa || echo falha)" passa "livro/quarto: a regra 8 dos diagramas passa no livro novo"
confere "$(existe "$saida/livro/quarto" codigos-fontes/templates/ajustar-epub.sh)" sim "livro/quarto: traz o ajustar-epub.sh"
confere "$(cmp -s "$saida/livro/quarto/codigos-fontes/templates/ajustar-epub.sh" "$raiz/codigos-fontes/testes-de-livro/ajustar-epub.sh" && echo igual || echo diferente)" igual "livro/quarto: o ajustar-epub.sh do livro é igual ao do central"
confere "$(grep -c '^  post-render: templates/ajustar-epub.sh$' "$saida/livro/quarto/codigos-fontes/_quarto.yml")" 1 "livro/quarto: o _quarto.yml liga o ajustar-epub no post-render"
confere "$(grep -c '^      # capa-do-epub: capa/volume-N/capa.jpg$' "$saida/livro/quarto/.github/workflows/livro.yml" "$saida/livro/quarto/.github/workflows/publicar.yml" | grep -c ':1$')" 2 "livro/quarto: livro.yml e publicar.yml trazem a capa-do-epub comentada"
confere "$(grep -c '^      capa-do-epub:' "$saida/livro/quarto/.github/workflows/livro.yml" "$saida/livro/quarto/.github/workflows/publicar.yml" | grep -c ':0$')" 2 "livro/quarto: a capa-do-epub nasce desligada"
confere "$(grep -c '^## O que não escrever aqui$' "$saida/livro/quarto/documentacoes/publicacao-kdp.md")" 1 "livro/quarto: o publicacao-kdp.md sai com a seção da regra"
confere "$(grep -c 'o ASIN do livro' "$saida/livro/quarto/documentacoes/publicacao-kdp.md")" 1 "livro/quarto: o publicacao-kdp.md proíbe o ASIN em repositório público"
confere "$(grep -c '(preencher)' "$saida/livro/quarto/documentacoes/publicacao-kdp.md" | tr -d ' ' | awk '$1 > 0 { print "tem" }')" tem "livro/quarto: o publicacao-kdp.md traz células por preencher, que a conferência final acusa"
[ -x "$saida/livro/quarto/codigos-fontes/templates/ajustar-epub.sh" ] && modo=executavel || modo=sem-permissao
confere "$modo" executavel "livro/quarto: o ajustar-epub.sh sai com permissão de execução"
for lista in capitulos-com-aviso termos-ignorados siglas-dispensadas nomes-dispensados glossario-so-do-projeto; do
  confere "$(existe "$saida/livro/quarto" "codigos-fontes/scripts/$lista.txt")" sim "livro/quarto: traz a lista $lista.txt"
  [ "$lista" != glossario-so-do-projeto ] || continue
  confere "$(wc -c <"$saida/livro/quarto/codigos-fontes/scripts/$lista.txt" | tr -d ' ')" 0 "livro/quarto: a lista $lista.txt nasce vazia"
done
confere "$(grep -c '^/\.quarto/$' "$saida/livro/quarto/codigos-fontes/.gitignore")" 1 "livro/quarto: o .gitignore de codigos-fontes/ já traz o que o Quarto recria"
confere "$(grep -c 'quarto_ipynb' "$saida/livro/quarto/.gitignore")" 1 "livro/quarto: o .gitignore da raiz ignora o quarto_ipynb"
confere "$(cmp -s "$saida/livro/quarto/codigos-fontes/figuras/busca-binaria.png" "$raiz/codigos-fontes/plugins/base/modelos/livro/quarto/codigos-fontes/figuras/busca-binaria.png" && echo igual || echo diferente)" igual "livro/quarto: a figura do capítulo de exemplo chega intacta"
for regra in 02-chaves 03-capitulos 06-figuras; do
  confere "$(sh "$raiz/codigos-fontes/testes-de-livro/regra-$regra.sh" "$saida/livro/quarto" >/dev/null 2>&1 && echo passa || echo falha)" passa "livro/quarto: a regra $regra passa com o capítulo de exemplo"
done
# livro novo e vazio: as conferências que o livro.yml liga passam, e cada uma das outras quatro ainda não
s=0
# shellcheck disable=SC2086 # os nomes vêm separados por espaço, como no workflow
sh "$raiz/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$saida/livro/quarto" $ligadas >"$saida/livro-novo.out" 2>&1 || s=$?
confere "$s" 0 "livro/quarto: as conferências ligadas passam no livro novo"
confere "$(grep -c '^== conferir-' "$saida/livro-novo.out")" 7 "livro/quarto: as sete conferências ligadas rodaram de fato"
for desligada in citacoes status glossario apendices; do
  confere "$(sh "$raiz/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$saida/livro/quarto" "$desligada" >/dev/null 2>&1 && echo passa || echo reprova)" reprova "livro/quarto: $desligada ainda não passa no livro novo, e por isso nasce desligada"
done
# o livro novo gera o PNG da figura de exemplo com o script do central (qlmanage e sips falsos)
mkdir -p "$saida/falsos" "$saida/livro-figura"
cp -R "$saida/livro/quarto/codigos-fontes" "$saida/livro-figura/"
printf 'fonte' >"$saida/livro-figura/codigos-fontes/capa/fontes/Inter.ttf"
rm "$saida/livro-figura/codigos-fontes/figuras/busca-binaria.png"
# shellcheck disable=SC2016 # o $ é do script falso, e não deste
{
printf '#!/bin/sh\nwhile [ $# -gt 1 ]; do case $1 in -o) s=$2; shift ;; esac; shift; done\ncp "$1" "$s/$(basename "$1").png"\n' >"$saida/falsos/qlmanage"
printf '#!/bin/sh\nwhile [ $# -gt 0 ]; do case $1 in --out) cp "$e" "$2"; shift ;; -c) shift 2 ;; *) e=$1 ;; esac; shift; done\n' >"$saida/falsos/sips"
}
chmod +x "$saida/falsos/qlmanage" "$saida/falsos/sips"
s=0; PATH="$saida/falsos:$PATH" sh "$raiz/codigos-fontes/testes-de-livro/gerar-figura.sh" "$saida/livro-figura/codigos-fontes/figuras" busca-binaria >/dev/null 2>&1 || s=$?
confere "$s" 0 "livro/quarto: a figura de exemplo é aceita pelo gerar-figura.sh do central"
# a capa: o livro novo gera as sete peças só com o que veio nele (qlmanage e sips falsos)
do_livro="$saida/livro/quarto/codigos-fontes/capa"
confere "$(cd "$do_livro" && find . -type f | LC_ALL=C sort | tr '\n' ' ')" "./fontes/OFL-SourceSerif4.txt ./fontes/SourceSerif4.ttf ./gerar-capa.sh ./modelo-da-capa-aberta.svg ./modelo-da-contracapa.svg ./modelo.svg ./volume-N/dados.env " "livro/quarto: a pasta da capa traz o script, os modelos, a fonte com a licença e os dados por preencher"
[ -x "$do_livro/gerar-capa.sh" ] && modo=executavel || modo=sem-permissao
confere "$modo" executavel "livro/quarto: o gerar-capa.sh sai com permissão de execução"
# a fonte tem {{ no meio dos bytes, e a troca dos marcadores não pode tocar nela, em nenhum idioma do terminal
for idioma in C en_US.UTF-8 C.UTF-8; do
  LC_ALL=$idioma sh "$raiz/codigos-fontes/plugins/base/skills/github-criar-repositorio/montar-kit.sh" --destino "$saida/kit-$idioma" --tipo livro/quarto --licenca reservados --nome teste --descricao teste >/dev/null 2>&1 || true
  confere "$(cmp -s "$saida/kit-$idioma/codigos-fontes/capa/fontes/SourceSerif4.ttf" "$raiz/codigos-fontes/plugins/base/modelos/livro/quarto/codigos-fontes/capa/fontes/SourceSerif4.ttf" && echo igual || echo diferente):$(find "$saida/kit-$idioma" -name '*.tmp' | wc -l | tr -d ' '):$(grep -rlE '\{\{[A-Z_]+\}\}' "$saida/kit-$idioma" | wc -l | tr -d ' ')" igual:0:0 "livro/quarto: a fonte da capa chega intacta e os marcadores saem preenchidos ($idioma)"
done
confere "$(REGRA_CAPA=1 sh "$raiz/codigos-fontes/testes-de-livro/regra-09-capa.sh" "$saida/livro/quarto" >/dev/null 2>&1 && echo passa || echo falha)" passa "livro/quarto: a regra 9 da capa passa no livro novo"
confere "$(grep -c '^      regra-capa: true$' "$saida/livro/quarto/.github/workflows/livro.yml")" 1 "livro/quarto: a regra 9 da capa nasce ligada"
mkdir -p "$saida/falsos-da-capa"
cp -R "$do_livro" "$saida/capa-nova"
mv "$saida/capa-nova/volume-N" "$saida/capa-nova/volume-7"
# shellcheck disable=SC2016 # o $ é do script falso, e não deste
{
printf '#!/bin/sh\nwhile [ $# -gt 1 ]; do case $1 in -o) s=$2; shift ;; esac; shift; done\ncp "$1" "$s/$(basename "$1").png"\n' >"$saida/falsos-da-capa/qlmanage"
printf '#!/bin/sh\ns=\nwhile [ $# -gt 0 ]; do case $1 in --out) s=$2; shift ;; esac; shift; done\n[ -z "$s" ] || echo peca >"$s"\n' >"$saida/falsos-da-capa/sips"
}
chmod +x "$saida/falsos-da-capa/qlmanage" "$saida/falsos-da-capa/sips"
gera_capa() { s=0; PATH="$saida/falsos-da-capa:$PATH" sh "$saida/capa-nova/gerar-capa.sh" volume-7 >"$saida/capa.out" 2>&1 || s=$?; }
dado() { sed "s/^$1=.*/$1=\"$2\"/" "$saida/capa-nova/volume-7/dados.env" >"$saida/dados.novo"; mv "$saida/dados.novo" "$saida/capa-nova/volume-7/dados.env"; }
printf '<circle cx="500" cy="400" r="200"/>\n' >"$saida/capa-nova/volume-7/desenho.svg"
# cada dado por preencher para o script, com o nome dele, até o último
for par in LINHA_TOPO=TEMA SAGA=ASSUNTO 'TITULO_1= ' TITULO_2=Livro TAMANHO_TITULO=240 TAMANHO_SAGA=42 'APOIO=Do começo' 'APOIO_2=ao fim' 'FUNDO=#17120b' COLECAO_NUMERO=1 SAGA_NUMERO=2 'CONTRA_TITULO_1=Por que' 'CONTRA_TITULO_2=ler?' 'CONTRA_TEXTO_1=Um parágrafo.' 'CONTRA_TEXTO_2=Outro.'; do
  gera_capa
  confere "$s:$(grep -c "dados.env não define ${par%%=*}\$" "$saida/capa.out")" 1:1 "livro/quarto: sem o ${par%%=*} preenchido, a capa não sai"
  dado "${par%%=*}" "${par#*=}"
done
gera_capa
confere "$s:$(cd "$saida/capa-nova/volume-7" && find . -name '*.jpg' -o -name '*.pdf' | LC_ALL=C sort | tr '\n' ' ')" "0:./capa.jpg ./contracapa.jpg " "livro/quarto: com os dados preenchidos saem a capa e a contracapa digitais"
dado PAGINAS 200; gera_capa
confere "$s:$(cd "$saida/capa-nova/volume-7" && find . -name '*.jpg' -o -name '*.pdf' | LC_ALL=C sort | tr '\n' ' ')" "0:./capa.jpg ./contracapa.jpg ./impressa-aberta-linhas.jpg ./impressa-aberta.pdf ./impressa-contracapa.jpg ./impressa-frente.jpg ./impressa-lombada.jpg " "livro/quarto: com o número de páginas saem as sete peças"
# livro fora das sagas: coleção e saga vazias, e os modelos sem as linhas delas, como a tarefa da capa manda
rm "$saida"/capa-nova/volume-7/*.jpg "$saida"/capa-nova/volume-7/*.pdf
for vazio in COLECAO_NUMERO LINHA_TOPO SAGA_NUMERO SAGA TAMANHO_SAGA; do dado "$vazio" ""; done
for modelo_da_capa in "$saida"/capa-nova/modelo*.svg; do
  grep -v -e colecao -e saga "$modelo_da_capa" >"$saida/modelo.novo"; mv "$saida/modelo.novo" "$modelo_da_capa"
done
gera_capa
confere "$s:$(cd "$saida/capa-nova/volume-7" && find . -name '*.jpg' -o -name '*.pdf' | wc -l | tr -d ' ')" 0:7 "livro/quarto: fora das sagas, sem as linhas da coleção e da saga nos modelos, saem as sete peças"
# quem segue à risca o "quando ligar" do PADROES.md vê a conferência passar
cp -R "$saida/livro/quarto" "$saida/livro-crescido"
cresce="$saida/livro-crescido"
printf '@book{x,\n  author = {X},\n  title = {X},\n}\n' >"$cresce/codigos-fontes/referencias.bib"
printf '\nFato [@x].\n' >>"$cresce/codigos-fontes/index.qmd"
printf '# Sumário\n\n## Milestones\n\n| Milestone | Descrição |\n| --- | --- |\n| v0.1.0 · Estrutura inicial | começo |\n' >"$cresce/documentacoes/sumario.md"
printf '\n| Versão | Tema | Situação |\n| --- | --- | --- |\n| v0.1.0 | Estrutura inicial | em andamento |\n' >>"$cresce/README.md"
printf '| Pêndulo | Peso que oscila | balanço |\n' >>"$cresce/documentacoes/glossario.md"
printf '# Glossário\n\n**Pêndulo**\n\nPeso que oscila.\n\n## Resumo\n\n- São 1 termos.\n' >"$cresce/codigos-fontes/apendices/c-glossario.qmd"
printf '# Linha do tempo\n\n| Data | Marco | Cap. | Fonte |\n| --- | --- | --- | --- |\n| 2000 | Marco | [-@sec-teste] | [@x] |\n\n## Resumo\n\n- A linha do tempo reúne 1 linhas.\n' >"$cresce/codigos-fontes/apendices/a-linha-do-tempo.qmd"
printf '# Teste {#sec-teste}\n\nFato [@x].\n' >"$cresce/codigos-fontes/capitulos/02-teste.qmd"
printf '# Fontes\n\n- São 1 entradas.\n' >"$cresce/codigos-fontes/apendices/d-fontes.qmd"
for ligavel in citacoes status glossario apendices; do
  if sh "$raiz/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$cresce" "$ligavel" >"$saida/$ligavel.out" 2>&1; then resultado=passa; else resultado=$(cat "$saida/$ligavel.out"); fi
  confere "$resultado" passa "livro/quarto: $ligavel passa depois do que o PADROES.md pede"
done
# shellcheck disable=SC2016 # as crases são do Markdown
quando='| `apendices` | Ligar no PR que traz a linha do tempo (`codigos-fontes/apendices/a-linha-do-tempo.qmd`, com a coluna "Cap." em referência cruzada e, em cada linha, pelo menos uma chave na coluna "Fonte" que o capítulo dela cita) e a lista de fontes (`d-fontes.qmd`) |'
confere "$(sed -n '/^## Conferências de texto$/,/^## Código do livro$/p' "$cresce/PADROES.md" | grep -cxF "$quando")" 1 "livro/quarto: o PADROES.md diz quando ligar apendices, com a chave de cada linha"
# o Sobre o autor cita o C# e o .NET porque fala do trabalho do autor, e não de um livro
alheio=$(grep -rnIE --exclude=sobre-o-autor.qmd -e 'C#' -e '\.NET' -e 'dotnet' "$saida/livro/quarto/PADROES.md" "$saida/livro/quarto/CLAUDE.md" "$saida/livro/quarto/README.md" "$saida/livro/quarto/documentacoes" "$saida/livro/quarto/codigos-fontes" || true)
confere "$alheio" "" "livro/quarto: o livro gerado não cita os livros já feitos"
# as conferências ligadas pegam um capítulo com defeito, e não só passam em branco
cp -R "$saida/livro/quarto" "$saida/livro-com-defeito"
printf '# Teste {#sec-teste}\n\nHoje a API é usada. O *heap* ("monte") cresce.\n' >"$saida/livro-com-defeito/codigos-fontes/capitulos/02-teste.qmd"
printf '@online{x,\n  title = {X},\n  url = {https://exemplo.test},\n}\n' >"$saida/livro-com-defeito/codigos-fontes/referencias.bib"
printf '\nVeja o capítulo 3.\n' >>"$saida/livro-com-defeito/codigos-fontes/capitulos/02-teste.qmd"
for defeito in aspas siglas versoes fontes referencias; do
  confere "$(sh "$raiz/codigos-fontes/testes-de-livro/executar-conferencias.sh" "$saida/livro-com-defeito" "$defeito" >/dev/null 2>&1 && echo passa || echo reprova)" reprova "livro/quarto: $defeito pega o capítulo com defeito"
done
confere "$(grep -cx -e '## Fontes e afirmações' -e '## Figuras' -e '## Estilo das figuras' -e '## Estrutura do capítulo' -e '## Termos e língua' "$saida/livro/quarto/PADROES.md")" 5 "livro/quarto: PADROES.md sai com as regras gerais dos livros já feitos"
confere "$(existe "$saida/livro/quarto" codigos-fontes/.gitkeep)" não "livro/quarto: sem .gitkeep em codigos-fontes/ com conteúdo"
confere "$(grep -c '^## Diagramas$' "$saida/livro/quarto/PADROES.md")" 1 "livro/quarto: PADROES.md traz uma só seção Diagramas"
confere "$(grep -c '^## Diagramas do livro$' "$saida/livro/quarto/PADROES.md")" 1 "livro/quarto: PADROES.md traz a seção Diagramas do livro"
confere "$(grep -c '^## Portas sem volta' "$saida/livro/quarto/PADROES.md")" 1 "livro/quarto: PADROES.md mantém o texto do modelo comum"
confere "$(grep -c '^| Diagrama de contêineres' "$saida/livro/quarto/documentacoes/glossario.md")" 1 "livro/quarto: glossário traz os termos de diagrama"
confere "$(existe "$saida/livro/quarto" documentacoes/diagramas/README.md)" sim "livro/quarto: índice de diagramas"
confere "$(existe "$saida/livro/quarto" padroes.extra)$(existe "$saida/livro/quarto" glossario.extra)" nãonão "livro/quarto: arquivos .extra não ficam no repositório"
confere "$(grep -c 'Diagramas conferidos' "$saida/livro/quarto/.github/pull_request_template.md")" 1 "livro/quarto: modelo de PR traz Diagramas conferidos"
confere "$(sed -n '/^## Checklist$/,/^## Observações$/p' "$saida/livro/quarto/.github/pull_request_template.md" | grep -c '^- \[ \] Termos novos conferidos')" 1 "livro/quarto: checklist do PR cobra os termos novos"
confere "$(sed -n '/^## Checklist$/,/^## Observações$/p' "$saida/livro/quarto/.github/pull_request_template.md" | grep -c '^- \[ \] Textos que dizem a mesma coisa comparados')" 1 "livro/quarto: checklist do PR cobra os textos parecidos"
confere "$(grep -c '^## Diagramas$' "$saida/comum/PADROES.md" || true)" 1 "sem tipo: PADROES.md traz a seção Diagramas"
confere "$(existe "$saida/comum" documentacoes/diagramas/README.md)" sim "sem tipo: índice de diagramas"
confere "$(existe "$saida/comum" codigos-fontes/.gitkeep)" sim "sem tipo: codigos-fontes/ vazio guarda o .gitkeep"
confere "$(sh "$script" --nome teste_tipo_comum --descricao teste --tipo comum --destino "$saida/tipo-comum" --visibilidade privado --simular >/dev/null 2>&1 && echo aceita || echo recusa)" recusa "--tipo comum: recusa"
confere "$(existe "$(dirname "$script")/../../modelos" generico)" não "sem a pasta generico/"
for invalido in backend generico ../modelos/comum backend/dotnet/x; do
  confere "$(sh "$script" --nome teste_invalido --descricao teste --tipo "$invalido" --destino "$saida/invalido" --visibilidade privado --simular >/dev/null 2>&1 && echo aceita || echo recusa)" recusa "--tipo $invalido: recusa"
done
# No sh do macOS, a faixa a-z de um case aceita maiúscula e letra com acento quando o terminal não está em C
cria_em() { # cria_em <idioma> <nome> <tipo> <pasta>
  LC_ALL=$1 sh "$script" --nome "$2" --descricao teste --tipo "$3" --destino "$saida/$4" --visibilidade privado --simular >"$saida/saida-do-idioma" 2>&1 && echo aceita || echo recusa
}
for idioma in C pt_BR.UTF-8; do
  for invalido in Backend/dotnet backend/dotNet backend/dótnet backend/dotnet/x /backend backend/ ../modelos; do
    confere "$(cria_em "$idioma" teste_idioma "$invalido" invalido):$(grep -c 'tipo inválido' "$saida/saida-do-idioma")" recusa:1 "$idioma: --tipo $invalido é inválido"
  done
  confere "$(cria_em "$idioma" teste_açaí backend/dotnet invalido):$(grep -c 'o nome só pode ter letras' "$saida/saida-do-idioma")" recusa:1 "$idioma: --nome com acento é inválido"
  confere "$(cria_em "$idioma" Teste_Idioma-1.0 backend/dotnet "idioma-$idioma")" aceita "$idioma: --nome com maiúscula, número, ponto e hífen passa"
done
confere "$(grep -c -- '--enable-discussions=false' "$script")" 1 "repositório real nasce com o Discussions desligado"

# Visibilidade: licença padrão, troca pela --licenca e parâmetro obrigatório
simula() {
  caso=$1; shift
  if sh "$script" --nome "teste_$caso" --descricao "teste" --destino "$saida/vis-$caso" --simular "$@" >/dev/null 2>&1; then echo 0; else echo 1; fi
}
primeira_linha() { head -1 "$saida/vis-$1/LICENSE" 2>/dev/null || echo sem-licenca; }
confere "$(simula publico --visibilidade publico)" 0 "público: simulação roda"
confere "$(grep -c "GNU AFFERO GENERAL PUBLIC LICENSE" "$saida/vis-publico/LICENSE")" 1 "público: AGPL-3.0 por padrão"
confere "$(cmp -s "$saida/vis-publico/LICENSE" "$(dirname "$script")/licencas/agpl-3.0.txt" && echo igual || echo diferente)" igual "público: texto oficial da AGPL-3.0, sem modificações"
confere "$(simula livro --visibilidade publico --tipo livro/quarto)" 0 "livro público: simulação roda"
confere "$(grep -c "Todos os direitos reservados" "$saida/vis-livro/LICENSE")" 1 "livro público: todos os direitos reservados por padrão"
confere "$(simula mit --visibilidade publico --licenca mit)" 0 "público com --licenca mit: simulação roda"
confere "$(primeira_linha mit)" "MIT License" "--licenca mit continua disponível"
confere "$(simula privado --visibilidade privado)" 0 "privado: simulação roda"
confere "$(grep -c "Todos os direitos reservados" "$saida/vis-privado/LICENSE")" 1 "privado: todos os direitos reservados por padrão"
confere "$(simula troca --visibilidade publico --licenca reservados)" 0 "público com --licenca reservados: simulação roda"
confere "$(grep -c "Todos os direitos reservados" "$saida/vis-troca/LICENSE")" 1 "--licenca troca a licença padrão"
confere "$(simula sem)" 1 "sem --visibilidade: recusa"
confere "$(simula errada --visibilidade interno)" 1 "visibilidade desconhecida: recusa"
confere "$(grep -c 'aplicar-protecao.sh' "$script")" 1 "ruleset aplicado só num lugar do script"
# shellcheck disable=SC2016 # o $visibilidade é texto procurado no script, não deve expandir aqui
confere "$(grep -A1 'if \[ "$visibilidade" = publico \]; then$' "$script" | grep -c aplicar-protecao)" 1 "ruleset só para repositório público"
# shellcheck disable=SC2016 # texto procurado no script
confere "$(grep -c 'aplicar-protecao.sh" "$dono/$nome" --tipo "${tipo:-sem-tipo}" ' "$script")" 1 "ruleset com as checagens do tipo do repositório"
confere "$(grep -c 'vulnerability-alerts"' "$script")" 1 "repositório real nasce com o Dependency graph ligado"

# ADR001 do kit: todo repositório nasce com ele, no índice, com a data de hoje e com links para ADRs que existem no central
raiz_adrs="$raiz/documentacoes/registros-de-decisao-de-arquitetura"
for tipo in comum backend/dotnet frontend/node livro/quarto; do
  adr="$saida/$tipo/documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md"
  confere "$(existe "$saida/$tipo" documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md)" sim "$tipo: ADR001 do kit"
  confere "$(grep -c '^| \[ADR001\](ADR001-adota-o-kit-do-repositorio-central.md) | Adota o kit do repositório central | Aceito |$' "$saida/$tipo/documentacoes/registros-de-decisao-de-arquitetura/README.md")" 1 "$tipo: o índice dos ADRs lista o ADR001"
  confere "$(grep -cE '^- \*\*Data:\*\* [0-9]{4}-[0-9]{2}-[0-9]{2}$' "$adr")" 1 "$tipo: ADR001 com a data de criação no formato AAAA-MM-DD"
  links=$(grep -o 'https://github\.com/[^/]*/[^/]*/blob/main/documentacoes/registros-de-decisao-de-arquitetura/ADR[0-9]*-[a-z0-9-]*\.md' "$adr" | sed 's|.*/registros-de-decisao-de-arquitetura/||')
  confere "$(printf '%s\n' "$links" | grep -c .)" 4 "$tipo: ADR001 cita quatro ADRs do central"
  inexistentes=""
  for arquivo_adr in $links; do [ -f "$raiz_adrs/$arquivo_adr" ] || inexistentes="$inexistentes $arquivo_adr"; done
  confere "${inexistentes:-nenhum}" nenhum "$tipo: os links do ADR001 apontam para arquivos que existem no central"
  confere "$(printf '%s\n' "$links" | sed 's/-.*//' | tr '\n' ' ')" "ADR005 ADR008 ADR010 ADR012 " "$tipo: ADR001 cita os ADRs 005, 008, 010 e 012"
done
confere "$(grep -c 'danieldantasdev/claude-code-vertical_marketplace-skills-agents-hooks_personal-toolkit_github-actions_posix-sh-2024/blob/main' "$saida/comum/documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md")" 4 "ADR001 aponta para o repositório central padrão"
sh "$script" --nome teste_marketplace --descricao teste --marketplace outro-dono/outro-central --destino "$saida/outro-central" --visibilidade privado --simular >/dev/null 2>&1
confere "$(grep -c 'github.com/outro-dono/outro-central/blob/main' "$saida/outro-central/documentacoes/registros-de-decisao-de-arquitetura/ADR001-adota-o-kit-do-repositorio-central.md")" 4 "ADR001 segue o --marketplace"
confere "$(grep -c '^| — | — | — |$' "$saida/comum/documentacoes/registros-de-decisao-de-arquitetura/README.md" || true)" 0 "o índice dos ADRs não guarda a linha vazia"

# Lista do que o projeto novo precisa mudar: a mesma na simulação, na tarefa inicial e no fim da criação
listas="$(dirname "$script")/lista-do-que-mudar"
fake="$saida/fake-gh"
mkdir -p "$fake"
cat >"$fake/gh" <<'FIM'
#!/bin/sh
# gh simulado: cria tudo com sucesso, guarda o corpo da tarefa inicial e, com GH_FALHA=tarefa, recusa criá-la
case "$*" in
  "auth status"*) exit 0 ;;
  "api user"*) echo teste-dono; exit 0 ;;
  "repo view"*) exit 1 ;;
  *setIssueFieldValue*) printf '%s\n' "$*" >"$FAKE_CORPO.campos"; exit 0 ;;
  *"issueFields(first"*) echo '{"data":{"repository":{"issue":{"id":"I_1"},"issueFields":{"nodes":[{"id":"C_p","name":"Prioridade","options":[{"id":"p","name":"Média"}]},{"id":"C_e","name":"Esforço","options":[{"id":"e","name":"Baixo"}]},{"id":"C_i","name":"Data de início"},{"id":"C_f","name":"Data de entrega"},{"id":"C_h","name":"Estimativa (horas)"},{"id":"C_m","name":"Modelo sugerido","options":[{"id":"sonnet","name":"Sonnet"}]},{"id":"C_r","name":"Esforço de raciocínio","options":[{"id":"medio","name":"Médio"}]}]}}}}'; exit 0 ;;
  "api repos/teste-dono/teste/issues/1 --jq "*) cat "$FAKE_CORPO"; exit 0 ;;
  "api -X PATCH repos/teste-dono/teste/issues/1 "*) cp "${6#body=@}" "$FAKE_CORPO.final"; exit 0 ;;
esac
if [ "$1 $2" = "issue create" ]; then
  [ "${GH_FALHA:-}" != tarefa ] || exit 1
  while [ $# -gt 0 ]; do
    [ "$1" != --body-file ] || cp "$2" "$FAKE_CORPO"
    shift
  done
  echo https://github.com/teste-dono/teste/issues/1
fi
exit 0
FIM
chmod +x "$fake/gh"
for tipo in comum backend/dotnet frontend/node livro/quarto; do
  arquivo=$(printf %s "$tipo" | tr / -)
  if [ "$tipo" = comum ]; then opcao_tipo=""; arquivo_tipo=/dev/null; else opcao_tipo="--tipo $tipo"; arquivo_tipo="$listas/$arquivo.txt"; fi
  esperado=$(cat "$listas/comum.txt" "$arquivo_tipo" "$listas/final.txt" | wc -l | tr -d ' ')
  corpo="$saida/corpo-$arquivo.md"
  # shellcheck disable=SC2086 # opcao_tipo vazio some de propósito
  FAKE_CORPO="$corpo" PATH="$fake:$PATH" sh "$script" --nome "teste_real_$arquivo" --descricao teste $opcao_tipo --projeto 1 \
    --destino "$saida/real-$arquivo" --visibilidade privado >"$saida/real-$arquivo.out" 2>&1 && s=0 || s=$?
  confere "$s" 0 "$tipo: criação com gh simulado roda"
  confere "$(grep -c '^- \[ \] ' "$corpo")" "$esperado" "$tipo: a tarefa inicial traz a lista do que mudar (comum, tipo e conferência final)"
  confere "$(grep -c '^  - ' "$saida/real-$arquivo.out")" "$esperado" "$tipo: o fim da criação mostra a mesma lista"
  if [ "$arquivo" = livro-quarto ]; then aviso_esperado=1; else aviso_esperado=0; fi
  confere "$(grep -c '^Visibilidade do livro: ' "$saida/real-$arquivo.out" || true)" "$aviso_esperado" "$tipo: o fim da criação mostra o aviso de visibilidade só no livro"
  confere "$(grep -cE 'v[0-9]+\.[0-9]+' "$corpo" || true)" 0 "$tipo: a tarefa inicial não escreve número de versão"
  confere "$(grep -c 'Conferir que nenhum' "$corpo")" 1 "$tipo: a tarefa inicial pede a conferência de que nada ficou por preencher"
  confere "$(grep -c 'C_p.*C_m",singleSelectOptionId:"sonnet"},{fieldId:"C_r",singleSelectOptionId:"medio"' "$corpo.campos")" 1 "$tipo: a tarefa inicial tem os campos preenchidos, com o modelo sugerido e o esforço de raciocínio"
  confere "$(head -1 "$corpo.final" | grep -c '^\*\*Modelo sugerido:\*\* Sonnet, esforço de raciocínio médio\. Motivo: ')" 1 "$tipo: e a mesma sugestão na primeira linha do descritivo"
  # shellcheck disable=SC2086
  sh "$script" --nome "teste_lista_$arquivo" --descricao teste $opcao_tipo --destino "$saida/lista-$arquivo" --visibilidade privado --simular >"$saida/lista-$arquivo.out" 2>&1
  confere "$(grep -c '^  - ' "$saida/lista-$arquivo.out")" "$esperado" "$tipo: a simulação mostra a lista do que mudar"
  if [ "$arquivo" = livro-quarto ]; then aviso_esperado=1; else aviso_esperado=0; fi
  confere "$(grep -c '^Visibilidade do livro: ' "$saida/lista-$arquivo.out" || true)" "$aviso_esperado" "$tipo: a simulação mostra o aviso de visibilidade só no livro"
done
confere "$(grep -c '\.NET' "$saida/corpo-backend-dotnet.md")" 1 "backend/dotnet: a tarefa traz o item do projeto .NET"
confere "$(grep -c 'projeto Node' "$saida/corpo-frontend-node.md")" 1 "frontend/node: a tarefa traz o item do projeto Node"
confere "$(grep -c 'Trocar o título do livro em .codigos-fontes/_quarto\.yml.' "$saida/corpo-livro-quarto.md")" 1 "livro/quarto: a tarefa traz o item do título do livro"
confere "$(grep -cE '\.NET|projeto Node|_quarto\.yml' "$saida/corpo-comum.md" || true)" 0 "sem tipo: a tarefa não traz item de outro modelo"
confere "$(grep -cE '\.NET|_quarto\.yml' "$saida/corpo-frontend-node.md" || true)" 0 "frontend/node: a tarefa não traz item de outro modelo"
tail -1 "$saida/corpo-comum.md" | grep -q 'Conferir que nenhum' && ultimo=sim || ultimo=não
confere "$ultimo" "não" "sem tipo: a conferência final não é a última linha do corpo (o corpo termina no critério de pronto)"
confere "$(grep -n '^- \[ \] ' "$saida/corpo-comum.md" | tail -1 | grep -c 'Conferir que nenhum')" 1 "sem tipo: a conferência final é o último item da lista"
# gh que recusa criar a tarefa inicial: a criação falha, depois de chamar o gh, sem dizer que terminou nem mostrar a lista
FAKE_CORPO="$saida/corpo-falha.md" GH_FALHA=tarefa PATH="$fake:$PATH" sh "$script" --nome teste_falha --descricao teste --projeto 1 \
  --destino "$saida/real falha" --visibilidade privado >"$saida/falha.out" 2>&1 && saida_falha=0 || saida_falha=$?
confere "$saida_falha" 1 "gh que recusa criar a tarefa inicial: a criação falha (destino com espaço no caminho)"
confere "$(grep -c 'Repositório criado' "$saida/falha.out" || true)" 0 "gh que recusa criar a tarefa inicial: não diz que terminou"
confere "$(grep -c '^  - ' "$saida/falha.out" || true)" 0 "gh que recusa criar a tarefa inicial: não mostra a lista no fim"
confere "$(grep -c 'Milestone:' "$saida/falha.out" || true)" 0 "gh que recusa criar a tarefa inicial: a falha vem da tarefa, depois da milestone"
confere "$(grep -c '^Visibilidade do livro: ' "$saida/falha.out" || true)" 0 "gh que recusa criar a tarefa inicial: não mostra o aviso de visibilidade no fim"
# lista ausente: recusa antes de criar qualquer coisa. Os casos sem lista rodam numa cópia do plugin
copia="$saida/copia-do-plugin"
cp -R "$raiz/codigos-fontes/plugins/base" "$copia"
script_copia="$copia/skills/github-criar-repositorio/criar-repositorio.sh"
listas_copia="$copia/skills/github-criar-repositorio/lista-do-que-mudar"
sh "$script_copia" --nome teste_copia --descricao teste --tipo livro/quarto --destino "$saida/com-lista" --visibilidade privado --simular >/dev/null 2>&1 && saida_copia=0 || saida_copia=$?
confere "$saida_copia" 0 "a cópia do plugin, com as listas, roda"
mv "$listas_copia/livro-quarto.txt" "$saida/livro-quarto.txt.guardado"
sh "$script_copia" --nome teste_sem_lista --descricao teste --tipo livro/quarto --destino "$saida/sem-lista" --visibilidade privado --simular >"$saida/sem-lista.out" 2>&1 && saida_sem=0 || saida_sem=$?
mv "$saida/livro-quarto.txt.guardado" "$listas_copia/livro-quarto.txt"
confere "$saida_sem" 1 "tipo sem lista do que mudar: recusa"
confere "$(existe "$saida" sem-lista)" não "tipo sem lista do que mudar: nada é montado"
# README.md do --conteudo: cai em codigos-fontes/, e o aviso e o item da lista só aparecem quando há README na raiz do conteúdo
mkdir -p "$saida/conteudo com espaço/com-readme" "$saida/conteudo com espaço/sem-readme/docs" "$saida/conteudo com espaço/so-em-subpasta/docs"
printf '# do conteúdo\n' >"$saida/conteudo com espaço/com-readme/README.md"
printf 'x\n' >"$saida/conteudo com espaço/sem-readme/arquivo.txt"
printf '# subpasta\n' >"$saida/conteudo com espaço/so-em-subpasta/docs/README.md"
mkdir -p "$saida/conteudo com espaço/readme-minusculo"; printf '# minúsculo\n' >"$saida/conteudo com espaço/readme-minusculo/readme.md"
for caso in com-readme readme-minusculo sem-readme so-em-subpasta; do
  FAKE_CORPO="$saida/corpo-$caso.md" PATH="$fake:$PATH" sh "$script" --nome "teste_conteudo_$caso" --descricao teste --projeto 1 \
    --conteudo "$saida/conteudo com espaço/$caso" --destino "$saida/conteudo-$caso" --visibilidade privado >"$saida/conteudo-$caso.out" 2>&1 && s=0 || s=$?
  confere "$s" 0 "conteúdo $caso: criação roda"
done
confere "$(grep -c 'aviso: o README.md do conteúdo ficou dentro de codigos-fontes/' "$saida/conteudo-com-readme.out")" 1 "conteúdo com README.md: o script avisa onde ele caiu"
confere "$(grep -c 'aviso: o README.md do conteúdo ficou dentro de codigos-fontes/' "$saida/conteudo-readme-minusculo.out")" 1 "conteúdo com readme.md em minúsculas: o script avisa"
confere "$(head -1 "$saida/conteudo-com-readme/README.md")" "# teste_conteudo_com-readme" "conteúdo com README.md: a raiz fica com o README do modelo"
confere "$(head -1 "$saida/conteudo-com-readme/codigos-fontes/README.md")" "# do conteúdo" "conteúdo com README.md: o do conteúdo fica em codigos-fontes/"
confere "$(grep -c 'Decidir qual .README.md. fica na raiz' "$saida/corpo-com-readme.md")" 1 "conteúdo com README.md: a tarefa inicial traz o item"
confere "$(grep -c '^  - Decidir qual .README.md. fica na raiz' "$saida/conteudo-com-readme.out")" 1 "conteúdo com README.md: o fim da criação mostra o item"
confere "$(grep -m1 '^- \[ \] ' "$saida/corpo-com-readme.md" | grep -c 'Decidir qual')" 1 "conteúdo com README.md: o item vem primeiro, antes de reescrever o README"
# .zip: README na raiz, dentro da pasta única que o envolve (GitHub, macOS) e sem README
if command -v zip >/dev/null 2>&1; then
  zips="$saida/conteudo com espaço/zips"
  mkdir -p "$zips/a/proj" "$zips/b/proj" "$zips/c"
  printf '# zip\n' >"$zips/a/proj/README.md"; printf 'x\n' >"$zips/b/proj/arquivo.txt"; printf '# zip\n' >"$zips/c/README.md"
  (cd "$zips/a" && zip -q -r "$zips/com-pasta.zip" proj); (cd "$zips/b" && zip -q -r "$zips/sem-readme.zip" proj); (cd "$zips/c" && zip -q -r "$zips/na-raiz.zip" README.md)
  for caso in com-pasta sem-readme na-raiz; do
    FAKE_CORPO="$saida/corpo-zip-$caso.md" PATH="$fake:$PATH" sh "$script" --nome "teste_zip_$caso" --descricao teste --projeto 1 \
      --conteudo "$zips/$caso.zip" --destino "$saida/zip-$caso" --visibilidade privado >"$saida/zip-$caso.out" 2>&1 && s=0 || s=$?
    confere "$s" 0 "conteúdo .zip $caso: criação roda"
  done
  for caso in com-pasta na-raiz; do
    confere "$(grep -c 'aviso: o README.md do conteúdo ficou dentro de codigos-fontes/' "$saida/zip-$caso.out")$(grep -c 'Decidir qual .README.md. fica na raiz' "$saida/corpo-zip-$caso.md")" 11 "conteúdo .zip $caso: aviso e item na tarefa"
  done
  confere "$(grep -c 'Decidir qual\|aviso: o README.md' "$saida/corpo-zip-sem-readme.md" "$saida/zip-sem-readme.out" | grep -vc ':0$' || true)" 0 "conteúdo .zip sem README: sem aviso e sem item"
  # A pasta única com acento: sem o idioma na máquina (como no CI do Linux), o unzip não lista o nome certo, e o caso é pulado
  mkdir -p "$zips/d/coleção"; printf '# do conteúdo\n' >"$zips/d/coleção/README.md"; (cd "$zips/d" && zip -q -r "$zips/com-acento.zip" coleção)
  if LC_ALL=pt_BR.UTF-8 unzip -Z1 "$zips/com-acento.zip" | grep -qxF 'coleção/README.md'; then
    LC_ALL=pt_BR.UTF-8 FAKE_CORPO="$saida/corpo-zip-com-acento.md" PATH="$fake:$PATH" sh "$script" --nome teste_zip_com_acento --descricao teste --projeto 1 \
      --conteudo "$zips/com-acento.zip" --destino "$saida/zip-com-acento" --visibilidade privado >"$saida/zip-com-acento.out" 2>&1 && s=0 || s=$?
    confere "$s:$(grep -c 'aviso: o README.md do conteúdo ficou dentro de codigos-fontes/' "$saida/zip-com-acento.out")" 0:1 "conteúdo .zip com pasta única com acento, em UTF-8: aviso do README"
  else
    echo "pulado: o unzip não lista nome com acento em pt_BR.UTF-8 nesta máquina"
  fi
else
  echo "pulado: zip não encontrado, sem os casos de .zip"
fi
for caso in sem-readme so-em-subpasta; do
  confere "$(grep -c 'Decidir qual\|aviso: o README.md' "$saida/corpo-$caso.md" "$saida/conteudo-$caso.out" | grep -vc ':0$' || true)" 0 "conteúdo $caso: sem aviso e sem item do README"
done
confere "$(grep -c 'Decidir qual' "$saida/corpo-comum.md" || true)" 0 "sem --conteudo: sem item do README"
for arquivo_lista in comum final readme-do-conteudo; do
  mv "$listas_copia/$arquivo_lista.txt" "$saida/$arquivo_lista.txt.guardado"
  sh "$script_copia" --nome "teste_sem_$arquivo_lista" --descricao teste --destino "$saida/sem-$arquivo_lista" --visibilidade privado --simular >/dev/null 2>&1 && saida_sem=0 || saida_sem=$?
  mv "$saida/$arquivo_lista.txt.guardado" "$listas_copia/$arquivo_lista.txt"
  confere "$saida_sem" 1 "sem $arquivo_lista.txt na lista do que mudar: recusa"
done

# o CLAUDE.md do livro sai com os marcadores preenchidos, o número do Project e uma seção Comandos pronta
confere "$(grep -c '{{' "$saida/livro/quarto/CLAUDE.md" || true)" 0 "livro/quarto: o CLAUDE.md não deixa marcador {{...}}"
confere "$(grep -c '^## Comandos' "$saida/livro/quarto/CLAUDE.md")" 1 "livro/quarto: o CLAUDE.md traz a seção Comandos"
confere "$(grep -c 'quarto render --to epub' "$saida/livro/quarto/CLAUDE.md")" 1 "livro/quarto: o CLAUDE.md traz o comando de render do EPUB"
confere "$(grep -c '(preencher' "$saida/livro/quarto/CLAUDE.md" || true)" 0 "livro/quarto: o CLAUDE.md não deixa nada por preencher"

mudados=$(find "$raiz" \( -path "$raiz/.git" -o -path "$raiz/.claude/worktrees" \) -prune -o -newer "$marca" -print)
confere "$mudados" "" "nada mudou no repositório durante o teste, por ele ou por outro processo"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
