#!/bin/sh
# Testes do conferir-passos-de-workflow.sh, com workflows e testes de mentira.
# Uso: sh testes/unitarios/testar-conferir-passos-de-workflow.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-passos-de-workflow.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
erros() { printf '%s\n' "$1" | grep -c '^erro:'; }
tem() { case "$1" in *"$2"*) echo sim ;; *) echo não ;; esac; }

mkdir -p "$tmp/testes"
# um teste de modelo que cita o passo "Passo coberto" e um teste que não é de modelo que cita "Passo só citado"
cat >"$tmp/testes/testar-algo-modelo.sh" <<'F'
# extrai o passo "Passo coberto" do modelo
# extrai o passo Passo entre aspas
F
cat >"$tmp/testes/testar-outro.sh" <<'F'
# cita o passo "Passo só citado" fora de um teste de modelo
F

fluxo() {
  cat >"$tmp/modelo.yml" <<'F'
jobs:
  construir:
    steps:
      - uses: actions/checkout@v7

      - name: Passo simples
        run: |
          if [ -f a ]; then echo a; fi

      - name: Passo numa linha
        run: |
          [ -f a ] || { [ -d b ] && [ -n c ]; }

      - name: Passo coberto
        run: |
          if [ -f a ]; then echo a; fi
          case "$x" in
            a) ;;
          esac

      - name: "Passo entre aspas"
        run: |
          if [ -f a ]; then echo a; fi
          while true; do break; done

      - name: Passo só citado
        run: |
          if [ -f a ]; then echo a; fi
          elif [ -d b ]; then echo b; fi

      - name: Passo de uma linha
        run: test -f a && test -f b || echo x

      - name: Passo com chaves depois
        run: |
          echo uma linha
        env:
          CONDICAO: if tudo && nada

      - id: sem-nome-primeiro
        name: Passo com id antes
        run: >
          if a; then b; fi
          && c

      - name: Passo só com comentário
        run: |
          # if a && b || c
          echo ok
F
}
fluxo
saida=$(sh "$cmd" --testes "$tmp/testes" "$tmp/modelo.yml" 2>&1); estado=$?
confere "$estado" 1 "com passo sem teste, sai com 1"
confere "$(tem "$saida" 'Passo simples')" não "uma condição só não avisa"
confere "$(tem "$saida" '"Passo numa linha"')" sim "três condições numa linha só avisam"
confere "$(tem "$saida" '"Passo coberto"')" não "passo citado num testar-*-modelo.sh não avisa"
confere "$(tem "$saida" '"Passo entre aspas"')" não "nome entre aspas é comparado sem as aspas"
confere "$(tem "$saida" '"Passo só citado"')" sim "citação fora de um testar-*-modelo.sh não cobre o passo"
confere "$(tem "$saida" '"Passo de uma linha"')" sim "run de uma linha com && avisa"
confere "$(tem "$saida" 'Passo com chaves depois')" não "chave depois do run não conta como script"
confere "$(tem "$saida" '"Passo com id antes"')" sim "passo com id antes do name é reconhecido, e run com > também"
confere "$(tem "$saida" 'Passo só com comentário')" não "comentário no script não conta"
confere "$(erros "$saida")" 4 "quatro erros no total"
confere "$(tem "$saida" 'modelo.yml')" sim "o erro cita o arquivo"

# todos os passos com mais de uma condição cobertos: sai com 0 e não imprime nada
cat >"$tmp/coberto.yml" <<'F'
jobs:
  construir:
    steps:
      - name: Passo coberto
        run: |
          if [ -f a ]; then echo a; fi
          case "$x" in
            a) ;;
          esac

      - name: Passo simples
        run: |
          if [ -f a ]; then echo a; fi
F
saida=$(sh "$cmd" --testes "$tmp/testes" "$tmp/coberto.yml" 2>&1); estado=$?
confere "$estado" 0 "com todos os passos cobertos, sai com 0"
confere "$(erros "$saida")" 0 "com todos os passos cobertos, não imprime erro"

# um arquivo coberto e outro não: o conjunto reprova
saida=$(sh "$cmd" --testes "$tmp/testes" "$tmp/coberto.yml" "$tmp/modelo.yml" 2>&1); estado=$?
confere "$estado" 1 "um arquivo sem cobertura reprova o conjunto"
confere "$(erros "$saida")" 4 "só os passos sem teste aparecem"
saida=$(sh "$cmd" --testes "$tmp/testes" "$tmp/modelo.yml" "$tmp/coberto.yml" 2>&1); estado=$?
confere "$estado" 1 "o arquivo sem cobertura reprova mesmo antes do coberto"
confere "$(erros "$saida")" 4 "a ordem dos arquivos não muda os erros"

# awk que falha não pode virar "tudo coberto"
mkdir -p "$tmp/bin"
printf '#!/bin/sh\nexit 3\n' >"$tmp/bin/awk"
chmod +x "$tmp/bin/awk"
saida=$(PATH="$tmp/bin:$PATH" sh "$cmd" --testes "$tmp/testes" "$tmp/coberto.yml" 2>&1); estado=$?
confere "$estado" 2 "falha do awk sai com 2, e não com 0"
confere "$(tem "$saida" 'não consegui ler os passos')" sim "falha do awk é explicada"

saida=$(sh "$cmd" --testes "$tmp/testes" 2>&1); estado=$?
confere "$estado" 2 "sem arquivo, sai com 2"
saida=$(sh "$cmd" --testes "$tmp/testes" "$tmp/nao-existe.yml" 2>&1); estado=$?
confere "$estado" 2 "arquivo que não existe, sai com 2"
saida=$(sh "$cmd" --testes "$tmp/nao-existe" "$tmp/modelo.yml" 2>&1); estado=$?
confere "$estado" 2 "pasta de testes que não existe, sai com 2"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
