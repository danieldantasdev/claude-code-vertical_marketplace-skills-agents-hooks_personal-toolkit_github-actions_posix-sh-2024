#!/bin/sh
# Testes do conferir-estrutura-do-projeto.sh, com grep, ls e awk simulados que falham sob comando.
# Uso: sh testes/unitarios/testar-conferir-estrutura-do-projeto.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/workflows/conferir-estrutura-do-projeto.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT HUP INT TERM
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}
contem() {
  case $1 in *"$2"*) printf 'ok    %s\n' "$3" ;; *) printf 'FALHA %s (não achei "%s" em "%s")\n' "$3" "$2" "$1"; falhas=$((falhas + 1)) ;; esac
}

# Ferramentas simuladas: repassam à ferramenta de verdade, e falham com 2 quando a variável pede.
falso=$tmp/falso
mkdir "$falso"
for ferramenta in grep ls awk; do
  real=$(command -v "$ferramenta")
  maiuscula=$(printf '%s' "$ferramenta" | tr '[:lower:]' '[:upper:]')
  {
    printf '#!/bin/sh\n'
    # shellcheck disable=SC2016 # o ${...} é texto do script simulado, não expansão deste
    printf '[ -n "${FALHAR_%s:-}" ] && exit 2\n' "$maiuscula"
    printf 'exec "%s" "$@"\n' "$real"
  } >"$falso/$ferramenta"
  chmod +x "$falso/$ferramenta"
done
PATH="$falso:$PATH"
export PATH

# Um projeto em ordem, com o índice de diagramas em dia.
novo() {
  rm -rf "$tmp/p"
  mkdir -p "$tmp/p/codigos-fontes" "$tmp/p/documentacoes/diagramas/processos" "$tmp/p/testes" "$tmp/p/.github"
  printf '# Projeto\n' >"$tmp/p/CLAUDE.md"
  printf '# Padrões\n' >"$tmp/p/PADROES.md"
  printf '# Projeto\n' >"$tmp/p/README.md"
  printf '# Roteiro\n' >"$tmp/p/ROADMAP.md"
  printf 'MIT\n' >"$tmp/p/LICENSE"
  printf -- '- **Última conferência:** 2026-12-21\n' >"$tmp/p/documentacoes/diagramas/processos/fluxo.md"
  printf '| Assunto | Diagrama | Última conferência |\n| --- | --- | --- |\n| Fluxo | [fluxo](processos/fluxo.md) | 2026-12-21 |\n' >"$tmp/p/documentacoes/diagramas/README.md"
}
roda() { saida=$(sh "$cmd" "$@" 2>&1); estado=$?; }
# roda_com VARIAVEL=valor [argumento...]: a variável vale só para essa chamada (no sh do macOS, a atribuição antes de função ficaria).
roda_com() { ambiente=$1; shift; saida=$(env "$ambiente" sh "$cmd" "$@" 2>&1); estado=$?; }

novo; roda "$tmp/p"
confere "$estado" 0 "projeto em ordem sai com 0"
confere "$saida" "" "projeto em ordem não imprime achado"

for arquivo in CLAUDE.md PADROES.md README.md; do
  novo; printf 'linha\nCom (preencher) aqui\n' >>"$tmp/p/$arquivo"; roda "$tmp/p"
  confere "$estado" 1 "marcador esquecido no $arquivo sai com 1"
  contem "$saida" "$arquivo:3: marcador (preencher esquecido" "o achado do $arquivo cita o arquivo e a linha"
done

# prefácio e as outras páginas soltas de um livro: todo .qmd de codigos-fontes/, e só ele, é conferido
novo; printf '# Prefácio\n\nPronto.\n' >"$tmp/p/codigos-fontes/index.qmd"; roda "$tmp/p"
confere "$estado$saida" 0 ".qmd preenchido em codigos-fontes/ não é acusado"
printf '# Prefácio\n\n(preencher: a pergunta)\n' >"$tmp/p/codigos-fontes/index.qmd"
printf 'saga *(preencher)*\n' >"$tmp/p/codigos-fontes/sobre-o-autor.qmd"; roda "$tmp/p"
confere "$estado" 1 "marcador esquecido num .qmd de codigos-fontes/ sai com 1"
contem "$saida" "codigos-fontes/index.qmd:3: marcador (preencher esquecido" "o achado cita a página e a linha"
contem "$saida" "codigos-fontes/sobre-o-autor.qmd:1: marcador (preencher esquecido" "a segunda página também é acusada"
roda --aviso "$tmp/p"
confere "$estado$(printf '%s\n' "$saida" | grep -c '^::warning::')" 02 "com --aviso, os .qmd só avisam"
novo; mkdir -p "$tmp/p/codigos-fontes/capitulos"; printf '(preencher)\n' >"$tmp/p/codigos-fontes/capitulos/01.qmd"; printf '(preencher)\n' >"$tmp/p/codigos-fontes/notas.txt"; roda "$tmp/p"
confere "$estado" 0 "capítulo e arquivo que não é .qmd ficam de fora"

# (definir esquecido: só o ROADMAP.md é conferido, e cada marcador vale só no seu arquivo
novo; printf '## Agora\n- (definir)\n- (definir o que não fazer)\n' >>"$tmp/p/ROADMAP.md"; roda "$tmp/p"
confere "$estado" 1 "(definir esquecido no ROADMAP.md sai com 1"
contem "$saida" "ROADMAP.md:3: marcador (definir esquecido" "o achado do (definir cita o arquivo e a linha"
contem "$saida" "ROADMAP.md:4: marcador (definir esquecido" "o (definir com texto também é acusado"
confere "$(printf '%s\n' "$saida" | grep -c '^::error::')" 2 "um achado por linha com (definir"
novo; printf 'Com (preencher) aqui\n' >>"$tmp/p/ROADMAP.md"; printf 'Com (definir) aqui\n' >>"$tmp/p/README.md"; roda "$tmp/p"
confere "$estado" 0 "(preencher no ROADMAP.md e (definir no README.md não são acusados"
novo; rm "$tmp/p/ROADMAP.md"; roda "$tmp/p"
confere "$estado" 1 "ROADMAP.md ausente sai com 1"
contem "$saida" "ROADMAP.md: o arquivo não existe na raiz" "o achado do ROADMAP.md ausente"
novo; printf -- '- (definir)\n' >>"$tmp/p/ROADMAP.md"; roda --aviso "$tmp/p"
confere "$estado" 0 "com --aviso o (definir esquecido sai com 0"
contem "$saida" "::warning::ROADMAP.md:2: marcador (definir esquecido" "com --aviso o (definir vira aviso"
novo; printf -- '- (definir)\n' >>"$tmp/p/ROADMAP.md"; roda_com FALHAR_GREP=1 "$tmp/p"
confere "$estado" 2 "o grep que falha no ROADMAP.md sai com 2"

novo; printf 'sobra\n' >"$tmp/p/rascunho.txt"; roda "$tmp/p"
confere "$estado" 1 "arquivo solto na raiz sai com 1"
contem "$saida" "raiz fora do padrão: rascunho.txt" "o achado da raiz cita o nome"
novo; mkdir "$tmp/p/src"; roda "$tmp/p"
confere "$estado" 1 "pasta fora do padrão na raiz sai com 1"
novo; rm "$tmp/p/PADROES.md"; roda "$tmp/p"
confere "$estado" 1 "arquivo obrigatório ausente sai com 1"
contem "$saida" "PADROES.md: o arquivo não existe na raiz" "o achado do arquivo ausente"
novo; mkdir "$tmp/p/x.md"; roda "$tmp/p"
confere "$estado" 1 "pasta com nome .md na raiz sai com 1"
novo; printf 'x\n' >"$tmp/p/LICENSE.md"; printf 'x\n' >"$tmp/p/.editorconfig"; printf 'x\n' >"$tmp/p/CHANGELOG.md"; roda "$tmp/p"
confere "$estado" 0 "licença, dotfiles e .md na raiz passam"

novo; printf '| Outro | [outro](processos/outro.md) | |\n' >>"$tmp/p/documentacoes/diagramas/README.md"; roda "$tmp/p"
confere "$estado" 1 "linha do índice sem data sai com 1"
contem "$saida" "README.md:4: linha do índice sem a data da última conferência" "o achado do índice cita a linha"
novo; rm "$tmp/p/documentacoes/diagramas/processos/fluxo.md"; roda "$tmp/p"
confere "$estado" 1 "índice que aponta para arquivo que não existe sai com 1 (regra 8)"
contem "$saida" "diagramas: " "o achado da regra 8 vem com o prefixo diagramas"
novo; rm -r "$tmp/p/documentacoes/diagramas"; roda "$tmp/p"
confere "$estado" 0 "projeto sem pasta de diagramas passa"

# caminho com espaço e valor vazio
rm -rf "$tmp/com espaço"; mkdir "$tmp/com espaço"; novo; mv "$tmp/p" "$tmp/com espaço/projeto novo"
roda "$tmp/com espaço/projeto novo"
confere "$estado" 0 "caminho com espaço, em ordem, sai com 0"
printf 'Com (preencher) aqui\n' >>"$tmp/com espaço/projeto novo/README.md"; roda "$tmp/com espaço/projeto novo"
confere "$estado" 1 "caminho com espaço, com marcador, sai com 1"
roda ""
confere "$estado" 2 "raiz vazia sai com 2"
roda "$tmp/nao-existe"
confere "$estado" 2 "raiz inexistente sai com 2"
roda a b
confere "$estado" 2 "argumento a mais sai com 2"

# --aviso: o achado vira aviso e sai com 0; o erro continua saindo com 2
novo; printf 'Com (preencher) aqui\n' >>"$tmp/p/README.md"; printf 'sobra\n' >"$tmp/p/rascunho.txt"; roda --aviso "$tmp/p"
confere "$estado" 0 "com --aviso o achado sai com 0"
confere "$(printf '%s\n' "$saida" | grep -c '^::warning::')" 2 "com --aviso os dois achados viram aviso"
confere "$(printf '%s\n' "$saida" | grep -c '^::error::')" 0 "com --aviso nenhum achado sai como erro"
novo; roda --aviso "$tmp/p"
confere "$estado" 0 "com --aviso o projeto em ordem sai com 0"
roda --aviso "$tmp/nao-existe"
confere "$estado" 2 "com --aviso a raiz inexistente sai com 2"
novo; roda_com FALHAR_GREP=1 --aviso "$tmp/p"
confere "$estado" 2 "com --aviso o grep que falha sai com 2, não com 0"
novo; printf 'Com (preencher) aqui\n' >>"$tmp/p/README.md"; roda_com FALHAR_LS=1 --aviso "$tmp/p"
confere "$estado" 2 "com --aviso a ferramenta que falha vence o achado: sai com 2"
roda --aviso a b
confere "$estado" 2 "com --aviso e dois argumentos sai com 2"

# ferramenta que falha: sai com 2, nunca 0, e por causa dela
novo; roda_com FALHAR_GREP=1 "$tmp/p"
confere "$estado" 2 "grep que falha sai com 2"
contem "$saida" "o grep falhou" "a mensagem do grep que falha"
novo; roda_com FALHAR_LS=1 "$tmp/p"
confere "$estado" 2 "ls que falha sai com 2"
contem "$saida" "não consegui listar" "a mensagem do ls que falha"
novo; roda_com FALHAR_AWK=1 "$tmp/p"
confere "$estado" 2 "awk que falha sai com 2"
contem "$saida" "o awk falhou" "a mensagem do awk que falha"
novo; printf '#!/bin/sh\nexit 2\n' >"$tmp/regra-falsa.sh"; roda_com REGRA_DIAGRAMAS="$tmp/regra-falsa.sh" "$tmp/p"
confere "$estado" 2 "regra 8 que falha sai com 2"
novo; printf 'Com (preencher) aqui\n' >>"$tmp/p/README.md"; roda_com FALHAR_LS=1 "$tmp/p"
confere "$estado" 2 "ferramenta que falha vence o achado: sai com 2, não com 1"
novo; roda_com REGRA_DIAGRAMAS="$tmp/nao-existe.sh" "$tmp/p"
confere "$estado" 2 "regra 8 ausente sai com 2"
novo; printf '#!/bin/sh\nexit 1\n' >"$tmp/regra-muda.sh"; roda_com REGRA_DIAGRAMAS="$tmp/regra-muda.sh" "$tmp/p"
confere "$estado" 2 "regra 8 que sai com 1 sem dizer o motivo sai com 2, não com 0"
contem "$saida" "sem dizer o motivo" "a mensagem da regra 8 muda"

[ "$falhas" -eq 0 ] && exit 0
printf '%s caso(s) falharam\n' "$falhas"
exit 1
