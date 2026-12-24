#!/bin/sh
# Testes do conferir-chamadas.sh, com um plugin de mentira em caminho com espaço.
# Uso: sh testes/unitarios/testar-conferir-chamadas.sh
set -u
raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-chamadas.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
repo="$tmp/com espaço"
base="$repo/codigos-fontes/plugins/base"
tabela="$repo/documentacoes/diagramas/processos/quem-chama-cada-skill-e-agente.md"

peca() { # caminho dentro do plugin, descrição e corpo
  mkdir -p "$(dirname "$base/$1")"
  printf -- '---\nname: x\ndescription: %s\n---\n\n%s\n' "$2" "$3" >"$base/$1"
}
montar() { # plugin certo; cada caso estraga uma coisa
  rm -rf "$repo"
  mkdir -p "$(dirname "$tabela")" "$repo/codigos-fontes/claude-md"
  # shellcheck disable=SC2016 # crases do Markdown
  {
    printf '%s\n' 'Toda mudança: skill `criar-tarefa`.' >"$repo/codigos-fontes/claude-md/CLAUDE.md"
    peca skills/criar-tarefa/SKILL.md 'cria' 'No fim, a skill `criar-pr`.'
    peca skills/criar-pr/SKILL.md 'abre' 'Rodar o agente `revisor`.'
    peca agents/revisor.md 'revisa' 'Só lê.'
    peca agents/solto.md 'espera' 'Só lê.'
    printf '%s\n' '# Quem chama' '' '| Outra tabela | Nada |' '| --- | --- |' '| `fantasma` | |' '' \
      '| Skill ou agente | Quem chama hoje | Como | O que falta |' '| --- | --- | --- | --- |' \
      '| Agente `revisor` | `criar-pr` | regra | |' \
      '| `criar-pr` | `criar-tarefa` | regra | |' \
      '| `criar-tarefa` | `CLAUDE.md` global | regra | |' \
      '| Agente `solto` | **ninguém** | | `criar-pr` (#7) |' \
      '| `futura` (prevista, #8) | | | `criar-pr` (#9) |' '' '**Legenda:** `fantasma`.' >"$tabela"
  }
}
trocar() { sed "$1" "$tabela" >"$tmp/t" && cat "$tmp/t" >"$tabela"; }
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

montar; caso 0 "" "tabela certa, com agente à espera da tarefa que o liga"
montar; peca skills/exemplo/SKILL.md 'nova' 'Texto.'; caso 1 "skill exemplo não está na tabela" "skill nova sem linha"
montar; peca agents/exemplo.md 'novo' 'Texto.'; caso 1 "agente exemplo não está na tabela" "agente novo sem linha"
montar; peca skills/revisor/SKILL.md 'nova' 'Texto.'; caso 1 "skill revisor não está na tabela" "a linha do agente não vale para a skill de mesmo nome"
montar; trocar 's/ (#7) / /'; caso 1 "ninguém chama solto" "sem quem chame e sem tarefa"
montar; peca skills/criar-pr/SKILL.md 'abre' 'Rodar a revisão.'; caso 1 "criar-pr não cita revisor" "quem a tabela diz que chama não cita"
montar
# shellcheck disable=SC2016 # crases do Markdown
peca skills/criar-pr/SKILL.md 'abre e chama o `revisor`' 'Rodar a revisão.'; caso 1 "criar-pr não cita revisor" "citação só no cabeçalho não vale"
montar
# shellcheck disable=SC2016 # crases do Markdown
peca skills/criar-pr/SKILL.md 'abre' 'Rodar o `revisor-de-texto`.'; caso 1 "criar-pr não cita revisor" "nome mais longo que começa igual não vale"
montar; printf 'Nada.\n' >"$repo/codigos-fontes/claude-md/CLAUDE.md"; caso 1 "CLAUDE.md não cita criar-tarefa" "CLAUDE.md global sem a citação"
montar
# shellcheck disable=SC2016 # crases do Markdown
trocar 's/| `criar-pr` | regra/| `apagada` | regra/'; caso 1 "apagada, que chamaria revisor, não existe" "quem chama não existe"
montar
# shellcheck disable=SC2016 # crases do Markdown
trocar 's/| `criar-pr` | regra/| `revisor` | regra/'; caso 1 "revisor aparece como quem chama a si mesmo" "chamar a si mesmo não vale"
montar; rm "$base/agents/solto.md"; caso 1 "solto está na tabela, mas não existe" "linha de agente apagado"
montar; peca skills/futura/SKILL.md 'nasceu' 'Texto.'; caso 1 "futura já existe" "prevista que já nasceu"
montar; trocar 's/prevista, #8/prevista/'; caso 1 "sem a tarefa que o cria" "prevista sem a tarefa que a cria"
montar; trocar 's/ (#9) / /'; caso 1 "sem a tarefa que o liga" "prevista sem a tarefa que a liga"
montar
# shellcheck disable=SC2016 # crases do Markdown
trocar 's/^| `criar-pr` .*/&\
&/'; caso 1 "skill criar-pr está em mais de uma linha" "linha repetida"
montar
# shellcheck disable=SC2016 # crases do Markdown
peca skills/ida/SKILL.md 'vai' 'A skill `volta`.'
# shellcheck disable=SC2016 # crases do Markdown
peca skills/volta/SKILL.md 'volta' 'A skill `ida`.'
# shellcheck disable=SC2016 # crases do Markdown
trocar 's/^| `criar-pr` .*/&\
| `ida` | `volta` | regra | |\
| `volta` | `ida` | regra | (#7) |/'
caso 1 "ida só é chamado por quem o CLAUDE.md global não alcança" "duas que só se chamam entre si; a que tem tarefa anotada passa"
montar; trocar '/^| Skill ou agente/d'; caso 2 "está vazia ou não existe" "sem a tabela"
montar; rm "$tabela"; caso 2 "não foi possível ler" "sem o diagrama"
montar; rm -r "$base"; caso 2 "pasta não encontrada" "sem o plugin"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
