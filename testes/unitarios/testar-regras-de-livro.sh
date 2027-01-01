#!/bin/sh
# Testes das regras de arquitetura de livro (codigos-fontes/testes-de-livro/regra-*.sh): um livro
# de mentira passa em todas, e cada regra falha quando recebe o defeito de propósito.
# Uso: sh testes/unitarios/testar-regras-de-livro.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
regras="$raiz/codigos-fontes/testes-de-livro"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# O livro de mentira, com um capítulo, uma figura, um exemplo e o teste dele.
base="$tmp/base"
mkdir -p "$base/codigos-fontes/capitulos" "$base/codigos-fontes/figuras" "$base/codigos-fontes/codigo/cap01-ex" \
  "$base/documentacoes" "$base/testes/integracoes/ExemplosDoLivro.Testes"
: >"$base/LICENSE"
: >"$base/README.md"
: >"$base/.gitignore"
cat >"$base/codigos-fontes/_quarto.yml" <<'X'
project:
  type: book
book:
  chapters:
    - index.qmd
    - capitulos/01-a.qmd
    - referencias.qmd
bibliography: referencias.bib
X
printf '# Prefácio\n' >"$base/codigos-fontes/index.qmd"
printf '# Referências\n' >"$base/codigos-fontes/referencias.qmd"
cat >"$base/codigos-fontes/capitulos/01-a.qmd" <<'X'
# Capítulo

Fato [@chave-um; @chave-dois]. Veja a @fig-um. Contato: alguem@example.com e a diretiva `@rendermode`.

![Legenda. Fonte: [@chave-um].](../figuras/f.svg){#fig-um fig-alt="Descrição com @rendermode"}

```csharp
var texto = @"não é citação";
```
X
printf '@book{chave-um,\n  title={Um}\n}\n@book{chave-dois,\n  title={Dois}\n}\n' >"$base/codigos-fontes/referencias.bib"
printf '<svg xmlns="http://www.w3.org/2000/svg"/>\n' >"$base/codigos-fontes/figuras/f.svg"
printf '<Project Sdk="Microsoft.NET.Sdk"/>\n' >"$base/codigos-fontes/codigo/cap01-ex/Ex.csproj"
printf 'Console.WriteLine("oi");\n' >"$base/codigos-fontes/codigo/cap01-ex/Program.cs"
printf 'class T { void A() { ExecutorDeExemplos.CopiarExemplo("cap01-ex"); } }\n' >"$base/testes/integracoes/ExemplosDoLivro.Testes/Capitulo01Testes.cs"
printf '<Project Sdk="Microsoft.NET.Sdk"/>\n' >"$base/testes/integracoes/ExemplosDoLivro.Testes/ExemplosDoLivro.Testes.csproj"

mkdir -p "$base/documentacoes/diagramas/contexto"
printf '| Visão geral | Contexto | [visao-geral](contexto/visao-geral.md) | Quem está ao redor? | 2026-12-18 |\n' >"$base/documentacoes/diagramas/README.md"
printf '# Visão geral\n\n- **Última conferência:** 2026-12-18\n' >"$base/documentacoes/diagramas/contexto/visao-geral.md"

caso() { rm -rf "$tmp/caso"; cp -R "$base" "$tmp/caso"; }
# roda <regra>: versiona o caso e devolve o código de saída; a saída fica em $tmp/saida
roda() {
  (cd "$tmp/caso" && rm -rf .git && git init -q && git add -A)
  sh "$regras/$1" "$tmp/caso" >"$tmp/saida" 2>&1
  echo $?
}
menciona() { grep -c -- "$1" "$tmp/saida" || true; }

for regra in regra-01-raiz regra-02-chaves regra-03-capitulos regra-04-exemplos-e-testes regra-05-independencia regra-06-figuras regra-07-marcas-de-processo regra-08-diagramas regra-09-capa regra-10-pagina-do-autor; do
  caso; confere "$(roda "$regra.sh")" 0 "$regra: livro de mentira passa"
done

# 1. raiz
caso; : >"$tmp/caso/solto.txt"
confere "$(roda regra-01-raiz.sh)" 1 "regra 1: arquivo solto na raiz reprova"
confere "$(menciona solto.txt)" 1 "regra 1: a mensagem cita o arquivo"

# 2. chaves
caso; printf '\nOutro fato [@inexistente].\n' >>"$tmp/caso/codigos-fontes/capitulos/01-a.qmd"
confere "$(roda regra-02-chaves.sh)" 1 "regra 2: chave citada sem entrada reprova"
confere "$(menciona inexistente)" 1 "regra 2: a mensagem cita a chave"
caso; printf '@book{sobrando,\n  title={X}\n}\n' >>"$tmp/caso/codigos-fontes/referencias.bib"
confere "$(roda regra-02-chaves.sh)" 1 "regra 2: entrada do .bib que ninguém cita reprova"
confere "$(menciona sobrando)" 1 "regra 2: a mensagem cita a entrada"
# As referências cruzadas do Quarto não são chaves do .bib: cada prefixo reservado, um por um
for p in fig tbl lst eq sec thm lem cor prp cnj def exm exr sol rem alg prf nte tip wrn imp cau Fig Def Thm; do
  caso; printf '\nVeja @%s-um e [-@%s-dois].\n' "$p" "$p" >>"$tmp/caso/codigos-fontes/capitulos/01-a.qmd"
  confere "$(roda regra-02-chaves.sh)" 0 "regra 2: a referência @$p- passa"
done
# A chave que só se parece com um prefixo continua reprovando: sem o hífen, ou com o prefixo no meio
caso; printf '\nVeja [@definicao2020], [@exemplo-um], [@redef-um] e [@DEF-um].\n' >>"$tmp/caso/codigos-fontes/capitulos/01-a.qmd"
confere "$(roda regra-02-chaves.sh)" 1 "regra 2: chave parecida com prefixo reprova"
confere "$(menciona 'DEF-um definicao2020 exemplo-um redef-um')" 1 "regra 2: a mensagem cita as quatro chaves parecidas"

# 3. capítulos
caso; rm "$tmp/caso/codigos-fontes/capitulos/01-a.qmd"
confere "$(roda regra-03-capitulos.sh)" 1 "regra 3: capítulo listado e ausente reprova"
caso; printf '# Órfão\n' >"$tmp/caso/codigos-fontes/capitulos/02-orfao.qmd"
confere "$(roda regra-03-capitulos.sh)" 1 "regra 3: .qmd fora do _quarto.yml reprova"
confere "$(menciona 02-orfao)" 1 "regra 3: a mensagem cita o órfão"
# com_partes <título como no YAML>...: o caso com uma parte por título, cada uma com um capítulo
com_partes() {
  caso
  {
    printf 'book:\n  chapters:\n    - index.qmd\n'
    n=0
    for titulo in "$@"; do
      n=$((n + 1))
      printf '# Um\n' >"$tmp/caso/codigos-fontes/capitulos/p$n.qmd"
      printf '    - part: %s\n      chapters:\n        - capitulos/p%s.qmd\n' "$titulo" "$n"
    done
    printf '    - capitulos/01-a.qmd\n    - referencias.qmd\n'
  } >"$tmp/caso/codigos-fontes/_quarto.yml"
}
com_partes '"Parte I · Antes do C\\\\#"' "'Parte II · Dois'" 'Parte III · Três # nota' '"Parte IV · Quatro"' '"Parte V · Cinco"' '"Parte VI · Seis"' '"Parte VII · Sete"' '"Parte VIII · Oito"' '"Parte IX · Nove"' '"Parte X · Dez"' '"Parte XI · Onze"'
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: onze partes com o número na ordem passam"
com_partes '"Parte I · Um"' '"Nome sem número"'
confere "$(roda regra-03-capitulos.sh)" 1 "regra 3: parte sem o número no título reprova"
confere "$(menciona '"Nome sem número" (esperado "Parte II · Nome")')" 1 "regra 3: a mensagem cita a parte e o que se esperava"
com_partes '"Parte I · Um"' '"Parte III · Três"'
confere "$(roda regra-03-capitulos.sh)" 1 "regra 3: parte com o número fora da ordem reprova"
for titulo in '"Parte 1 · Um"' '"Parte I: Um"' '"Parte I - Um"' '"Parte I · "' '"PARTE I · Um"' '""' '"A Parte I · Um"' '"Parte I ·   "' '"Parte I · " # nota "x"' 'Parte I · # nota'; do
  com_partes "$titulo"
  confere "$(roda regra-03-capitulos.sh)" 1 "regra 3: a parte $titulo reprova"
done
com_partes '  "Parte I · Um"' '"Parte II · Dois"'
sed 's/- part: "Parte II/-   part: "Parte II/; s/^      chapters:/        chapters:/' "$tmp/caso/codigos-fontes/_quarto.yml" >"$tmp/espacos"
cp "$tmp/espacos" "$tmp/caso/codigos-fontes/_quarto.yml"
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: espaços a mais antes do part: e do título não mudam nada"
sed 's/Parte II · Dois/Dois/' "$tmp/espacos" >"$tmp/caso/codigos-fontes/_quarto.yml"
confere "$(roda regra-03-capitulos.sh)" 1 "regra 3: com espaços a mais antes do part:, a parte sem o número reprova"
com_partes '"Parte I · O arquivo .qmd por dentro"'
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: o nome da parte que só cita .qmd passa"
com_partes 'C# moderno' '"Outra"'
confere "$(roda regra-03-capitulos.sh)$(menciona '"C# moderno" (esperado "Parte I · Nome"); "Outra" (esperado')" 11 "regra 3: a mensagem cita as duas partes erradas, com a cerquilha do nome"
com_partes '"Parte I · Um"'
printf 'format:\n  html:\n    part: outra coisa\n' >>"$tmp/caso/codigos-fontes/_quarto.yml"
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: o part: de fora do book não é parte do livro"
com_partes '"Parte I · Um"'
printf '# nota\n    - chapters:\n        - capitulos/01-a.qmd\n      part: "Sem número"\n' >>"$tmp/caso/codigos-fontes/_quarto.yml"
confere "$(roda regra-03-capitulos.sh)$(menciona '"Sem número" (esperado "Parte II')" 11 "regra 3: a parte depois de um comentário e com o part: abaixo dos capítulos é vista"
com_partes 'capitulos/parte.qmd  '
printf 'Texto com # Outro no meio.\n\n#  Parte I · Um {.unnumbered}  \n\n# Outro título\n' >"$tmp/caso/codigos-fontes/capitulos/parte.qmd"
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: parte em arquivo, com espaço sobrando na linha, passa"
com_partes capitulos/parte.qmd
printf '# Parte I · {.unnumbered}  \n' >"$tmp/caso/codigos-fontes/capitulos/parte.qmd"
confere "$(roda regra-03-capitulos.sh)" 1 "regra 3: parte em arquivo com o número e sem o nome reprova"
printf '# Parte I · Um {.unnumbered}\n' >"$tmp/caso/codigos-fontes/capitulos/parte.qmd"
awk '{ printf "%s\r\n", $0 }' "$tmp/caso/codigos-fontes/_quarto.yml" >"$tmp/crlf"
cp "$tmp/crlf" "$tmp/caso/codigos-fontes/_quarto.yml"
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: _quarto.yml com fim de linha do Windows passa"
com_partes capitulos/parte.qmd
printf '# Parte I · Um {.unnumbered}\n' >"$tmp/caso/codigos-fontes/capitulos/parte.qmd"
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: parte em arquivo, com o número no título dele, passa"
printf '# Um\n' >"$tmp/caso/codigos-fontes/capitulos/parte.qmd"
confere "$(roda regra-03-capitulos.sh)" 1 "regra 3: parte em arquivo sem o número no título reprova"

com_partes capitulos/parte.qmd
parte="$tmp/caso/codigos-fontes/capitulos/parte.qmd"
printf -- '---\nautor: Alguém\n# nota\ntitle: "Parte I · Do cabeçalho" # nota\n---\n\n# Outro\n' >"$parte"
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: parte em arquivo com o título no cabeçalho YAML passa"
printf -- '---\ntitle: Sem número\n---\n\n# Parte I · Um\n' >"$parte"
confere "$(roda regra-03-capitulos.sh)$(menciona '"Sem número" (esperado "Parte I')" 11 "regra 3: o título do cabeçalho YAML sem o número reprova"
printf -- '---\nautor: Alguém\n---\n\ntitle: isto é texto\n\n---\n\n# Parte I · Um\n' >"$parte"
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: sem title no cabeçalho YAML, vale o primeiro título do texto"
printf -- '---\r\ntitle: Parte I · Um\r\n---\r\n' >"$parte"
confere "$(roda regra-03-capitulos.sh)" 0 "regra 3: parte em arquivo com fim de linha do Windows passa"
com_partes capitulos/parte.qmd
mv "$tmp/caso/codigos-fontes" "$tmp/caso/texto"
printf '# Parte I · Um\n' >"$tmp/caso/texto/capitulos/parte.qmd"
confere "$(sh "$regras/regra-03-capitulos.sh" "$tmp/caso" texto >/dev/null 2>&1; echo $?)" 0 "regra 3: a parte em arquivo é lida na pasta do Quarto informada"

# 4. exemplos e testes
caso; rm "$tmp/caso/testes/integracoes/ExemplosDoLivro.Testes/Capitulo01Testes.cs"
confere "$(roda regra-04-exemplos-e-testes.sh)" 1 "regra 4: exemplo sem teste reprova"
confere "$(menciona cap01-ex)" 1 "regra 4: a mensagem cita o exemplo"
printf 'cap01-ex: precisa de rede\n' >"$tmp/caso/testes/exemplos-sem-teste.txt"
confere "$(roda regra-04-exemplos-e-testes.sh)" 0 "regra 4: exemplo listado em exemplos-sem-teste.txt com motivo passa"
caso; printf 'cap01-ex:\n' >"$tmp/caso/testes/exemplos-sem-teste.txt"; rm "$tmp/caso/testes/integracoes/ExemplosDoLivro.Testes/Capitulo01Testes.cs"
confere "$(roda regra-04-exemplos-e-testes.sh)" 1 "regra 4: exemplo listado sem motivo reprova"
caso; printf 'class T { void A() { ExecutorDeExemplos.CopiarExemplo("nao-existe"); } }\n' >>"$tmp/caso/testes/integracoes/ExemplosDoLivro.Testes/Capitulo01Testes.cs"
confere "$(roda regra-04-exemplos-e-testes.sh)" 1 "regra 4: teste que copia exemplo inexistente reprova"

# 5. independência
caso; mkdir -p "$tmp/caso/codigos-fontes/codigo/cap02-outro"; printf '<Project Sdk="Microsoft.NET.Sdk"/>\n' >"$tmp/caso/codigos-fontes/codigo/cap02-outro/Outro.csproj"
printf 'class T { void A() { ExecutorDeExemplos.CopiarExemplo("cap02-outro"); } }\n' >>"$tmp/caso/testes/integracoes/ExemplosDoLivro.Testes/Capitulo01Testes.cs"
printf '<Project Sdk="Microsoft.NET.Sdk"><ItemGroup><ProjectReference Include="../cap02-outro/Outro.csproj" /></ItemGroup></Project>\n' >"$tmp/caso/codigos-fontes/codigo/cap01-ex/Ex.csproj"
confere "$(roda regra-05-independencia.sh)" 1 "regra 5: exemplo que referencia outro exemplo reprova"
caso; mkdir -p "$tmp/caso/codigos-fontes/codigo/cap01-ex/Biblioteca"; printf '<Project Sdk="Microsoft.NET.Sdk"/>\n' >"$tmp/caso/codigos-fontes/codigo/cap01-ex/Biblioteca/B.csproj"
printf '<Project Sdk="Microsoft.NET.Sdk"><ItemGroup><ProjectReference Include="Biblioteca/B.csproj" /></ItemGroup></Project>\n' >"$tmp/caso/codigos-fontes/codigo/cap01-ex/Ex.csproj"
confere "$(roda regra-05-independencia.sh)" 0 "regra 5: referência dentro da pasta do exemplo passa"
caso; printf '// lê codigos-fontes/capitulos/01-a.qmd\n' >>"$tmp/caso/testes/integracoes/ExemplosDoLivro.Testes/Capitulo01Testes.cs"
confere "$(roda regra-05-independencia.sh)" 1 "regra 5: teste que lê os capítulos reprova"

# 6. figuras
caso; sed -i.bak 's/ fig-alt="[^"]*"//' "$tmp/caso/codigos-fontes/capitulos/01-a.qmd"; rm -f "$tmp/caso/codigos-fontes/capitulos/01-a.qmd.bak"
confere "$(roda regra-06-figuras.sh)" 1 "regra 6: imagem sem fig-alt reprova"
caso; rm "$tmp/caso/codigos-fontes/figuras/f.svg"
confere "$(roda regra-06-figuras.sh)" 1 "regra 6: imagem que não existe reprova"
caso; printf '\nVeja a @fig-fantasma.\n' >>"$tmp/caso/codigos-fontes/capitulos/01-a.qmd"
confere "$(roda regra-06-figuras.sh)" 1 "regra 6: figura citada e não definida reprova"
confere "$(menciona fig-fantasma)" 1 "regra 6: a mensagem cita a figura"

# 7. marcas de processo (opcional)
caso; printf '\nFato a VERIFICAR depois.\n' >>"$tmp/caso/codigos-fontes/capitulos/01-a.qmd"
confere "$(roda regra-07-marcas-de-processo.sh)" 0 "regra 7: desligada por padrão, não reprova"
(cd "$tmp/caso" && rm -rf .git && git init -q && git add -A)
REGRAS_OPCIONAIS=1 sh "$regras/regra-07-marcas-de-processo.sh" "$tmp/caso" >"$tmp/saida" 2>&1
confere "$?" 1 "regra 7: ligada, a marca VERIFICAR reprova"

# 8. diagramas
caso; printf '# Solto\n\n- **Última conferência:** 2026-12-18\n' >"$tmp/caso/documentacoes/diagramas/contexto/solto.md"
confere "$(roda regra-08-diagramas.sh)" 1 "regra 8: diagrama fora do índice reprova"
confere "$(menciona contexto/solto.md)" 1 "regra 8: a mensagem cita o diagrama"
caso; printf '| X | Contexto | [fantasma](contexto/fantasma.md) | ? | 2026-12-18 |\n' >>"$tmp/caso/documentacoes/diagramas/README.md"
confere "$(roda regra-08-diagramas.sh)" 1 "regra 8: linha do índice sem arquivo reprova"
confere "$(menciona contexto/fantasma.md)" 1 "regra 8: a mensagem cita a linha"
caso; printf '# Visão geral\n' >"$tmp/caso/documentacoes/diagramas/contexto/visao-geral.md"
confere "$(roda regra-08-diagramas.sh)" 1 "regra 8: diagrama sem a última conferência reprova"
confere "$(menciona contexto/visao-geral.md)" 1 "regra 8: a mensagem cita o arquivo sem data"
caso; printf '# V\n\n- **Última conferência:** AAAA-MM-DD\n' >"$tmp/caso/documentacoes/diagramas/contexto/visao-geral.md"
confere "$(roda regra-08-diagramas.sh)" 1 "regra 8: data fora do formato reprova"
caso; mkdir "$tmp/caso/documentacoes/diagramas/assuntos"; printf '# A\n\n- **Última conferência:** 2026-12-18\n' >"$tmp/caso/documentacoes/diagramas/assuntos/a.md"
confere "$(roda regra-08-diagramas.sh)" 1 "regra 8: pasta que não é de um tipo reprova"
confere "$(menciona assuntos)" 2 "regra 8: a mensagem cita a pasta"
caso; rm "$tmp/caso/documentacoes/diagramas/README.md"
confere "$(roda regra-08-diagramas.sh)" 1 "regra 8: pasta de diagramas sem índice reprova"
caso; rm -rf "$tmp/caso/documentacoes/diagramas"
confere "$(roda regra-08-diagramas.sh)" 0 "regra 8: sem a pasta de diagramas passa"

# 9. capa (opcional): a cópia do gerar-capa.sh é igual à do central
roda_ligada() { # roda a regra 9 ligada no caso atual e devolve o status
  (cd "$tmp/caso" && rm -rf .git && git init -q && git add -A)
  REGRA_CAPA=1 sh "$regras/regra-09-capa.sh" "$tmp/caso" ${1:+"$1"} >"$tmp/saida" 2>&1
  echo $?
}
caso; mkdir -p "$tmp/caso/codigos-fontes/capa"; printf '#!/bin/sh\n# antigo\n' >"$tmp/caso/codigos-fontes/capa/gerar-capa.sh"
confere "$(roda regra-09-capa.sh)" 0 "regra 9: desligada por padrão, não reprova"
confere "$(roda_ligada)" 1 "regra 9: ligada, a cópia diferente reprova"
confere "$(menciona 'difere do gerar-capa.sh do central')" 1 "regra 9: a mensagem diz o que fazer"
caso; mkdir -p "$tmp/caso/codigos-fontes/capa"; cp "$regras/gerar-capa.sh" "$tmp/caso/codigos-fontes/capa/gerar-capa.sh"
confere "$(roda_ligada)" 0 "regra 9: ligada, a cópia igual passa"
confere "$(menciona 'é igual ao do central')" 1 "regra 9: a mensagem confirma a igualdade"
caso
confere "$(roda_ligada)" 0 "regra 9: ligada, sem cópia no livro passa"
caso; mkdir -p "$tmp/caso/codigos-fontes/capa"; printf '#!/bin/sh\n# antigo\n' >"$tmp/caso/codigos-fontes/capa/gerar-capa.sh"
(cd "$tmp/caso" && rm -rf .git && git init -q && git add -A)
REGRAS_OPCIONAIS=1 sh "$regras/regra-09-capa.sh" "$tmp/caso" >"$tmp/saida" 2>&1
confere "$?" 0 "regra 9: ligar só o REGRAS_OPCIONAIS não a liga"
caso; mkdir -p "$tmp/caso/outra/capa"; printf '#!/bin/sh\n# antigo\n' >"$tmp/caso/outra/capa/gerar-capa.sh"
confere "$(roda_ligada outra)" 1 "regra 9: com a pasta do Quarto diferente, a cópia diferente reprova"

# 10. página do autor (só avisa): o texto é o do modelo do central, fora a frase da saga
autor=$raiz/codigos-fontes/plugins/base/modelos/livro/quarto/codigos-fontes/sobre-o-autor.qmd
pagina=codigos-fontes/sobre-o-autor.qmd
trocar_no_autor() { # troca de sed: copia a página do modelo para o caso atual, com a troca feita
  sed "$1" "$autor" >"$tmp/caso/$pagina"
  if cmp -s "$autor" "$tmp/caso/$pagina"; then printf 'FALHA regra 10: a troca %s não mudou a página\n' "$1"; falhas=$((falhas + 1)); fi
}
passa_sem_aviso() { # descrição
  confere "$(roda regra-10-pagina-do-autor.sh) $(menciona '^::') $(menciona '^ok .*igual à do modelo')" "0 0 1" "$1"
}
avisa() { # linhas do aviso, descrição
  confere "$(roda regra-10-pagina-do-autor.sh) $(menciona "^::warning file=$pagina,line=${1%%[- ]*}::.*(linhas: $1)")" "0 1" "$2"
}
total=$(($(wc -l <"$autor")))
saga=$(grep -n 'Este livro faz parte da saga' "$autor" | cut -d: -f1)
caso; confere "$(roda regra-10-pagina-do-autor.sh) $(menciona 'sem sobre-o-autor.qmd')" "0 1" "regra 10: livro sem a página passa e diz por quê"
caso; cp "$autor" "$tmp/caso/$pagina"; passa_sem_aviso "regra 10: a página igual à do modelo passa sem aviso"
caso; trocar_no_autor 's/\*(preencher)\*/*Histórias da Computação*/'; passa_sem_aviso "regra 10: só a saga diferente não avisa"
caso; trocar_no_autor 's/\*(preencher)\*/*Histórias do ASP.NET Core*, volume 28/'; passa_sem_aviso "regra 10: saga com ponto no nome e com o volume não avisa"
caso; trocar_no_autor 's/ Este livro faz parte da saga.*//'; passa_sem_aviso "regra 10: livro fora das sagas, sem a frase, não avisa"
caso; trocar_no_autor '3s/arquiteto, analista/analista'/; avisa 3 "regra 10: o texto antigo avisa, com a linha, e não reprova"
caso; trocar_no_autor "3s/arquiteto/analista/;${total}s/Medium/Blog/"; avisa "3 $total" "regra 10: duas diferenças saem com as duas linhas"
caso; trocar_no_autor '3,4s/^.*$/Texto antigo./'; avisa 3-4 "regra 10: linhas seguidas saem como intervalo"
caso; trocar_no_autor 's/\*(preencher)\*\./*Histórias da Computação*. Frase que sobrou./'; avisa "$saga" "regra 10: texto a mais depois da frase da saga avisa"
caso; trocar_no_autor 's/Também é autor de sagas/É autor de sagas/'; avisa "$saga" "regra 10: texto antigo na mesma linha da saga avisa"
caso; trocar_no_autor "${total}d"; avisa "$((total - 1))" "regra 10: linha que falta no fim avisa, com a linha anterior"
caso; trocar_no_autor 1d; avisa 1 "regra 10: falta o começo da página, e o aviso aponta a linha 1, e não a 0"
caso; trocar_no_autor 's/\*(preencher)\*\./*Histórias da Computação*. Outra frase com *itálico* aqui./'; avisa "$saga" "regra 10: texto a mais com itálico depois da frase da saga avisa"
confere "$(menciona 'mantenha a frase da saga do livro, com o nome entre asteriscos')" 1 "regra 10: o aviso diz para manter a frase da saga e em que formato"
caso; { cat "$autor"; echo 'Linha a mais.'; } >"$tmp/caso/$pagina"; avisa $((total + 1)) "regra 10: linha que só o livro tem avisa"
caso; mkdir "$tmp/caso/outra"; sed '3s/arquiteto/analista/' "$autor" >"$tmp/caso/outra/sobre-o-autor.qmd"
confere "$(sh "$regras/regra-10-pagina-do-autor.sh" "$tmp/caso" outra 2>&1 | grep -c '^::warning file=outra/sobre-o-autor.qmd,line=3::')" 1 "regra 10: lê a pasta do Quarto pedida"
mkdir -p "$tmp/central/codigos-fontes/testes-de-livro"
cp "$regras/comum.sh" "$regras/regra-10-pagina-do-autor.sh" "$tmp/central/codigos-fontes/testes-de-livro/"
caso; cp "$autor" "$tmp/caso/$pagina"
sh "$tmp/central/codigos-fontes/testes-de-livro/regra-10-pagina-do-autor.sh" "$tmp/caso" >"$tmp/saida" 2>&1
confere "$? $(menciona '^::warning::a página do autor não foi conferida')" "0 1" "regra 10: sem o modelo no central, avisa que não conferiu"

exit "$falhas"
