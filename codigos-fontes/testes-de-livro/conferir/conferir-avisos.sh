#!/bin/sh
# Procura, nos capítulos e no prefácio, o lugar em que falta o aviso ao leitor sobre uma obra não consultada ou uma fonte
# sem data, ou em que ele está fora do lugar. Só avisa: o achado nunca reprova, porque a busca também pega o que está certo.
# Uso: conferir-avisos.sh [pasta] [nomes-dispensados] [referencias.bib]
# Três achados, por capítulo:
#  - aviso "Este livro não consultou ..." ou "... consultou só ..." cuja frase anterior, no mesmo parágrafo, não traz chave
#    [@...]; um aviso logo depois de outro vale pela frase que vem antes dos dois;
#  - entrada do referencias.bib sem ano (campo year ou date) cuja primeira citação no capítulo está num parágrafo sem a data
#    da consulta ("consultada em dezembro de 2026"); tabela, lista e legenda contam, e a tabela inteira é um parágrafo;
#  - nome de pessoa que não é de autor, editor nem organização de nenhuma entrada do .bib e não aparece num aviso do capítulo.
# Nome de pessoa = duas ou mais palavras seguidas com inicial maiúscula, ou iniciais e sobrenome (G. F. Hill). Vale o
# sobrenome, que é a última palavra, e cada um sai uma vez por capítulo, na primeira linha em que aparece.
# Nomes dispensados, um por linha, ficam em nomes-dispensados.txt: o nome inteiro ou só o sobrenome (lugar, instituição,
# personagem histórico, obra consultada sem autor no .bib). A linha começada por # é comentário.
# Ficam de fora da busca de nomes: título, tabela, legenda, bloco e trecho de código, itálico (nome de obra) e endereço.
# Limites: não vê o nome de uma palavra só (Vasishta), nem o aviso que existe mas vem uma frase depois do lugar; a busca de
# nomes também lista lugares e instituições. Não lê os apêndices, em que a linha do tempo e a lista de fontes citam tudo.
# Os achados vão também para o resumo da execução do CI, quando há um ($GITHUB_STEP_SUMMARY).
# Saída: 0, com ou sem achado; 2 se não conseguiu ler o livro.

pasta=$1
dispensados=${2:-codigos-fontes/scripts/nomes-dispensados.txt}
bib=${3:-codigos-fontes/referencias.bib}
[ -f "$dispensados" ] || dispensados=/dev/null
[ -r "$bib" ] || { echo "bibliografia não encontrada: $bib" >&2; exit 2; }

if [ -n "$pasta" ]; then
  set -- "$pasta"/*.qmd
else
  [ -f codigos-fontes/index.qmd ] || { echo "prefácio não encontrado em codigos-fontes/" >&2; exit 2; }
  set -- codigos-fontes/capitulos/*.qmd codigos-fontes/index.qmd
fi

fontes=$(mktemp) || exit 2
trap 'rm -f "$fontes"' EXIT
# Uma linha por dado do .bib: "sem-ano CHAVE" ou "autor PALAVRA".
LC_ALL=C awk '
  function fechar() { if (chave != "" && !ano) print "sem-ano " chave }
  /^[ \t]*%/ { next }
  /^@[A-Za-z]+[ \t]*\{/ {
    fechar(); chave = ""; ano = 0
    if (tolower($0) ~ /^@(comment|string|preamble)[ \t]*\{/) next
    chave = $0; sub(/^@[A-Za-z]+[ \t]*\{[ \t]*/, "", chave); sub(/[ \t]*,.*/, "", chave)
  }
  chave == "" { next }
  /(^|[ \t,{])(year|date)[ \t]*=[ \t]*[{"]*[^{}",]*[0-9]/ { ano = 1 }
  /(^|[ \t,{])(author|editor|organization)[ \t]*=/ {
    valor = $0; sub(/^.*(author|editor|organization)[ \t]*=/, "", valor); gsub(/[{}",;.]/, " ", valor)
    n = split(valor, palavras, /[ \t]+/)
    for (i = 1; i <= n; i++) if (length(palavras[i]) > 1) print "autor " palavras[i]
  }
  END { fechar() }
' "$bib" >"$fontes" || { echo "não consegui ler $bib" >&2; exit 2; }

achados=""
lidos=0
for arquivo in "$@"; do
  [ -f "$arquivo" ] || continue
  lidos=$((lidos + 1))
  novos=$(LC_ALL=C awk -v nome="$(basename "$arquivo")" '
    FILENAME == ARGV[1] { if ($1 == "autor") autor[$2] = 1; else sem_ano[$2] = 1; next }
    FILENAME == ARGV[2] { sub(/[ \t\r]+$/, ""); dispensa[$0] = 1; next }
    # A última frase de um texto; o ponto de inicial (G. F. Hill) não fecha frase.
    function ultima(t,   resto, frase) {
      gsub(/[ \t]+$/, "", t); resto = t; frase = t
      while (match(resto, /[^ .(][^ .]+[.!?]["*)]*[ ]+["*([]*([A-Z]|\303[\200-\236])/)) {
        resto = substr(resto, RSTART + RLENGTH - 1); frase = resto
      }
      return frase
    }
    function fechar(   resto, antes, frase, lugar, tamanho, chave, com_data) {
      if (texto == "") return
      # aviso cuja frase anterior não traz chave
      resto = texto; antes = ""
      while (match(resto, aviso)) {
        lugar = RSTART; tamanho = RLENGTH; antes = antes substr(resto, 1, lugar - 1)
        # antes termina no começo da própria frase do aviso ("Este "), que sai para sobrar a anterior
        sub(/[ \t]+$/, "", antes); frase = ultima(antes); frase = ultima(substr(antes, 1, length(antes) - length(frase)))
        if (frase !~ /\[[^]]*@/ && !(tinha_aviso && frase ~ aviso)) print nome ":" inicio ": aviso sem chave na frase anterior: " trecho(substr(resto, lugar))
        else tinha_aviso = 1
        antes = antes " " substr(resto, lugar, tamanho); resto = substr(resto, lugar + tamanho)
      }
      tinha_aviso = 0
      # primeira citação de fonte sem ano, sem a data da consulta no parágrafo
      com_data = (texto ~ /[Cc]onsult/ && texto ~ /(janeiro|fevereiro|março|abril|maio|junho|julho|agosto|setembro|outubro|novembro|dezembro) de 20[0-9][0-9]/)
      resto = texto
      while (match(resto, /@[A-Za-z0-9_][A-Za-z0-9_:.-]*/)) {
        chave = substr(resto, RSTART + 1, RLENGTH - 1); resto = substr(resto, RSTART + RLENGTH); sub(/[.:]+$/, "", chave)
        if (!(chave in sem_ano) || (chave in citada)) continue
        citada[chave] = 1
        if (!com_data) print nome ":" inicio ": fonte sem ano, citada sem a data da consulta: " chave
      }
      texto = ""
    }
    function trecho(t) { sub(/[.!?]( .*)?$/, "", t); return t }
    function nomes(linha,   resto, achado, n, p, sobrenome, final_do_nome) {
      gsub(/`[^`]*`/, " . ", linha); gsub(/\[[^]]*@[^]]*\]/, " ", linha); gsub(/https?:\/\/[^ )>]*/, " ", linha)
      gsub(/[.][A-Z]+/, " . ", linha); gsub(/\*[^*]*\*/, " . ", linha); gsub(/\$[^$]*\$/, " . ", linha)
      resto = linha
      while (match(resto, maiuscula "(" letra "+|[.])([ ]+" maiuscula "(" letra "+|[.]))+")) {
        achado = substr(resto, RSTART, RLENGTH); resto = substr(resto, RSTART + RLENGTH)
        while (achado ~ / / && (achado ~ comeco)) sub(/^[^ ]+[ ]+/, "", achado)
        n = split(achado, p, /[ ]+/); sobrenome = p[n]
        if (n < 2 || sobrenome ~ /[.]$/ || (sobrenome " ") ~ comeco) continue
        if (sobrenome in autor || sobrenome in visto) continue
        # a palavra que abre a frase entra no nome ("Diz Ana Solta"): a lista vale também para o final dele
        final_do_nome = achado
        while (!(final_do_nome in dispensa) && sub(/^[^ ]+[ ]+/, "", final_do_nome)) continue
        if (final_do_nome in dispensa) continue
        visto[sobrenome] = ++quantos; rotulo[quantos] = achado; final[quantos] = sobrenome; onde[quantos] = FNR
      }
    }
    BEGIN {
      aviso = "livro (não|só) ((o|a|os|as) )?consultou|consultou só"
      maiuscula = "([A-Z]|\303[\200-\236])"; letra = "[A-Za-z\200-\377-]"
      comeco = "^(O|A|Os|As|Um|Uma|Para|De|Do|Da|Dos|Das|Em|No|Na|Nos|Nas|Ao|Por|Com|Sem|Segundo|Como|Quando|Se|E|Mas|Já|Foi|Quem|Este|Esta|Esse|Essa|Também|Depois|Antes|Entre|Até|Só|Que|Cada) "
    }
    /^```/ { fechar(); bloco = !bloco; next }
    bloco { next }
    /^#/ || /^:::/ || /^[ \t]*$/ { fechar(); next }
    {
      if (texto == "") inicio = FNR
      texto = (texto == "" ? "" : texto " ") $0
      if ($0 ~ aviso) avisos = avisos " " $0
      if ($0 !~ /^\|/ && $0 !~ /^: / && $0 !~ /^!\[/) nomes($0)
    }
    END {
      fechar()
      for (i = 1; i <= quantos; i++) if (index(avisos, final[i]) == 0) print nome ":" onde[i] ": nome que não é de autor do referencias.bib nem está num aviso: " rotulo[i]
    }
  ' "$fontes" "$dispensados" "$arquivo") || { echo "não consegui ler $arquivo" >&2; exit 2; }
  [ -z "$novos" ] || achados=$(printf '%s\n%s' "$achados" "$novos" | sed '/^$/d')
done
[ "$lidos" -gt 0 ] || { echo "nenhum arquivo .qmd encontrado" >&2; exit 2; }
[ -n "$achados" ] || exit 0

printf '%s\n' "$achados" | sed 's/$/ [aviso]/'
if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
  {
    printf '### Avisos ao leitor a conferir (não reprovam)\n\n'
    printf '%s\n' "$achados" | sed 's/^/- /'
    printf '\n'
  } >>"$GITHUB_STEP_SUMMARY" || echo "não consegui escrever no resumo da execução" >&2
fi
exit 0
