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
  printf '%s\n' '# Ideias' '' '- **Saga:** 1' '' '| Volume | Tema | Surgimento | Situação | Repositório |' '| --- | --- | --- | --- | --- |' \
    '| 1 | Lógica | 1800 | Escrito | r1 |' '| 2 | Redes | 1960 | Aberto | r2 |' '| 3 | Nuvem | 2000 | Ideia | |' >"$sagas/ideias.md"
  printf '%s\n' '# Línguas' '' '- **Saga:** 2' '' '| Volume | Tema | Surgimento | Situação | Repositório |' '| --- | --- | --- | --- | --- |' \
    '| 1 | C# | 2000 | Publicado | r3 |' '| 2 | Go | 2009 | Aberto | r4 |' >"$sagas/linguas.md"
  printf '%s\n' '# Sagas' '' '- **Volumes abertos ao mesmo tempo:** no máximo 2, somando.' '' '| Saga | Nome | Volumes |' '| --- | --- | --- |' \
    '| 1 | [Ideias](ideias.md) | 3 |' '| 2 | [Línguas](linguas.md) | 2 |' '' '## Fronteiras' '' '| Assunto | Um | Outro |' '| --- | --- | --- |' \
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

montar; caso 0 "" "lista certa, no limite de volumes abertos"
montar; trocar ideias.md 's/| 3 | Nuvem/| 4 | Nuvem/'; trocar README.md 's/ e vol. 3 (Nuvem)//'; caso 1 "esperado o volume 3, veio 4" "número pulado"
montar; trocar ideias.md 's/| Ideia |/| Talvez |/'; caso 1 "situação desconhecida: Talvez" "situação fora da lista"
montar; trocar ideias.md 's/| Escrito | r1 |/| Escrito | |/'; caso 1 "Escrito sem repositório" "volume começado sem repositório"
montar; trocar ideias.md 's/| Ideia | |/| Aberto | r5 |/'; caso 1 "3 volumes abertos, acima do limite de 2" "acima do limite, somando as sagas"
montar; trocar README.md 's/no máximo 2/poucos/'; caso 1 "sem o limite" "limite apagado"
montar; trocar README.md 's/| 3 |$/| 4 |/'; caso 1 "diz 4 volumes, e a lista tem 3" "contagem errada"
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
montar; rm "$sagas/README.md"; caso 2 "não foi possível ler" "sem o README"
montar; rm "$sagas/ideias.md" "$sagas/linguas.md"; caso 2 "nenhum arquivo de saga" "sem nenhuma saga"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
