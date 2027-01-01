#!/bin/sh
# Procura, nos capítulos e no prefácio, o lugar em que falta o aviso ao leitor sobre uma obra não consultada ou uma fonte
# sem data, ou em que ele está fora do lugar. Só avisa: o achado nunca reprova, porque a busca também pega o que está certo.
# Uso: conferir-avisos.sh [pasta] [nomes-dispensados] [referencias.bib]
# Três achados, por capítulo:
#  - aviso "Este livro não consultou ..." ou "... consultou só ..." cuja frase anterior, no mesmo parágrafo, não traz chave
#    [@...]; um aviso logo depois de outro vale pela frase que vem antes dos dois;
#  - entrada do referencias.bib sem ano (campo year ou date) cuja primeira citação no capítulo está num parágrafo sem a data
#    da consulta, com as duas coisas na mesma frase ("consultada em dezembro de 2026"); tabela, lista e legenda contam, e a
#    tabela inteira é um parágrafo, como cada item de lista;
#  - nome de pessoa que não é de autor, editor nem organização de nenhuma entrada do .bib e não aparece, no capítulo, na frase
#    de um aviso nem na que vem antes dele (o aviso pode dizer só "esse artigo"); basta uma palavra do nome, sem as iniciais,
#    e a primeira dele não conta quando abre a frase ("Escreve George Hill").
# Nome de pessoa = duas ou mais palavras seguidas com inicial maiúscula, ou iniciais e sobrenome (G. F. Hill). Vale o
# sobrenome, que é a última palavra, e cada um sai uma vez por capítulo, na primeira linha em que aparece.
# Nomes dispensados, um por linha, ficam em nomes-dispensados.txt: o nome inteiro ou só o sobrenome (lugar, instituição,
# personagem histórico, obra consultada sem autor no .bib). A linha começada por # é comentário.
# Ficam de fora das três buscas: o cabeçalho YAML, bloco de código e comentário HTML. Da busca de nomes, também: título, tabela,
# legenda, trecho de código, itálico (nome de obra), fórmula e endereço.
# Limites: não vê o nome de uma palavra só (Vasishta), com partícula minúscula (Leonardo da Vinci), com as iniciais coladas
# (G.F. Hill) nem com apóstrofo (O'Connor); não diz se a pessoa do aviso é a da frase; a busca de nomes também lista lugares,
# instituições e produtos. A data só conta com a palavra da consulta ("lido em dezembro de 2026" é apontado). Abreviatura
# antes de maiúscula (Dr. Kaye) parte a frase, e a nota de rodapé colada ao ponto a emenda com a seguinte. Não lê os apêndices, em que a linha do tempo e a lista de fontes citam tudo.
# Os achados vão também para o resumo da execução do CI, quando há um ($GITHUB_STEP_SUMMARY).
# Saída: 0, com ou sem achado; 2 se não conseguiu ler o livro.

pasta=$1
dispensados=${2:-codigos-fontes/scripts/nomes-dispensados.txt}
bib=${3:-codigos-fontes/referencias.bib}
[ -e "$dispensados" ] || dispensados=/dev/null
[ -r "$dispensados" ] || { echo "não consegui ler $dispensados" >&2; exit 2; }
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
    # Parte o parágrafo em frases[1..n]. O ponto de inicial (G. F. Hill) e o de "séc." não fecham frase; o de "a.C." fecha
    # quando vem maiúscula depois.
    function partir(t,   n, corte) {
      gsub(/séc[.]/, "séc", t)
      n = 0
      while (match(t, /([^ .(][^ .]+|[0-9]|[ad][.]C)[.!?][")*]*[ ]+["(*[]*([A-Z]|\303[\200-\236])/)) {
        corte = RSTART + RLENGTH - 1
        # a maiúscula acentuada ocupa dois bytes, e os sinais que abrem a frase ficam com ela
        while (substr(t, corte, 1) != " ") corte--
        frases[++n] = substr(t, 1, corte - 1); t = substr(t, corte + 1)
      }
      frases[++n] = t
      return n
    }
    # perto: as frases dos avisos e dos fatos; meio: as mesmas, sem a palavra que abre cada uma
    function guardar(frase) {
      gsub(/[^A-Za-z\200-\377-]+/, " ", frase); sub(/^ /, "", frase)
      perto = perto " " frase " "; sub(/^[^ ]+/, "", frase); meio = meio " " frase " "
    }
    function fechar(   resto, chave, com_data, n, i, a) {
      if (texto == "") return
      gsub(/[ \t]+/, " ", texto)
      n = partir(texto)
      for (i = 1; i <= n; i++) {
        resto = frases[i]; gsub(/não ((o|a|os|as) )?consult/, "", resto)
        if (resto ~ /[Cc]onsult/ && resto ~ meses) com_data = 1
        if (!match(frases[i], aviso)) continue
        # a frase do fato é a que vem antes do aviso, ou antes do primeiro de uma fila de avisos
        for (a = i - 1; a > 0 && frases[a] ~ aviso; a--) continue
        guardar(frases[i]); if (a > 0) guardar(frases[a])
        if (a == 0 || frases[a] !~ /\[[^]]*@/) {
          resto = substr(frases[i], RSTART); sub(/[.!?]$/, "", resto)
          print nome ":" inicio ": aviso sem chave na frase anterior: " resto
        }
      }
      # primeira citação de fonte sem ano, sem a data da consulta no parágrafo
      resto = texto
      while (match(resto, /@[A-Za-z0-9_][A-Za-z0-9_:.-]*/)) {
        chave = substr(resto, RSTART + 1, RLENGTH - 1); resto = substr(resto, RSTART + RLENGTH); sub(/[.:]+$/, "", chave)
        if (!(chave in sem_ano) || (chave in citada)) continue
        citada[chave] = 1
        if (!com_data) print nome ":" inicio ": fonte sem ano, citada sem a data da consulta: " chave
      }
      texto = ""
    }
    function nomes(linha,   resto, achado, n, p, sobrenome, final_do_nome) {
      gsub(/`[^`]*`/, " . ", linha); gsub(/\[[^]]*@[^]]*\]/, " ", linha); gsub(/https?:\/\/[^ )>]*/, " ", linha)
      gsub(/[.][A-Z]+/, " . ", linha); gsub(/(^|[ (])(US|R)[$][ ]*[0-9]/, " ", linha); gsub(/\*[^*]*\*/, " . ", linha); gsub(/\$[^$]*\$/, " . ", linha)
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
        visto[sobrenome] = ++quantos; rotulo[quantos] = achado; onde[quantos] = FNR
      }
    }
    # Tira o comentário HTML e guarda o texto dos dois lados; o que está entre crases não abre comentário.
    function sem_comentario(linha,   limpa, fim) {
      limpa = ""
      while (linha != "") {
        if (comentario) {
          fim = index(linha, "-->"); if (!fim) return limpa
          linha = substr(linha, fim + 3); comentario = 0
        }
        if (!match(linha, /`[^`]*`|<!--/)) return limpa linha
        limpa = limpa substr(linha, 1, RSTART - 1)
        if (substr(linha, RSTART, 1) == "`") limpa = limpa substr(linha, RSTART, RLENGTH); else comentario = 1
        linha = substr(linha, RSTART + RLENGTH)
      }
      return limpa
    }
    BEGIN {
      aviso = "livro (não|só) ((o|a|os|as) )?consultou|consultou só"
      meses = "(janeiro|fevereiro|março|abril|maio|junho|julho|agosto|setembro|outubro|novembro|dezembro) de 20[0-9][0-9]"
      maiuscula = "([A-Z]|\303[\200-\236])"; letra = "[A-Za-z\200-\377-]"
      comeco = "^(Os|As|Um|Uma|Para|De|Do|Da|Dos|Das|Em|No|Na|Nos|Nas|Ao|Por|Com|Sem|Segundo|Como|Quando|Se|Mas|Já|Foi|Quem|Este|Esta|Esse|Essa|Também|Depois|Antes|Entre|Até|Só|Que|Cada) "
    }
    FNR == 1 && /^---[ \t\r]*$/ { cabecalho = 1; next }
    cabecalho { if ($0 ~ /^(---|[.][.][.])[ \t\r]*$/) cabecalho = 0; next }
    !comentario && /^[ \t]*```/ { fechar(); bloco = !bloco; next }
    bloco { next }
    { $0 = sem_comentario($0); gsub(/“|”/, "\"") }
    /^#/ || /^:::/ || /^[ \t]*$/ { fechar(); next }
    /^[ \t]*([-*+]|[0-9]+[.)])[ \t]/ { fechar() }
    {
      if (texto == "") inicio = FNR
      texto = (texto == "" ? "" : texto " ") $0
      if ($0 !~ /^\|/ && $0 !~ /^: / && $0 !~ /^!\[/) nomes($0)
    }
    END {
      fechar()
      # basta uma palavra do nome, inteira: "Lam" dispensa "Lam Lay Yong", e "Lamas" não
      for (i = 1; i <= quantos; i++) {
        n = split(rotulo[i], p, /[ ]+/); dito = 0
        for (k = 1; k <= n; k++) if (index(k == 1 ? meio : perto, " " p[k] " ")) dito = 1
        if (!dito) print nome ":" onde[i] ": nome que não é de autor do referencias.bib nem está num aviso ou na frase anterior a ele: " rotulo[i]
      }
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
