#!/bin/sh
# Testes do conferir-diagramas.sh, com um mmdc simulado: reprova o diagrama que traz a palavra ERRO, falha
# sob comando (FALHAR_MMDC), sai 0 sem gerar o SVG se a entrada traz SEMSVG e grava os argumentos que recebeu.
# Uso: sh testes/unitarios/testar-conferir-diagramas.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-diagramas.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
contem() {
  case $1 in *"$2"*) printf 'ok    %s\n' "$3" ;; *) printf 'FALHA %s (não achei "%s" em "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)) ;; esac
}
nao_contem() {
  case $1 in *"$2"*) printf 'FALHA %s (achei "%s" em "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)) ;; *) printf 'ok    %s\n' "$3" ;; esac
}

# mmdc simulado: -i ENTRADA -o SAÍDA [-q] [-p CONFIG]. Grava os argumentos em $tmp/args.txt, falha com 1
# se a entrada traz ERRO ou se FALHAR_MMDC está definida, e senão grava um SVG.
falso=$tmp/falso
mkdir "$falso"
cat >"$falso/mmdc" <<'FIM'
#!/bin/sh
printf '%s\n' "$*" >>"$ARGS_MMDC"
while [ $# -gt 0 ]; do
  case $1 in -i) entrada=$2; shift 2 ;; -o) saida=$2; shift 2 ;; -p) shift 2 ;; *) shift ;; esac
done
if [ -n "${FALHAR_MMDC:-}" ]; then echo "Error: Failed to launch the browser process" >&2; exit 1; fi
if grep -q SEMSVG "$entrada"; then exit 0; fi
if grep -q ERRO "$entrada"; then echo "Parse error on line 2: ERRO" >&2; exit 1; fi
printf '<svg></svg>\n' >"$saida"
FIM
chmod +x "$falso/mmdc"
ARGS_MMDC=$tmp/args.txt
export ARGS_MMDC

# shellcheck disable=SC2016 # as três crases são texto do bloco, não substituição de comando
cerca='```'

# Um projeto com dois diagramas certos, um deles no modelo de projeto, e um README de índice sem bloco.
novo() {
  rm -rf "$tmp/p"
  mkdir -p "$tmp/p/documentacoes/diagramas/processos" "$tmp/p/codigos-fontes/plugins/base/modelos/livro/quarto/documentacoes/diagramas/sequencias"
  printf '# Índice\n\nSem bloco aqui.\n' >"$tmp/p/documentacoes/diagramas/README.md"
  printf '# Fluxo\n\n%smermaid\nflowchart TD\n  A --> B\n%s\n\nLegenda.\n' "$cerca" "$cerca" >"$tmp/p/documentacoes/diagramas/processos/fluxo.md"
  printf '# Seq\n\n%smermaid\nsequenceDiagram\n  A->>B: oi\n%s\n' "$cerca" "$cerca" >"$tmp/p/codigos-fontes/plugins/base/modelos/livro/quarto/documentacoes/diagramas/sequencias/seq.md"
  : >"$ARGS_MMDC"
}
roda() { saida=$(env MMDC="$falso/mmdc" sh "$cmd" "$@" 2>&1); estado=$?; }
roda_com() { ambiente=$1; shift; saida=$(env MMDC="$falso/mmdc" "$ambiente" sh "$cmd" "$@" 2>&1); estado=$?; }

novo
roda "$tmp/p"
confere "$estado" 0 "diagramas certos: sai 0"
contem "$saida" "2 diagrama(s) renderizam" "diagramas certos: diz quantos renderizam"
contem "$saida" "ok    documentacoes/diagramas/processos/fluxo.md" "o diagrama do projeto é conferido"
contem "$saida" "modelos/livro/quarto/documentacoes/diagramas/sequencias/seq.md" "o diagrama do modelo de projeto é conferido"
nao_contem "$saida" "README.md" "o README do índice fica de fora"

novo
printf '# Ruim\n\n%smermaid\nflowchart TD\n  A --> ERRO\n%s\n' "$cerca" "$cerca" >"$tmp/p/documentacoes/diagramas/processos/ruim.md"
roda "$tmp/p"
confere "$estado" 1 "diagrama reprovado: sai 1"
contem "$saida" "::error::documentacoes/diagramas/processos/ruim.md: o Mermaid não renderiza: Parse error" "diagrama reprovado: nomeia o arquivo e o erro"
contem "$saida" "ok    documentacoes/diagramas/processos/fluxo.md" "diagrama reprovado: os outros continuam conferidos"

novo
mkdir -p "$tmp/p/.central/documentacoes/diagramas/processos"
printf '# Central\n\n%smermaid\nflowchart TD\n  A --> ERRO\n%s\n' "$cerca" "$cerca" >"$tmp/p/.central/documentacoes/diagramas/processos/central.md"
roda "$tmp/p"
confere "$estado" 0 "o checkout do central (.central) dentro do livro fica de fora: sai 0"
nao_contem "$saida" ".central" "o checkout do central dentro do livro não é conferido nem nomeado"

novo
mkdir -p "$tmp/.central/livro"
cp -R "$tmp/p/." "$tmp/.central/livro/"
roda "$tmp/.central/livro"
confere "$estado" 0 "livro guardado numa pasta com /.central/ no caminho: sai 0"
contem "$saida" "2 diagrama(s) renderizam" "livro numa pasta com /.central/ no caminho: os diagramas são conferidos"
rm -rf "$tmp/.central"

novo
printf '# Dois\n\n%smermaid\nflowchart TD\n  A --> B\n%s\n\nTexto.\n\n%smermaid\nflowchart TD\n  A --> ERRO\n%s\n' "$cerca" "$cerca" "$cerca" "$cerca" >"$tmp/p/documentacoes/diagramas/processos/dois.md"
roda "$tmp/p"
confere "$estado" 1 "dois blocos no arquivo, o segundo reprovado: sai 1"
contem "$saida" "ok    documentacoes/diagramas/processos/dois.md (bloco 1)" "dois blocos: o primeiro é conferido"
contem "$saida" "::error::documentacoes/diagramas/processos/dois.md (bloco 2): o Mermaid não renderiza" "dois blocos: o segundo é conferido e nomeado"

novo
printf '# Sem SVG\n\n%smermaid\nflowchart TD\n  A --> SEMSVG\n%s\n' "$cerca" "$cerca" >"$tmp/p/documentacoes/diagramas/processos/semsvg.md"
roda "$tmp/p"
confere "$estado" 1 "mmdc que sai 0 sem gerar o SVG num diagrama: sai 1"
contem "$saida" "semsvg.md: o Mermaid não renderiza: o mmdc terminou sem gerar o SVG" "mmdc sem SVG: mensagem própria"

novo
printf '# Sem bloco\n\nSó texto.\n' >"$tmp/p/documentacoes/diagramas/processos/sem.md"
roda "$tmp/p"
confere "$estado:$(printf '%s' "$saida" | grep -c 'sem.md: sem bloco mermaid')" "1:1" "arquivo de diagrama sem bloco mermaid reprova"

novo
printf '# Vazio\n\n%smermaid\n\n%s\n' "$cerca" "$cerca" >"$tmp/p/documentacoes/diagramas/processos/vazio.md"
roda "$tmp/p"
confere "$estado:$(printf '%s' "$saida" | grep -c 'vazio.md: sem bloco mermaid')" "1:1" "bloco mermaid vazio reprova"

novo
mkdir -p "$tmp/p/pasta com espaço/documentacoes/diagramas/processos"
printf '# E\n\n%smermaid\nflowchart TD\n  A --> B\n%s\n' "$cerca" "$cerca" >"$tmp/p/pasta com espaço/documentacoes/diagramas/processos/com espaço.md"
roda "$tmp/p"
confere "$estado" 0 "caminho com espaço: sai 0"
contem "$saida" "ok    pasta com espaço/documentacoes/diagramas/processos/com espaço.md" "caminho com espaço: o arquivo é conferido"

novo
roda_com FALHAR_MMDC=1 "$tmp/p"
confere "$estado" 2 "mmdc que falha até no diagrama trivial: sai 2, e não 1"
contem "$saida" "ferramenta com defeito" "mmdc que falha: diz que o defeito é da ferramenta"
nao_contem "$saida" "::error::" "mmdc que falha: não culpa o diagrama"

novo
roda_com MMDC_PUPPETEER_CONFIG="$tmp/puppeteer.json" "$tmp/p"
confere "$estado" 0 "configuração do Puppeteer: sai 0"
contem "$(cat "$ARGS_MMDC")" "-p $tmp/puppeteer.json" "configuração do Puppeteer: vai ao mmdc com -p"
novo
roda "$tmp/p"
nao_contem "$(cat "$ARGS_MMDC")" " -p " "sem configuração do Puppeteer: o mmdc não recebe -p"

novo
saida=$(env MMDC="$tmp/nao-existe" sh "$cmd" "$tmp/p" 2>&1); estado=$?
confere "$estado" 0 "sem mmdc, sem --exigir: sai 0"
contem "$saida" "aviso: o mmdc não está instalado" "sem mmdc, sem --exigir: avisa"
saida=$(env MMDC="$tmp/nao-existe" sh "$cmd" --exigir "$tmp/p" 2>&1); estado=$?
confere "$estado" 2 "sem mmdc, com --exigir: sai 2"
contem "$saida" "erro: o mmdc não está instalado" "sem mmdc, com --exigir: diz o que instalar"

roda "$tmp/nao-existe"
confere "$estado" 2 "raiz inválida: sai 2"
roda ""
confere "$estado" 2 "raiz vazia: sai 2"
roda "$tmp/p" "$tmp/p"
confere "$estado" 2 "argumentos demais: sai 2"

mkdir -p "$tmp/vazio"
saida=$(env MMDC="$falso/mmdc" sh "$cmd" --exigir "$tmp/vazio" 2>&1); estado=$?
confere "$estado" 0 "--exigir com mmdc e sem diagramas: sai 0"
roda "$tmp/vazio"
confere "$estado" 0 "projeto sem diagramas: sai 0"
contem "$saida" "nenhum diagrama encontrado" "projeto sem diagramas: diz que não achou"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
