#!/bin/sh
# Confere o referencias.bib: a fonte é uma só e leva uma chave só, toda entrada diz quem a escreveu e quando foi consultada, e a
# fonte lida numa cópia do Internet Archive tem o url da cópia.
# Uso: conferir-fontes.sh [referencias.bib [pasta-dos-textos]]
# Sem argumento, lê o referencias.bib do livro e os .qmd de codigos-fontes/. Com só o .bib, não confere as citações.
# Sete achados, que falham (status 1):
#  - a mesma URL em duas chaves (compara a URL sem o esquema, sem "www." e sem a barra final; maiúsculas e
#    minúsculas contam; o fragmento #... conta, porque aponta outra parte da página);
#  - entrada sem autor nem organização (campo author, editor ou organization; a fonte sem autor na página leva só
#    a organização, e a ressalva vai no texto e no campo note);
#  - entrada @online sem data de acesso (campo urldate);
#  - entrada de outro tipo sem ano (campo year ou date, com número) e sem data de acesso: uma das duas datas aparece ao leitor;
#  - a mesma chave em duas entradas (o Quarto usa só uma, e a outra some sem aviso);
#  - entrada cuja nota diz "cópia ... Internet Archive" e cujo url não começa por web.archive.org (o site original sai do ar, e a
#    nota já dizia que a leitura foi na cópia; a nota "cópia do texto num site de terceiros" não é achado);
#  - entrada que nenhum .qmd da pasta cita (`[@chave]` ou `@chave` no texto; a regra 02 do CI central também a reprova).
# Vê os campos em qualquer posição da linha e ignora linha de comentário (%), @comment, @string e @preamble. Campo vazio
# conta como ausente. Não vê o campo com o valor numa linha à parte do nome nem o nome do campo dentro de um note de
# várias linhas. A organização vale como autor sem o script saber se é o autor ou só o nome do site.
# A chave repetida diferencia maiúsculas (o Pandoc também). Qualquer `@palavra` de um .qmd (até e-mail ou código) conta como
# citação, o que só reduz os falsos achados. # Não confere se a URL abre, se a data de acesso tem o formato AAAA-MM-DD nem se o autor é o da página.

if [ $# -eq 0 ]; then bib=codigos-fontes/referencias.bib; textos=codigos-fontes; else bib=$1; textos=${2:-}; fi
[ -f "$bib" ] || { echo "bibliografia não encontrada: $bib" >&2; exit 2; }
[ -z "$textos" ] || [ -d "$textos" ] || { echo "pasta dos textos não encontrada: $textos" >&2; exit 2; }

achados=$(awk '
  function fechar() {
    if (chave == "") return
    if (!autor) print "entrada sem autor nem organização (author, editor ou organization): " chave
    if (tipo == "online" && !data) print "entrada online sem data de acesso (urldate): " chave
    if (tipo != "online" && !ano && !data) print "entrada sem ano e sem data de acesso (year, date ou urldate): " chave
    if (arquivo && url_entrada !~ /^https?:\/\/web\.archive\.org\//) print "a nota cita a cópia do Internet Archive, mas o url não é do web.archive.org: " chave
  }
  # Campo com valor não vazio, em qualquer posição da linha: nome, "=", abre chave ou aspas e ao menos um caractere.
  function campo(linha, nome) {
    return match(linha, "(^|[ \t,{])" nome "[ \t]*=[ \t]*[{\"]+[ \t]*[^ \t{}\"]")
  }
  /^@[A-Za-z]+[ \t]*\{/ {
    fechar()
    tipo = tolower($0); sub(/^@/, "", tipo); sub(/[ \t]*\{.*/, "", tipo)
    if (tipo == "comment" || tipo == "string" || tipo == "preamble") { chave = ""; next }
    chave = $0; sub(/^@[A-Za-z]+[ \t]*\{[ \t]*/, "", chave); sub(/[ \t]*,.*/, "", chave)
    autor = 0; ano = 0; data = 0; arquivo = 0; url_entrada = ""
  }
  chave == "" { next }
  /^[ \t]*%/ { next }
  {
    if (campo($0, "author") || campo($0, "editor") || campo($0, "organization")) autor = 1
    if (campo($0, "urldate")) data = 1
    if ($0 ~ /(^|[ \t,{])(year|date)[ \t]*=[ \t]*[{"]*[^{}",]*[0-9]/) ano = 1
    if ($0 ~ /(^|[ \t,{])note[ \t]*=/ && $0 ~ /[Cc]ópia[^}]*Internet Archive/) arquivo = 1
    if (match($0, /(^|[ \t,{])url[ \t]*=[ \t]*\{[^}]*\}/)) {
      u = substr($0, RSTART, RLENGTH); sub(/^[^{]*\{/, "", u); sub(/\}$/, "", u)
      url_entrada = u
      sub(/^https?:\/\//, "", u); sub(/^www\./, "", u); sub(/\/+$/, "", u)
      if (u in dono) print "URL repetida em duas chaves, " u ": " dono[u] " e " chave; else dono[u] = chave
    }
  }
  END { fechar() }
' "$bib")

# Chaves das entradas, uma por linha (sem @comment, @string e @preamble nem linha de comentário).
chaves=$(awk '
  /^[ \t]*%/ { next }
  /^@[A-Za-z]+[ \t]*\{/ {
    tipo = tolower($0); sub(/^@/, "", tipo); sub(/[ \t]*\{.*/, "", tipo)
    if (tipo == "comment" || tipo == "string" || tipo == "preamble") next
    chave = $0; sub(/^@[A-Za-z]+[ \t]*\{[ \t]*/, "", chave); sub(/[ \t]*,.*/, "", chave)
    print chave
  }
' "$bib")

repetidas=$(printf '%s\n' "$chaves" | sort | uniq -d | sed 's/^/chave repetida no referencias.bib: /')
[ -z "$repetidas" ] || achados=$(printf '%s\n%s' "$achados" "$repetidas" | sed '/^$/d')

if [ -n "$textos" ]; then
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  find "$textos" -name '*.qmd' -not -path '*/_book/*' -not -path '*/.quarto/*' -exec grep -hoE '@[A-Za-z0-9_][A-Za-z0-9_:.+/-]*' {} + 2>/dev/null |
    sed 's/^@//; s/[.:]*$//' | sort -u >"$tmp/citadas"
  printf '%s\n' "$chaves" | sed '/^$/d' | sort -u >"$tmp/chaves"
  sem_citacao=$(grep -vxF -f "$tmp/citadas" "$tmp/chaves" | sed 's/^/entrada que nenhum texto cita: /')
  [ -z "$sem_citacao" ] || achados=$(printf '%s\n%s' "$achados" "$sem_citacao" | sed '/^$/d')
fi

if [ -n "$achados" ]; then
  printf '%s\n' "$achados"
  exit 1
fi
exit 0
