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
sagas="$repo/documentacoes/sagas"

montar() { # lista certa; cada caso estraga uma coisa
  rm -rf "$repo"
  mkdir -p "$sagas"
  printf '%s\n' '# Ideias' '' '- **Saga:** 1' '' '| Volume | Tema | Surgimento | Situação | Repositório | Marco |' '| --- | --- | --- | --- | --- | --- |' \
    '| 1 | Lógica | 1800 | Escrito | r1 | introdução da saga |' '| 2 | Redes | 1960 | Aberto | r2 | [artigo](https://a.b/c) |' '| 3 | Nuvem | 2000 | Ideia | | sem fonte; só [a precursora](https://a.b/d) |' >"$sagas/ideias.md"
  printf '%s\n' '# Línguas' '' '- **Saga:** 2' '' '| Volume | Tema | Surgimento | Situação | Repositório | Marco |' '| --- | --- | --- | --- | --- | --- |' \
    '| 1 | C# | 2000 | Publicado | r3 | [anúncio](http://a.b/e) |' '| 2 | Go | 2009 | Ideia | | a conferir |' >"$sagas/linguas.md"
  printf '%s\n' '# Sagas' '' '- **Volumes abertos ao mesmo tempo:** no máximo 2, somando.' '' '| Saga | Nome | Volumes | Coleção |' '| --- | --- | --- | --- |' \
    '| 1 | [Ideias](ideias.md) | 3 | 1 |' '| 2 | [Línguas](linguas.md) | 2 | 4 |' '' '## Coleções' '' '| Coleção | Nome |' '| --- | --- |' '| 1 | A origem |' '| 4 | As línguas |' '' '## Fronteiras' '' '| Assunto | Um | Outro |' '| --- | --- | --- |' \
    '| Rede | Saga 1, vol. 2 (Redes) e vol. 3 (Nuvem): a ideia | Saga 2, vol. 2 (Go): a língua |' \
    '| Língua | Saga 2: cada uma cita a sua | Saga 1, vol. 1 (Lógica): a base |' '' '## Assuntos sem volume próprio' '' '| Assunto | Onde entra |' '| --- | --- |' \
    '| Fila | Saga 1, vol. 1 (Lógica): um capítulo |' '' '## Termos' '' '| Termo | Uso |' '| --- | --- |' '| Saga | livre |' >"$sagas/README.md"
}
trocar() { sed "$2" "$sagas/$1" >"$tmp/t" && cat "$tmp/t" >"$sagas/$1"; }
caso() { # status, trecho esperado na saída e descrição
  s=0
  o=$(sh "$cmd" "$repo" 2>&1) || s=$?
  confere "$s" "$1" "$3"
  if [ -n "$2" ]; then
    case "$o" in *"$2"*) confere sim sim "e diz: $2" ;; *) confere "$o" "$2" "e diz o motivo" ;; esac
    [ "$1" != 1 ] || confere "$(printf '%s\n' "$o" | wc -l | tr -d ' ')" 1 "e só acusa isso"
  else
    confere "$o" "" "sem nenhuma saída"
  fi
}

montar; caso 0 "" "lista certa, com ano a conferir em coleção sem volume aberto"
montar; trocar ideias.md 's/| 3 | Nuvem/| 4 | Nuvem/'; trocar README.md 's/ e vol. 3 (Nuvem)//'; caso 1 "esperado o volume 3, veio 4" "número pulado"
montar; trocar ideias.md 's/| Ideia |/| Talvez |/'; caso 1 "situação desconhecida: Talvez" "situação fora da lista"
montar; trocar ideias.md 's/| Escrito | r1 |/| Escrito | |/'; caso 1 "Escrito sem repositório" "volume começado sem repositório"
montar; trocar ideias.md 's/| Ideia | |/| Aberto | r5 |/'; caso 0 "" "no limite de volumes abertos"
montar; trocar ideias.md 's/| Ideia | |/| Aberto | r5 |/'; trocar linguas.md 's/| Ideia | | a conferir |/| Aberto | r4 | [x](https:\/\/a.b) |/'; caso 1 "3 volumes abertos, acima do limite de 2" "acima do limite, somando as sagas"
montar; trocar README.md 's/no máximo 2/poucos/'; caso 1 "sem o limite" "limite apagado"
montar; trocar README.md 's/| 3 | 1 |$/| 4 | 1 |/'; caso 1 "diz 4 volumes, e a lista tem 3" "contagem errada"
montar; trocar README.md 's/(ideias.md)/(linguas.md)/'; caso 1 "que não é dela" "saga aponta para o arquivo de outra"
montar; printf '# Outra\n\n- **Saga:** 3\n' >"$sagas/outra.md"; caso 1 "README lista 2 sagas, e há 3 arquivos" "arquivo de saga fora do README"
montar; trocar ideias.md 's/| 2 | Redes | 1960 | Aberto | r2 |/| 2 | Novo | 1950 | Ideia | |/'; caso 1 'o vol. 2 da saga 1 não é "Redes"' "volume trocado desloca a fronteira"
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
montar; trocar README.md 's/| 2 | 4 |$/| 2 | |/'; trocar README.md '/| As línguas |/d'; caso 1 "a saga 2 está sem coleção" "saga sem coleção"
montar; trocar README.md 's/| 2 | 4 |$/| 2 | 7 |/'; trocar README.md '/| As línguas |/d'; caso 1 "a saga 2 cita coleção que não existe: 7" "saga de uma coleção que não existe"
montar; trocar README.md 's/^| 4 | As línguas |$/&@| 5 | Vazia |/'; tr '@' '\n' <"$sagas/README.md" >"$tmp/t"; cat "$tmp/t" >"$sagas/README.md"; caso 1 "a coleção 5 não tem nenhuma saga" "coleção sem saga"
montar; trocar README.md 's/^| 4 | As línguas |$/&@&/'; tr '@' '\n' <"$sagas/README.md" >"$tmp/t"; cat "$tmp/t" >"$sagas/README.md"; caso 1 "a coleção 4 aparece duas vezes" "coleção repetida"
montar; trocar README.md 's/| 4 | As línguas |/| 4 | |/'; caso 1 "a coleção 4 está sem nome" "coleção sem nome"
montar; trocar README.md 's/^## Coleções/## Grupos/'; caso 1 'sem a tabela da seção "Coleções"' "seção das coleções renomeada"
for marco in '' 'artigo de 1960' 'sem fonte' 'sem fonte;' 'introdução da saga' 'ver introdução da saga' 'introdução da saga toda' '[artigo](ideias.md)'; do
  montar; trocar linguas.md "s/| a conferir |/| $marco |/"; caso 1 'linguas.md, vol. 2: marco sem fonte' "marco escrito como: ${marco:-(vazio)}"
done
for marco in 'A conferir' 'A conferir; [artigo](https://a.b)' 'Por conferir: [artigo](https://a.b)' 'por conferir' 'a conferir depois' 'quase a conferir' '[artigo](https://a.b), a conferir' '[artigo](https://a.b), por conferir' 'não conferido; ver [artigo](https://a.b)' 'Não conferida: [página](https://a.b)' 'por conferir, sem fonte; nada'; do
  montar; trocar linguas.md "s#| a conferir |#| $marco |#"; caso 1 'linguas.md, vol. 2: o marco diz que falta conferir' "marco escrito como: $marco"
done
montar; trocar linguas.md 's#| a conferir |#| [artigo](https://a.b), conferido no original |#'; caso 0 "" "com fonte e a palavra conferido"
montar; trocar linguas.md 's#| a conferir |#| programa para conferir provas: [artigo](https://a.b) |#'; caso 0 "" "com fonte e a expressão para conferir"
montar; trocar linguas.md 's/| a conferir |/| sem fonte; não conferido no original |/'; caso 0 "" "sem fonte, com a explicação"
montar; trocar ideias.md 's/| introdução da saga |/| introdução da saga toda |/'; caso 1 'ideias.md, vol. 1: marco sem fonte' "introdução com outro texto"
montar; trocar linguas.md 's/| a conferir |/| a conferir; talvez 2007 |/'; caso 0 "" "a conferir com uma nota"
montar; trocar linguas.md 's/| a conferir |/| sem fonte; ninguém registrou |/'; caso 0 "" "sem fonte e sem nenhum endereço"
montar; trocar linguas.md 's/| Publicado | r3 |/| Aberto | r3 |/'; caso 1 "a coleção 4 tem volume aberto e 1 com o ano a conferir" "volume aberto antes de conferir os anos da coleção"
montar; trocar linguas.md 's/| Publicado | r3 |/| Aberto | r3 |/'; trocar README.md 's/| 2 | 4 |$/| 2 | 1 |/'; trocar README.md '/| As línguas |/d'; trocar ideias.md 's/| Aberto | r2 |/| Escrito | r2 |/'; caso 1 "a coleção 1 tem volume aberto" "vale para todas as sagas da coleção"
montar; trocar linguas.md 's/| Publicado | r3 |/| Ideia | |/'; trocar README.md 's/| 2 | 4 |$/| 2 | 1 |/'; trocar README.md '/| As línguas |/d'; caso 1 "a coleção 1 tem volume aberto" "ano a conferir em outra saga da mesma coleção"
montar; trocar ideias.md 's/| sem fonte;.*/| a conferir |/'; trocar README.md 's/| 2 | 4 |$/| 2 | 1 |/'; trocar README.md '/| As línguas |/d'; caso 1 "volume aberto e 2 com o ano a conferir" "soma as sagas da coleção"
montar; rm "$sagas/README.md"; caso 2 "não foi possível ler" "sem o README"
montar; rm "$sagas/ideias.md" "$sagas/linguas.md"; caso 2 "nenhum arquivo de saga" "sem nenhuma saga"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
