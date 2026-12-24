#!/bin/sh
# Confere a tabela do diagrama quem-chama-cada-skill-e-agente contra as skills e os agentes do plugin:
# todos têm uma linha, e quem a tabela diz que chama cita mesmo o nome, entre crases, fora do cabeçalho.
# Seguindo as chamadas a partir do CLAUDE.md global, chega-se a todos: dois que só se chamam entre si
# estão soltos. Sem ninguém que chame, a linha precisa da tarefa que faz a ligação (#N) em "O que falta". A linha de
# uma skill ou de um agente previsto traz a tarefa que o cria e a que o liga, e perde a marca quando ele
# nasce. Se a citação manda usar ou só menciona, só a leitura diz.
# Status: 0 sem defeito, 1 com algum (um por linha) e 2 se não conseguiu ler a tabela.
# POSIX sh.
#
# Uso: conferir-chamadas.sh [PASTA_DO_REPOSITORIO]
set -eu

raiz=${1:-.}
tabela="$raiz/documentacoes/diagramas/processos/quem-chama-cada-skill-e-agente.md"
base="$raiz/codigos-fontes/plugins/base"
global="$raiz/codigos-fontes/claude-md/CLAUDE.md"
[ -r "$tabela" ] || { echo "conferir-chamadas: não foi possível ler $tabela" >&2; exit 2; }
[ -d "$base/skills" ] || { echo "conferir-chamadas: pasta não encontrada: $base/skills" >&2; exit 2; }

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
awk '/^\| Skill ou agente \|/ { dentro = 1; getline; next } dentro && !/^\|/ { exit } dentro' "$tabela" >"$tmp/linhas"
[ -s "$tmp/linhas" ] || { echo "conferir-chamadas: a tabela \"Skill ou agente\" está vazia ou não existe em $tabela" >&2; exit 2; }

crase=$(printf '\140')
defeito() { printf '%s\n' "$1" >>"$tmp/defeitos"; }
arquivo_de() { # tipo e nome
  if [ "$1" = agente ]; then printf '%s\n' "$base/agents/$2.md"; else printf '%s\n' "$base/skills/$2/SKILL.md"; fi
}
nomes_em() { printf '%s\n' "$1" | grep -o "${crase}[^${crase}]*${crase}" | tr -d "$crase" || true; }
tem_tarefa() { printf '%s\n' "$1" | grep -qE '#[0-9]+'; }
cita() { # arquivo e nome; o cabeçalho de uma skill ou de um agente não conta
  awk 'NR == 1 && /^---$/ { cabecalho = 1; next } cabecalho && /^---$/ { cabecalho = 0; next } !cabecalho' "$1" | grep -qF "$crase$2$crase"
}

: >"$tmp/defeitos"
: >"$tmp/listados"
: >"$tmp/ligacoes"
: >"$tmp/ligados"
while IFS='|' read -r _ peca quem _ falta _; do
  nome=$(nomes_em "$peca" | head -1)
  [ -n "$nome" ] || { defeito "linha sem nome entre crases:$peca"; continue; }
  case "$peca" in *Agente*) tipo=agente ;; *) tipo=skill ;; esac
  printf '%s %s\n' "$tipo" "$nome" >>"$tmp/listados"
  arquivo=$(arquivo_de "$tipo" "$nome")
  case "$peca" in
    *previst[oa]*)
      [ ! -f "$arquivo" ] || defeito "$nome já existe: tirar a marca de previsto da tabela"
      tem_tarefa "$peca" || defeito "$nome está previsto sem a tarefa que o cria"
      tem_tarefa "$falta" || defeito "$nome está previsto sem a tarefa que o liga em \"O que falta\""
      continue ;;
  esac
  [ -f "$arquivo" ] || { defeito "$nome está na tabela, mas não existe em $arquivo"; continue; }
  chamadores=$(nomes_em "$quem")
  if [ -z "$chamadores" ]; then
    tem_tarefa "$falta" || defeito "ninguém chama $nome, e a tabela não traz a tarefa que o liga"
    continue
  fi
  printf '%s\n' "$chamadores" >"$tmp/chamadores"
  tem_tarefa "$falta" || printf '%s\n' "$nome" >>"$tmp/ligados"
  while IFS= read -r chamador; do
    printf '%s %s\n' "$chamador" "$nome" >>"$tmp/ligacoes"
    if [ "$chamador" = "$nome" ]; then
      defeito "$nome aparece como quem chama a si mesmo"
      continue
    elif [ "$chamador" = CLAUDE.md ]; then origem=$global
    elif [ -f "$(arquivo_de skill "$chamador")" ]; then origem=$(arquivo_de skill "$chamador")
    else origem=$(arquivo_de agente "$chamador"); fi
    if [ ! -f "$origem" ]; then defeito "$chamador, que chamaria $nome, não existe"
    elif ! cita "$origem" "$nome"; then defeito "$chamador não cita $nome, e a tabela diz que o chama"; fi
  done <"$tmp/chamadores"
done <"$tmp/linhas"

for arquivo in "$base"/skills/*/SKILL.md "$base"/agents/*.md; do
  [ -f "$arquivo" ] || continue
  case "$arquivo" in
    */SKILL.md) tipo=skill nome=$(basename "$(dirname "$arquivo")") ;;
    *) tipo=agente nome=$(basename "$arquivo" .md) ;;
  esac
  grep -qxF "$tipo $nome" "$tmp/listados" || defeito "$tipo $nome não está na tabela"
done
sort "$tmp/listados" | uniq -d | while IFS= read -r repetido; do defeito "$repetido está em mais de uma linha"; done

if [ ! -s "$tmp/defeitos" ]; then
  awk 'FILENAME == ARGV[1] { de[++n] = $1; para[n] = $2; next } { conferir[++m] = $1 }
    END {
      chegou["CLAUDE.md"] = mudou = 1
      while (mudou) {
        mudou = 0
        for (i = 1; i <= n; i++) if (chegou[de[i]] && !chegou[para[i]]) chegou[para[i]] = mudou = 1
      }
      for (i = 1; i <= m; i++) if (!chegou[conferir[i]]) print conferir[i] " só é chamado por quem o CLAUDE.md global não alcança"
    }' "$tmp/ligacoes" "$tmp/ligados" >>"$tmp/defeitos"
fi

cat "$tmp/defeitos"
[ ! -s "$tmp/defeitos" ]
