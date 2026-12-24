#!/bin/sh
# Testes do conferir-passo-por-nome.sh, com arquivos de mentira (inclusive em caminho com espaço).
# Uso: sh testes/unitarios/testar-conferir-passo-por-nome.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-passo-por-nome.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
tem() { case "$1" in *"$2"*) echo sim ;; *) echo não ;; esac; }
status() { sh "$cmd" "$@" >"$tmp/saida" 2>"$tmp/erro"; echo $?; }

mkdir -p "$tmp/com espaço"
bt=$(printf '\140')
printf '%s\n' "A revisão é oferecida antes do PR (passo 6 da ${bt}github-criar-pr${bt})." >"$tmp/com espaço/defeito.md"
printf '%s\n' "Rode o passo 3 do ${bt}criar-repositorio.sh${bt}." >"$tmp/defeito-script.md"
printf '%s\n' "Com maiúscula: Passo 2 dos ${bt}hooks${bt}." >"$tmp/defeito-maiuscula.md"
printf '%s\n' "Passos 1 e 2 da ${bt}github-criar-pr${bt}." >"$tmp/defeito-plural.md"
printf '%s\n' "Veja o passo 6 da skill github-criar-pr." >"$tmp/defeito-skill.md"
printf '%s\n' "Veja o passo 4 do comando milestone-conferir." >"$tmp/defeito-comando.md"
printf '%s\n' "Veja a etapa 3 da ${bt}github-criar-pr${bt}." "O passo 6 do fluxo." >"$tmp/limite.md"
printf '%s\n' "A revisão é o passo Revisão de código da ${bt}github-criar-pr${bt}." >"$tmp/acerto-nome.md"
printf '%s\n' "Preenchida no passo 3, com um item por tarefa." "O passo 7 de \"Antes de mesclar\" fecha a versão." "Veja o passo 1 do script abaixo." >"$tmp/acerto-interno.md"
: >"$tmp/vazio.md"

confere "$(status "$tmp/com espaço/defeito.md")" 1 "citação por número entre crases: reprova, em caminho com espaço"
confere "$(tem "$(cat "$tmp/saida")" "com espaço/defeito.md:1:")" sim "a saída traz o arquivo e a linha"
confere "$(status "$tmp/defeito-script.md")" 1 "passo 3 do script entre crases: reprova"
confere "$(status "$tmp/defeito-maiuscula.md")" 1 "Passo com maiúscula e dos: reprova"
confere "$(status "$tmp/defeito-plural.md")" 1 "passos 1 e 2 da skill entre crases: reprova"
confere "$(status "$tmp/defeito-skill.md")" 1 "passo 6 da skill, sem crase: reprova"
confere "$(status "$tmp/defeito-comando.md")" 1 "passo 4 do comando, sem crase: reprova"
confere "$(status "$tmp/limite.md")" 0 "limite conhecido: etapa 3 e passo 6 do fluxo não são reprovados"
confere "$(status "$tmp/acerto-nome.md")" 0 "passo pelo nome: passa"
confere "$(status "$tmp/acerto-interno.md")" 0 "número dentro do próprio arquivo, sem crase depois do do/da: passa"
confere "$(status "$tmp/vazio.md")" 0 "arquivo vazio: passa"
confere "$(status "$tmp/acerto-nome.md" "$tmp/defeito-script.md")" 1 "um defeito entre dois arquivos: reprova"
confere "$(status "$tmp/nao-existe.md")" 2 "arquivo que não existe: erro de uso, nunca sucesso"
confere "$(status)" 2 "sem argumento: erro de uso"
mkdir -p "$tmp/pasta.md"
confere "$(status "$tmp/pasta.md")" 2 "caminho que é pasta: erro, nunca sucesso"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
