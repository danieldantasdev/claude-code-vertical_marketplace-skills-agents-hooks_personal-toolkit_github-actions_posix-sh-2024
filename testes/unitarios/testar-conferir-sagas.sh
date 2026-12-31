#!/bin/sh
# Testes do conferir-sagas.sh, com uma lista de mentira em caminho com espaço.
# Uso: sh testes/unitarios/testar-conferir-sagas.sh
set -u
raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-sagas.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
repo="$tmp/com espaço"
livros="$repo/documentacoes/livros"
um=colecoes/01-a-origem
quatro=colecoes/04-as-linguas

montar() { # lista certa; cada caso estraga uma coisa
  rm -rf "$repo"
  mkdir -p "$livros/$um" "$livros/$quatro"
  printf '%s\n' '# Ideias' '' '- **Saga:** 1' '' '| Volume | Tema | Surgimento | Situação | Repositório | Marco |' '| --- | --- | --- | --- | --- | --- |' \
    '| 1 | Lógica | 1800 | Escrito | r1 | introdução da saga |' '| 2 | Redes | 1960 | Aberto | r2 | [artigo](https://a.b/c) |' '| 3 | Nuvem | 2000 | Ideia | | sem fonte; só [a precursora](https://a.b/d) |' >"$livros/$um/ideias.md"
  printf '%s\n' '# Línguas' '' '- **Saga:** 2' '' '| Volume | Tema | Surgimento | Situação | Repositório | Marco |' '| --- | --- | --- | --- | --- | --- |' \
    '| 1 | C# | 2000 | Publicado | r3 | [anúncio](http://a.b/e) |' '| 2 | Go | 2009 | Ideia | | a conferir |' >"$livros/$quatro/linguas.md"
  printf '%s\n' '# Coleção 1 · A origem' '' '| Saga | Nome | Volumes | Anos a conferir |' '| --- | --- | --- | --- |' '| 1 | [Ideias](ideias.md) | 3 | 0 |' >"$livros/$um/README.md"
  printf '%s\n' '# Coleção 4 · As línguas' '' '| Saga | Nome | Volumes | Anos a conferir |' '| --- | --- | --- | --- |' '| 2 | [Línguas](linguas.md) | 2 | 1 |' >"$livros/$quatro/README.md"
  printf '%s\n' '# Livros' '' '**Ao todo:** 2 coleções, 2 sagas e 5 volumes.' '' '- **Volumes abertos ao mesmo tempo:** no máximo 2, somando.' '' '## Coleções' '' \
    '<details>' '<summary><strong>Coleção 1 · A origem</strong> (1 saga, 3 volumes)</summary>' '' "[README da coleção]($um/README.md)" '' '| Saga | Nome | Volumes | Na capa |' '| --- | --- | --- | --- |' "| 1 | [Ideias]($um/ideias.md) | 3 | 1 |" '' '</details>' '' \
    '<details>' '<summary><strong>Coleção 4 · As línguas</strong> (1 saga, 2 volumes)</summary>' '' "[README da coleção]($quatro/README.md)" '' '| Saga | Nome | Volumes | Na capa |' '| --- | --- | --- | --- |' "| 2 | [Línguas]($quatro/linguas.md) | 2 | 1 |" '' '</details>' '' '## Fronteiras' '' '| Assunto | Um | Outro |' '| --- | --- | --- |' \
    '| Rede | Saga 1, vol. 2 (Redes) e vol. 3 (Nuvem): a ideia | Saga 2, vol. 2 (Go): a língua |' \
    '| Língua | Saga 2: cada uma cita a sua | Saga 1, vol. 1 (Lógica): a base |' '' '## Assuntos sem volume próprio' '' '| Assunto | Onde entra |' '| --- | --- |' \
    '| Fila | Saga 1, vol. 1 (Lógica): um capítulo |' '' '## Termos' '' '| Termo | Uso |' '| --- | --- |' '| Saga | livre |' >"$livros/README.md"
}
trocar() { sed "$2" "$livros/$1" >"$tmp/t" && cat "$tmp/t" >"$livros/$1"; }
faltam() { trocar "$1/README.md" "s/| [0-9]* |\$/| $2 |/"; } # pasta da coleção e quantos anos a página dela diz que faltam
juntar() { # leva a saga 2 para a coleção 1, com os README certos
  mv "$livros/$quatro/linguas.md" "$livros/$um/"; rm -r "${livros:?}/$quatro"
  printf '%s\n' "| 2 | [Línguas](linguas.md) | 2 | $1 |" >>"$livros/$um/README.md"
  sed -e '/^<summary>.*As línguas/,/^<\/details>/d' "$livros/README.md" | awk -v l="| 2 | [Línguas]($um/linguas.md) | 2 | 2 |" '/^<details>$/ && ++n == 2 { next } { print } /^\| 1 \| \[Ideias/ { print l }' >"$tmp/t"
  sed -e 's/(1 saga, 3 volumes)/(2 sagas, 5 volumes)/' -e 's/todo:\*\* 2 coleções/todo:** 1 coleção/' "$tmp/t" >"$livros/README.md"
}
caso() { # status, trecho esperado na saída, descrição e quantas linhas a saída tem (1)
  s=0
  o=$(sh "$cmd" "$repo" 2>&1) || s=$?
  confere "$s" "$1" "$3"
  if [ -n "$2" ]; then
    case "$o" in *"$2"*) confere sim sim "e diz: $2" ;; *) confere "$o" "$2" "e diz o motivo" ;; esac
    [ "$1" != 1 ] || confere "$(printf '%s\n' "$o" | wc -l | tr -d ' ')" "${4:-1}" "e só acusa isso"
  else
    confere "$o" "" "sem nenhuma saída"
  fi
}

montar; caso 0 "" "lista certa, com ano a conferir em coleção sem volume aberto"
montar; trocar "$um/ideias.md" 's/| 3 | Nuvem/| 4 | Nuvem/'; trocar README.md 's/ e vol. 3 (Nuvem)//'; caso 1 "esperado o volume 3, veio 4" "número pulado"
montar; trocar "$um/ideias.md" 's/| Ideia |/| Talvez |/'; caso 1 "situação desconhecida: Talvez" "situação fora da lista"
montar; trocar "$um/ideias.md" 's/| Escrito | r1 |/| Escrito | |/'; caso 1 "Escrito sem repositório" "volume começado sem repositório"
montar; trocar "$um/ideias.md" 's/| Ideia | |/| Aberto | r5 |/'; caso 0 "" "no limite de volumes abertos"
montar; trocar "$um/ideias.md" 's/| Ideia | |/| Aberto | r5 |/'; trocar "$quatro/linguas.md" 's/| Ideia | | a conferir |/| Aberto | r4 | [x](https:\/\/a.b) |/'; faltam "$quatro" 0; caso 1 "3 volumes abertos, acima do limite de 2" "acima do limite, somando as sagas"
for troca in 's/todo:\*\* 2 /todo:** 3 /' 's/, 2 sagas/, 3 sagas/' 's/ e 5 volumes/ e 6 volumes/' 's/ e 5 volumes\./ e 5 volumes, por ora./' '/^\*\*Ao todo/d' 's/^\*\*Ao todo.*/&~&/'; do
  montar; trocar README.md "$troca"; case "$troca" in *'~'*) tr '~' '\n' <"$livros/README.md" >"$tmp/t"; cat "$tmp/t" >"$livros/README.md" ;; esac
  caso 1 'README: a linha "Ao todo" devia ser "**Ao todo:** 2 coleções, 2 sagas e 5 volumes.", e é "' "total trocado por: $troca"
done
montar; i=3; while [ "$i" -lt 1003 ]; do i=$((i + 1)); echo "| $i | Tema $i | 2001 | Ideia | | sem fonte; nada |"; done >>"$livros/$um/ideias.md"
sed -e 's/3 volumes)/1003 volumes)/' -e 's/ideias.md) | 3 |/ideias.md) | 1003 |/' -e 's/ e 5 volumes/ e 1.005 volumes/' "$livros/README.md" >"$tmp/t"; cat "$tmp/t" >"$livros/README.md"; trocar "$um/README.md" 's/| 3 | 0 |/| 1003 | 0 |/'
caso 0 "" "total acima de mil leva o ponto e os zeros"
montar; trocar README.md 's/no máximo 2/poucos/'; caso 1 "sem o limite" "limite apagado"
montar; trocar README.md 's/ideias.md) | 3 |/ideias.md) | 4 |/'; caso 1 "README.md: a saga 1 diz 4 volumes, e a lista tem 3" "contagem errada no README geral"
montar; trocar "$um/README.md" 's/| 3 | 0 |/| 4 | 0 |/'; caso 1 "$um/README.md: a saga 1 diz 4 volumes, e a lista tem 3" "contagem errada no README da coleção"
montar; trocar README.md 's/(1 saga, 3 volumes)/(2 sagas, 3 volumes)/'; caso 1 "a coleção 1 diz 2 sagas, e a pasta tem 1" "sagas da coleção contadas errado"
montar; trocar README.md 's/(1 saga, 3 volumes)/(1 saga, 5 volumes)/'; caso 1 "a coleção 1 diz 5 volumes, e a pasta tem 3" "volumes da coleção contados errado"
montar; faltam "$quatro" 0; caso 1 "a saga 2 diz 0 anos a conferir, e a lista tem 1" "anos a conferir a menos no README da coleção"
montar; faltam "$um" 2; caso 1 "a saga 1 diz 2 anos a conferir, e a lista tem 0" "anos a conferir a mais no README da coleção"
montar; trocar README.md "s#$um/ideias.md#$quatro/linguas.md#"; caso 1 "a saga 1 aponta para $quatro/linguas.md, que não é dela" "saga aponta para o arquivo de outra"
montar; trocar "$um/README.md" 's#(ideias.md)#(outra.md)#'; caso 1 "a saga 1 aponta para $um/outra.md, que não é dela" "README da coleção aponta para arquivo que não existe"
montar; trocar README.md 's/\[Ideias\]/[Ideia]/'; caso 1 'a saga 1 se chama "Ideias", e não "Ideia"' "nome da saga trocado no README geral"
montar; trocar "$um/README.md" 's/\[Ideias\]/[Ideia]/'; caso 1 "$um/README.md: a saga 1 se chama" "nome da saga trocado no README da coleção"
montar; printf '# Outra\n\n- **Saga:** 3\n' >"$livros/$um/outra.md"; trocar README.md 's/(1 saga, 3 volumes)/(2 sagas, 3 volumes)/'; printf '%s\n' '| 3 | [Outra](outra.md) | 0 | 0 |' >>"$livros/$um/README.md"; caso 1 "README lista 2 sagas, e há 3 arquivos" "arquivo de saga fora do README geral" 2
montar; trocar "$um/README.md" '/^| 1 /d'; caso 1 "o README da coleção 1 lista 0 sagas, e a pasta tem 1" "arquivo de saga fora da README da coleção"
montar; printf '%s\n' '| 1 | [Ideias](ideias.md) | 3 | 0 |' >>"$livros/$um/README.md"; caso 1 "$um/README.md: a saga 1 aparece duas vezes" "saga repetida no README da coleção" 2
montar; trocar README.md 's/^| 2 | \[Lí/| 9 | [Lí/'; caso 1 "a saga 9 aponta para $quatro/linguas.md, que não é dela" "saga com número que nenhum arquivo tem"
montar; juntar 0; trocar "$um/linguas.md" 's/| a conferir |/| [x](https:\/\/a.b) |/'; caso 0 "" "duas sagas na mesma coleção"
trocar README.md 's/^| 2 | .*/| 1 | [Ideias](colecoes\/01-a-origem\/ideias.md) | 3 | 2 |/'; caso 1 "README.md: a saga 1 aparece duas vezes" "saga repetida no lugar de outra no README geral"
montar; juntar 0; trocar "$um/linguas.md" 's/| a conferir |/| [x](https:\/\/a.b) |/'; trocar "$um/README.md" 's/^| 2 | .*/| 1 | [Ideias](ideias.md) | 3 | 0 |/'; caso 1 "$um/README.md: a saga 1 aparece duas vezes" "saga repetida no lugar de outra no README da coleção"
montar; juntar 0; trocar "$um/linguas.md" 's/| a conferir |/| [x](https:\/\/a.b) |/'; trocar README.md 's/| 2 | 2 |$/| 2 | 1 |/'; caso 1 'README: a saga 2 diz 1 na coluna "Na capa", e é a 2ª da coleção' "número na capa repetido"
montar; trocar README.md 's/linguas.md) | 2 | 1 |/linguas.md) | 2 | 2 |/'; caso 1 'README: a saga 2 diz 2 na coluna "Na capa", e é a 1ª da coleção' "a numeração na capa recomeça em cada coleção"
montar; trocar README.md 's/ideias.md) | 3 | 1 |/ideias.md) | 3 |/'; caso 1 'README: a saga 1 diz nada na coluna "Na capa", e é a 1ª da coleção' "saga sem o número na capa"
montar; printf '# Solta\n' >"$livros/$um/solta.md"; caso 1 "$um/solta.md: sem a linha \"Saga\"" "arquivo que não é de saga na pasta da coleção"
montar; : >"$livros/$um/solta.md"; caso 1 "$um/solta.md: sem a linha \"Saga\"" "arquivo vazio na pasta da coleção"
montar; trocar "$um/ideias.md" '/^- \*\*Saga/d'; caso 1 "$um/ideias.md: sem a linha \"Saga\"" "arquivo de saga sem a linha Saga" 9
montar; trocar README.md "s#^\[README da coleção\]($um#[README da coleção]($quatro#"; caso 1 "a coleção 1 não aponta para o README da pasta dela" "link da coleção para a pasta de outra"
montar; trocar README.md '/^\[README da coleção\].*04/d'; caso 1 "a coleção 4 não aponta para o README da pasta dela" "coleção sem o link"
montar; mkdir "$livros/colecoes/01-outra"; printf '# Outra\n\n- **Saga:** 3\n' >"$livros/colecoes/01-outra/outra.md"; caso 1 "a coleção 1 tem duas pastas: 01-a-origem e 01-outra" "duas pastas com o mesmo número" 6
montar; rm -r "${livros:?}/colecoes"; caso 2 "nenhum arquivo de saga" "sem a pasta das coleções"
for lugar in solta.md colecoes/solta.md "$um/funda/solta.md"; do
  montar; mkdir -p "$livros/$um/funda"; printf '# Solta\n' >"$livros/$lugar"; caso 1 "$lugar: fora da pasta de uma coleção" "arquivo fora do lugar: $lugar"
done
montar; trocar "$um/ideias.md" 's/| 2 | Redes | 1960 | Aberto | r2 |/| 2 | Novo | 1950 | Ideia | |/'; caso 1 'o vol. 2 da saga 1 não é "Redes"' "volume trocado desloca a fronteira"
montar; trocar README.md 's/vol. 3 (Nuvem)/vol. 9 (Nuvem)/'; caso 1 'o vol. 9 da saga 1 não é "Nuvem"' "segundo volume da mesma célula não existe"
montar; trocar README.md 's/Saga 2: cada/Saga 7: cada/'; caso 1 "saga que não existe: 7" "saga inteira que não existe"
for errada in 'vols. 2 a 3' 'vol. 2' 'volume 2 (Redes)'; do
  montar; trocar README.md "s/vol. 2 (Redes) e vol. 3 (Nuvem)/$errada/"; caso 1 "fora do formato" "referência escrita como: $errada"
done
montar; trocar README.md 's/| Saga 2, vol. 2/| saga 2, vol. 2/'; caso 1 "fora do formato" "saga em minúscula"
montar; trocar README.md 's/: a base/: a base do vol. 9/'; caso 1 "depois dos dois-pontos" "volume citado no texto livre"
montar; trocar README.md 's/vol. 1 (Lógica): um/vol. 3 (Lógica): um/'; caso 1 'assunto sem volume próprio: o vol. 3 da saga 1 não é "Lógica"' "assunto sem volume próprio aponta para outro volume"
montar; trocar README.md 's/| Saga 1, vol. 1 (Lógica): um capítulo |/| um capítulo de Lógica |/'; caso 1 "sem dizer o volume: Fila" "assunto sem volume próprio só com texto"
montar; trocar README.md 's/| Saga 1, vol. 1 (Lógica): um capítulo |/| Saga 1: um capítulo |/'; caso 1 "sem dizer o volume: Fila" "assunto sem volume próprio só com a saga"
montar; trocar README.md 's/^## Assuntos sem volume próprio/## Outros assuntos/'; caso 1 'sem a seção "Assuntos sem volume próprio"' "seção renomeada"
montar; trocar README.md '/^<summary>.*As línguas/d'; caso 1 "a saga 2 está fora do bloco de uma coleção" "saga sem coleção" 3
montar; trocar README.md 's/Coleção 4 · As línguas/Coleção 7 · As línguas/'; caso 1 "a saga 2 está na coleção 7, e o arquivo, na pasta da coleção 4" "saga no bloco de outra coleção" 3
montar; printf '%s\n' '<details>' '<summary><strong>Coleção 5 · Vazia</strong> (0 sagas, 0 volumes)</summary>' '</details>' >"$tmp/v"; sed "/^## Coleções/r $tmp/v" "$livros/README.md" >"$tmp/t"; cat "$tmp/t" >"$livros/README.md"; caso 1 "a coleção 5 não tem nenhuma saga" "coleção sem saga"
montar; trocar README.md 's/Coleção 4 · As línguas/Coleção 1 · A origem/'; caso 1 "a coleção 1 aparece duas vezes" "coleção repetida" 7
for titulo in '<summary>Coleção 4 · As línguas (1 saga, 2 volumes)</summary>' '<summary><strong>Coleção 4 · </strong> (1 saga, 2 volumes)</summary>' '<summary><strong>Coleção 4 · As línguas</strong></summary>' '<summary><strong>Coleção 4 · As línguas</strong> (1 saga)</summary>' '<summary><strong>Coleção 4 · As línguas</strong> (1 saga, 2 volume)</summary>'; do
  montar; trocar README.md "s#^<summary>.*As línguas.*#$titulo#"; caso 1 "coleção fora do formato: $titulo" "linha da coleção escrita como: $titulo" 4
done
montar; trocar README.md 's/Coleção 4 · As línguas/Coleção 4 · Os idiomas/'; caso 1 'a coleção "4 · Os idiomas" se chama "4 · As línguas" na pasta dela' "nome da coleção diferente do da pasta"
montar; trocar "$quatro/README.md" 's/^# Coleção 4/# Coleção 5/'; caso 1 "$quatro/README.md: o título diz a coleção 5" "título com o número de outra coleção" 2
montar; trocar "$quatro/README.md" 's/^# Coleção.*/# Línguas/'; caso 1 'a coleção 4 está sem o README.md com o título' "README da coleção sem o título no formato"
montar; rm "$livros/$quatro/README.md"; caso 1 'a coleção 4 está sem o README.md com o título' "coleção sem a página"
montar; trocar README.md '/^<\/details>$/d'; caso 1 "2 coleções, com 2 blocos abertos e 0 fechados" "bloco que não fecha"
montar; trocar README.md '/^<details>$/d'; caso 1 "2 coleções, com 0 blocos abertos e 2 fechados" "bloco que não abre"
montar; sed -e '/^<summary>.*As línguas/,/^<\/details>/d' "$livros/README.md" | awk '/^<details>$/ && ++n == 2 { next } { print }' >"$tmp/t"; cat "$tmp/t" >"$livros/README.md"; caso 1 "README: falta a coleção 4" "coleção fora do README geral" 2
montar; trocar README.md 's/^## Coleções/## Grupos/'; caso 1 'sem nenhuma coleção na seção "Coleções"' "seção das coleções renomeada" 3
for marco in '' 'artigo de 1960' 'sem fonte' 'sem fonte;' 'introdução da saga' 'ver introdução da saga' 'introdução da saga toda' '[artigo](ideias.md)'; do
  montar; trocar "$quatro/linguas.md" "s/| a conferir |/| $marco |/"; faltam "$quatro" 0; caso 1 'linguas.md, vol. 2: marco sem fonte' "marco escrito como: ${marco:-(vazio)}"
done
for marco in 'A conferir' 'A conferir; [artigo](https://a.b)' 'Por conferir: [artigo](https://a.b)' 'por conferir' 'a conferir depois' 'quase a conferir' '[artigo](https://a.b), a conferir' '[artigo](https://a.b), por conferir' 'não conferido; ver [artigo](https://a.b)' 'Não conferida: [página](https://a.b)' 'por conferir, sem fonte; nada'; do
  montar; trocar "$quatro/linguas.md" "s#| a conferir |#| $marco |#"; faltam "$quatro" 0; caso 1 'linguas.md, vol. 2: o marco diz que falta conferir' "marco escrito como: $marco"
done
montar; trocar "$quatro/linguas.md" 's#| a conferir |#| [artigo](https://a.b), conferido no original |#'; faltam "$quatro" 0; caso 0 "" "com fonte e a palavra conferido"
montar; trocar "$quatro/linguas.md" 's#| a conferir |#| programa para conferir provas: [artigo](https://a.b) |#'; faltam "$quatro" 0; caso 0 "" "com fonte e a expressão para conferir"
montar; trocar "$quatro/linguas.md" 's/| a conferir |/| sem fonte; não conferido no original |/'; faltam "$quatro" 0; caso 0 "" "sem fonte, com a explicação"
montar; trocar "$um/ideias.md" 's/| introdução da saga |/| introdução da saga toda |/'; caso 1 'ideias.md, vol. 1: marco sem fonte' "introdução com outro texto"
montar; trocar "$quatro/linguas.md" 's/| a conferir |/| a conferir; talvez 2007 |/'; caso 0 "" "a conferir com uma nota"
montar; trocar "$quatro/linguas.md" 's/| a conferir |/| sem fonte; ninguém registrou |/'; faltam "$quatro" 0; caso 0 "" "sem fonte e sem nenhum endereço"
montar; trocar "$quatro/linguas.md" 's/| Publicado | r3 |/| Aberto | r3 |/'; caso 1 "a coleção 4 tem volume aberto e 1 com o ano a conferir" "volume aberto antes de conferir os anos da coleção"
montar; juntar 1; trocar "$um/linguas.md" 's/| Publicado | r3 |/| Aberto | r3 |/'; trocar "$um/ideias.md" 's/| Aberto | r2 |/| Escrito | r2 |/'; caso 1 "a coleção 1 tem volume aberto e 1 com" "vale para todas as sagas da coleção"
montar; juntar 1; caso 1 "a coleção 1 tem volume aberto e 1 com" "ano a conferir em outra saga da mesma coleção"
montar; juntar 1; trocar "$um/ideias.md" 's/| sem fonte;.*/| a conferir |/'; trocar "$um/README.md" 's/| 3 | 0 |/| 3 | 1 |/'; caso 1 "volume aberto e 2 com o ano a conferir" "soma as sagas da coleção"
montar; rm "$livros/README.md"; caso 2 "não foi possível ler" "sem o README"
montar; rm "$livros/$um/ideias.md" "$livros/$quatro/linguas.md"; caso 2 "nenhum arquivo de saga" "sem nenhuma saga"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
