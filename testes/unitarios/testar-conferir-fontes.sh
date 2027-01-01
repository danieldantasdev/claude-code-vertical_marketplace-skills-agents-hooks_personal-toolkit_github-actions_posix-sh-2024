#!/bin/sh
# Testa codigos-fontes/testes-de-livro/conferir/conferir-fontes.sh com bibliografias de exemplo.
# Uso, a partir da raiz do repositório: sh testes/unitarios/testar-conferir-fontes.sh
# shellcheck disable=SC2015,SC2016 # "A && B || C" do fecho e crases em aspas simples são de propósito

central=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
script=$central/codigos-fontes/testes-de-livro/conferir/conferir-fontes.sh
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0

verificar() { # descrição, status esperado, status obtido
  if [ "$2" = "$3" ]; then printf 'ok: %s\n' "$1"; else printf 'FALHOU: %s (esperado %s, obtido %s)\n' "$1" "$2" "$3"; falhas=$((falhas + 1)); fi
}
contem() { # descrição, saída, trecho
  case "$2" in *"$3"*) printf 'ok: %s\n' "$1" ;; *) printf 'FALHOU: %s\n' "$1"; falhas=$((falhas + 1)) ;; esac
}

cat >"$tmp/boa.bib" <<'BIB'
@online{a,
  title = {Primeira},
  author = {Fulano},
  urldate = {2026-12-18},
  url   = {https://exemplo.org/pagina-um},
}
@online{b,
  title = {Segunda},
  author = {Fulano},
  urldate = {2026-12-18},
  url   = {https://exemplo.org/pagina-dois},
}
@online{c,
  title = {Terceira, com fragmento},
  author = {Fulano},
  urldate = {2026-12-18},
  url   = {https://exemplo.org/pagina-um#secao},
}
BIB
sh "$script" "$tmp/boa.bib" >/dev/null; status=$?
verificar "URLs diferentes, ainda que com fragmento, passam" 0 "$status"

# Fonte que não é @online: sem ano, a data de acesso é obrigatória, porque só ela diz ao leitor de quando é a consulta.
sem_data() { printf '@book{x,\n  author = {Raji, Wissam},\n  title = {Um livro}%s\n}\n' "$1" >"$tmp/livro.bib"; saida=$(sh "$script" "$tmp/livro.bib"); status=$?; }
mensagem="entrada sem ano e sem data de acesso (year, date ou urldate): x"
sem_data ''
verificar "livro sem ano e sem data de acesso falha" "1:$mensagem" "$status:$saida"
sem_data ',
  year = {},
  urldate = {}'
verificar "ano e data de acesso vazios contam como ausentes" "1:$mensagem" "$status:$saida"
sem_data ',
  year = {s. d.}'
verificar "ano sem número é fonte sem ano" "1:$mensagem" "$status:$saida"
sem_data ',
  eventdate = {2020}'
verificar "campo com nome parecido não é o ano" "1:$mensagem" "$status:$saida"
sem_data ',
%  year = {1911},
  note = {edição de 1911}'
verificar "ano em linha comentada ou em outro campo não vale" "1:$mensagem" "$status:$saida"
sem_data ',
  urldate = {2026-12-31}'
verificar "livro sem ano com data de acesso passa" "0:" "$status:$saida"
for ano in 'year = {1911}' 'year = 1911' 'year = "1911"' 'date = {2020-01-02}' 'date = {-0300}' 'year = {c. 1650}'; do
  sem_data ", $ano"
  verificar "livro com $ano, sem data de acesso, passa" "0:" "$status:$saida"
done
printf '@book{x,\n  author = {X},\n  year = {1911}\n}\n@book{y,\n  author = {Y}\n}\n' >"$tmp/livro.bib"
saida=$(sh "$script" "$tmp/livro.bib"); status=$?
verificar "o ano de uma entrada não vale para a seguinte" "1:entrada sem ano e sem data de acesso (year, date ou urldate): y" "$status:$saida"
printf '@online{x,\n  author = {X},\n  year = {2020}\n}\n@online{y,\n  author = {Y}\n}\n' >"$tmp/livro.bib"
saida=$(sh "$script" "$tmp/livro.bib"); status=$?
verificar "página da internet pede a data de acesso com ou sem ano, com uma mensagem só" "1:entrada online sem data de acesso (urldate): x
entrada online sem data de acesso (urldate): y" "$status:$saida"

cat >"$tmp/repetida.bib" <<'BIB'
@online{a,
  author = {X},
  urldate = {2026-12-18},
  url   = {https://exemplo.org/pagina-um},
}
@online{b,
  author = {X},
  urldate = {2026-12-18},
  url   = {http://www.exemplo.org/pagina-um/},
}
BIB
saida=$(sh "$script" "$tmp/repetida.bib"); status=$?
verificar "mesma URL em duas chaves falha" 1 "$status"
contem "nomeia as duas chaves" "$saida" "a e b"

cat >"$tmp/tres.bib" <<'BIB'
@online{a,
  author = {X},
  urldate = {2026-12-18},
  url={https://exemplo.org/x}
}
@online{b,
  author = {X},
  urldate = {2026-12-18},
  url={https://exemplo.org/x},
}
@online{c,
  author = {X},
  urldate = {2026-12-18},
  url = {https://exemplo.org/x},
}
BIB
saida=$(sh "$script" "$tmp/tres.bib"); status=$?
verificar "mesma URL idêntica em três chaves falha" 1 "$status"
contem "acusa a segunda chave" "$saida" "a e b"
contem "acusa a terceira chave" "$saida" "a e c"

# Entrada sem autor nem organização é achado; author, editor e organization valem.
cat >"$tmp/autor.bib" <<'BIB'
@online{com-autor,
  author = {Fulano},
  urldate = {2026-12-18},
  url = {https://exemplo.org/1},
}
@online{com-editor,
  editor = {Beltrano},
  urldate = {2026-12-18},
  url = {https://exemplo.org/2},
}
@online{com-organizacao,
  organization = {Microsoft Learn, arquivo de blogs},
  urldate = {2026-12-18},
  url = {https://exemplo.org/3},
}
@online{sem-autor,
  title = {Sem autor},
  urldate = {2026-12-18},
  url = {https://exemplo.org/4},
}
BIB
saida=$(sh "$script" "$tmp/autor.bib"); status=$?
verificar "entrada sem autor falha" 1 "$status"
contem "nomeia a entrada sem autor" "$saida" "sem-autor"
case "$saida" in *com-autor*|*com-editor*|*com-organizacao*) echo "FALHOU: acusou entrada com autor, editor ou organização"; falhas=$((falhas + 1)) ;; *) echo "ok: author, editor e organization passam" ;; esac

# Entrada @online sem data de acesso é achado; @article não precisa de urldate.
cat >"$tmp/data.bib" <<'BIB'
@online{sem-data,
  author = {Fulano},
  url = {https://exemplo.org/5},
}
@article{artigo,
  author = {Fulano},
  title = {Artigo},
  journal = {Revista},
  year = {2001},
}
BIB
saida=$(sh "$script" "$tmp/data.bib"); status=$?
verificar "entrada online sem data de acesso falha" 1 "$status"
contem "nomeia a entrada sem data" "$saida" "sem-data"
case "$saida" in *artigo*) echo "FALHOU: acusou o artigo, que não precisa de urldate"; falhas=$((falhas + 1)) ;; *) echo "ok: o artigo não precisa de urldate" ;; esac

# A última entrada do arquivo também é conferida.
printf '%s\n' '@online{ultima,' '  url = {https://exemplo.org/6},' '}' >"$tmp/ultima.bib"
saida=$(sh "$script" "$tmp/ultima.bib"); status=$?
verificar "a última entrada sem autor e sem data falha" 1 "$status"
contem "acusa o autor da última entrada" "$saida" "sem autor nem organização (author, editor ou organization): ultima"
contem "acusa a data da última entrada" "$saida" "sem data de acesso (urldate): ultima"

# Campos na mesma linha, tipo em maiúscula, espaço antes da chave, campo vazio, comentário e @comment/@string.
cat >"$tmp/formas.bib" <<'BIB'
@string{s = "x"}
@comment{lixo}
@Online{mesma, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/m}}
@online {espaco,
  author = {X},
  urldate = {2026-12-18},
  url = {https://exemplo.org/e},
}
@online{vazio,
  author = {},
  urldate = {},
  url = {https://exemplo.org/v},
}
@online{comentado,
  % author = {X},
  urldate = {2026-12-18},
  url = {https://exemplo.org/c},
}
@article{artigo-sem-autor,
  title = {Artigo},
}
BIB
saida=$(sh "$script" "$tmp/formas.bib"); status=$?
verificar "formas variadas falham só pelas entradas ruins" 1 "$status"
for ruim in vazio comentado artigo-sem-autor; do contem "acusa $ruim" "$saida" "$ruim"; done
case "$saida" in *mesma*|*espaco*|*lixo*|*"s = "*) echo "FALHOU: acusou entrada boa ou @comment/@string"; falhas=$((falhas + 1)) ;; *) echo "ok: campos na mesma linha, @Online, espaço antes da chave, @comment e @string passam" ;; esac
contem "campo vazio conta como ausente" "$saida" "sem data de acesso (urldate): vazio"

# Chave repetida: a segunda entrada com a mesma chave é achado; @comment com a mesma palavra não conta.
cat >"$tmp/repetida-chave.bib" <<'BIB'
@comment{a}
@online{igual,
  author = {X},
  urldate = {2026-12-18},
  url = {https://exemplo.org/k1},
}
@online{unica,
  author = {X},
  urldate = {2026-12-18},
  url = {https://exemplo.org/k2},
}
@online{igual,
  author = {X},
  urldate = {2026-12-18},
  url = {https://exemplo.org/k3},
}
BIB
saida=$(sh "$script" "$tmp/repetida-chave.bib"); status=$?
verificar "chave repetida falha" 1 "$status"
contem "nomeia a chave repetida" "$saida" "chave repetida no referencias.bib: igual"
case "$saida" in *"repetida no referencias.bib: unica"*|*"repetida no referencias.bib: a"*) echo "FALHOU: acusou chave que não se repete"; falhas=$((falhas + 1)) ;; *) echo "ok: chave única e @comment não são acusados" ;; esac

# Entrada que nenhum texto cita: só com a pasta dos textos como segundo argumento.
mkdir "$tmp/textos"
cat >"$tmp/textos/cap.qmd" <<'QMD'
Uma frase com fonte [@citada] e outra [@junto; @narrada, p. 3], e @solta aparece no texto corrido.
Uma chave que termina a frase: @fim-de-frase.
QMD
cat >"$tmp/citacoes.bib" <<'BIB'
@online{citada, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/c1}}
@online{junto, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/c2}}
@online{narrada, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/c3}}
@online{solta, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/c4}}
@online{fim-de-frase, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/c5}}
@online{orfa, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/c6}}
BIB
saida=$(sh "$script" "$tmp/citacoes.bib" "$tmp/textos"); status=$?
verificar "entrada que nenhum texto cita falha" 1 "$status"
contem "nomeia a entrada sem citação" "$saida" "entrada que nenhum texto cita: orfa"
case "$saida" in *"cita: citada"*|*"cita: junto"*|*"cita: narrada"*|*"cita: solta"*|*"cita: fim-de-frase"*) echo "FALHOU: acusou entrada citada"; falhas=$((falhas + 1)) ;; *) echo "ok: citação entre colchetes, em lista, narrativa e no fim da frase contam" ;; esac
sh "$script" "$tmp/boa.bib" >/dev/null; status=$?
verificar "só com o .bib, a falta de citação não é conferida" 0 "$status"
# Chave que é só pedaço de outra citada, tipo em maiúscula e campo que só termina em "author".
cat >"$tmp/prefixo.bib" <<'BIB'
@online{a,
  title = {A},
  author = {Fulano},
  urldate = {2026-12-18},
  url = {https://exemplo.org/a},
}
@online{abc,
  title = {Abc},
  author = {Fulano},
  urldate = {2026-12-18},
  url = {https://exemplo.org/abc},
}
@Comment{zz}
BIB
mkdir "$tmp/textos-p"
printf '%s\n' 'Cita [@a].' >"$tmp/textos-p/01.qmd"
saida=$(sh "$script" "$tmp/prefixo.bib" "$tmp/textos-p"); status=$?
verificar "só a chave inteira conta como citada" 1 "$status"
contem "acusa abc, que só tem a como prefixo citado" "$saida" "entrada que nenhum texto cita: abc"
if printf '%s\n' "$saida" | grep -qx 'entrada que nenhum texto cita: a'; then echo "FALHOU: acusou a, que é citada"; falhas=$((falhas + 1)); else echo "ok: a chave citada não é acusada"; fi
case "$saida" in *zz*) echo "FALHOU: @Comment em maiúscula tratado como entrada"; falhas=$((falhas + 1)) ;; *) echo "ok: @Comment em maiúscula não é entrada" ;; esac
cat >"$tmp/subautor.bib" <<'BIB'
@online{s,
  title = {S},
  subauthor = {Fulano},
  urldate = {2026-12-18},
  url = {https://exemplo.org/s},
}
BIB
saida=$(sh "$script" "$tmp/subautor.bib"); status=$?
verificar "campo subauthor não vale como author" 1 "$status"
contem "acusa a entrada sem autor" "$saida" "entrada sem autor nem organização (author, editor ou organization): s"

# Entrada vazia: .bib sem entradas e pasta sem .qmd; casos de borda das citações: [-@chave], chave com ponto e dois-pontos, .bib vazio e pasta sem .qmd.
mkdir "$tmp/textos2" "$tmp/vazia"
printf '%s\n' 'Sem o autor [-@sem-autor]. Chave com ponto @a.b:c e com dois-pontos @d:e, no texto.' >"$tmp/textos2/cap.qmd"
cat >"$tmp/borda.bib" <<'BIB'
@online{sem-autor, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/b1}}
@online{a.b:c, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/b2}}
@online{d:e, author = {X}, urldate = {2026-12-18}, url = {https://exemplo.org/b3}}
BIB
sh "$script" "$tmp/borda.bib" "$tmp/textos2" >/dev/null; status=$?
verificar "[-@chave] e chaves com ponto e dois-pontos contam como citadas" 0 "$status"
: >"$tmp/vazio.bib"
sh "$script" "$tmp/vazio.bib" "$tmp/textos2" >/dev/null; status=$?
verificar ".bib sem entradas não acusa nada" 0 "$status"
saida=$(sh "$script" "$tmp/citacoes.bib" "$tmp/vazia"); status=$?
verificar "pasta sem .qmd faz toda entrada ficar sem citação" 1 "$status"
contem "acusa a entrada com a pasta sem texto" "$saida" "entrada que nenhum texto cita: citada"
sh "$script" "$tmp/citacoes.bib" "$tmp/nao-existe" >/dev/null 2>&1; status=$?
verificar "pasta de textos ausente dá status 2" 2 "$status"

sh "$script" "$tmp/nao-existe.bib" >/dev/null 2>&1; status=$?
verificar "bibliografia ausente dá status 2" 2 "$status"

# Nota que cita a cópia do Internet Archive: o url tem de ser o da cópia.
cat >"$tmp/arquivo-bom.bib" <<'BIB'
@online{copia,
  author = {X},
  urldate = {2026-12-19},
  url   = {http://web.archive.org/web/20030810221120/http://exemplo.org/artigo.html},
  note  = {Artigo, consultado em cópia de 2003 do Internet Archive}
}
@online{terceiro,
  author = {X},
  urldate = {2026-12-19},
  url   = {https://exemplo.org/outro},
  note  = {Consultado em cópia do texto num site de terceiros}
}
@online{sem-nota,
  author = {X},
  urldate = {2026-12-19},
  url   = {https://exemplo.org/terceiro}
}
BIB
sh "$script" "$tmp/arquivo-bom.bib" >/dev/null; status=$?
verificar "url da cópia, cópia de terceiros e entrada sem nota passam" 0 "$status"

cat >"$tmp/arquivo-ruim.bib" <<'BIB'
@online{quebra,
  author = {X},
  urldate = {2026-12-19},
  url   = {http://exemplo.org/artigo.html},
  note  = {Artigo, consultado em cópia de 2003 do Internet Archive}
}
BIB
saida=$(sh "$script" "$tmp/arquivo-ruim.bib"); status=$?
verificar "nota com Internet Archive e url do site original falha" 1 "$status"
contem "nomeia a chave" "$saida" "o url não é do web.archive.org: quebra"

cat >"$tmp/arquivo-maiuscula.bib" <<'BIB'
@online{maiuscula,
  author = {X},
  urldate = {2026-12-19},
  url   = {http://exemplo.org/artigo.html},
  note  = {Cópia do Internet Archive}
}
BIB
saida=$(sh "$script" "$tmp/arquivo-maiuscula.bib"); status=$?
verificar "Cópia com maiúscula também falha" 1 "$status"

cat >"$tmp/arquivo-ordem.bib" <<'BIB'
@online{ordem,
  author = {X},
  urldate = {2026-12-19},
  note  = {Consultado por cópia do Internet Archive},
  url   = {http://exemplo.org/artigo.html}
}
@online{outra,
  author = {X},
  urldate = {2026-12-19},
  url   = {https://exemplo.org/b}
}
BIB
saida=$(sh "$script" "$tmp/arquivo-ordem.bib"); status=$?
verificar "nota antes do url falha, e o achado não passa para a entrada seguinte" 1 "$status"
contem "só a primeira entrada é acusada" "$saida" "ordem"
case "$saida" in *outra*) echo "FALHOU: a entrada seguinte não deveria ser acusada"; falhas=$((falhas + 1)) ;; *) echo "ok: a entrada seguinte não é acusada" ;; esac

cat >"$tmp/arquivo-sem-url.bib" <<'BIB'
@online{com-copia,
  author = {X},
  urldate = {2026-12-19},
  url   = {http://web.archive.org/web/20030810221120/http://exemplo.org/a.html},
  note  = {Consultado em cópia do Internet Archive}
}
@online{sem-url,
  author = {X},
  urldate = {2026-12-19},
  note  = {Consultado em cópia do Internet Archive}
}
BIB
saida=$(sh "$script" "$tmp/arquivo-sem-url.bib"); status=$?
verificar "nota do Archive sem url não herda o url da entrada anterior" 1 "$status"
contem "acusa a entrada sem url" "$saida" "o url não é do web.archive.org: sem-url"

cat >"$tmp/arquivo-outros.bib" <<'BIB'
@online{sem-copia,
  author = {X},
  urldate = {2026-12-19},
  url   = {https://exemplo.org/a},
  note  = {Fonte localizada pelo Internet Archive}
}
@online{outro-campo,
  author = {X},
  title = {Cópia do Internet Archive},
  urldate = {2026-12-19},
  url   = {https://exemplo.org/b},
  note  = {Artigo da Sun}
}
BIB
sh "$script" "$tmp/arquivo-outros.bib" >/dev/null; status=$?
verificar "Internet Archive sem a palavra cópia, ou cópia fora da nota, passa" 0 "$status"

cat >"$tmp/arquivo-parametro.bib" <<'BIB'
@online{parametro,
  author = {X},
  urldate = {2026-12-19},
  url   = {https://exemplo.org/?r=web.archive.org},
  note  = {Consultado em cópia do Internet Archive}
}
BIB
saida=$(sh "$script" "$tmp/arquivo-parametro.bib"); status=$?
verificar "web.archive.org fora do começo do url não vale" 1 "$status"

[ "$falhas" -eq 0 ] && echo "todos os testes passaram" || { echo "$falhas falha(s)"; exit 1; }
