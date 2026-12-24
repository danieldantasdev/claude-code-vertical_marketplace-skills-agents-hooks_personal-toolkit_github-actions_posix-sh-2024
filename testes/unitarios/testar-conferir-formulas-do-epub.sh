#!/bin/sh
# Testes do conferir-formulas-do-epub.sh, com EPUBs pequenos montados aqui.
# Uso: sh testes/unitarios/testar-conferir-formulas-do-epub.sh
set -u

raiz=$(CDPATH='' cd -- "$(dirname -- "$0")/../.." && pwd)
cmd="$raiz/codigos-fontes/testes-de-livro/conferir-formulas-do-epub.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
falhas=0
confere() {
  if [ "$1" = "$2" ]; then printf 'ok    %s\n' "$3"; else printf 'FALHA %s (esperado %s, obtido %s)\n' "$3" "$2" "$1"; falhas=$((falhas + 1)); fi
}

# epub <corpo do capítulo>: monta $tmp/livro.epub
epub() {
  rm -rf "$tmp/e" "$tmp/livro.epub"
  mkdir -p "$tmp/e/EPUB/text"
  printf '<html xmlns="http://www.w3.org/1999/xhtml"><body>%s</body></html>\n' "$1" >"$tmp/e/EPUB/text/ch001.xhtml"
  (cd "$tmp/e" && zip -qr "$tmp/livro.epub" EPUB)
}
roda() { saida=$(sh "$cmd" "$tmp/livro.epub" 2>&1); estado=$?; }
tem() { printf '%s\n' "$saida" | grep -cF -- "$1"; }

BOA='<math display="inline" xmlns="http://www.w3.org/1998/Math/MathML"><semantics><mrow><mi>x</mi><mo>&lt;</mo><msqrt><mn>2</mn></msqrt></mrow><annotation encoding="application/x-tex">x &lt; \sqrt{2}</annotation></semantics></math>'

epub "<p>Texto $BOA e $BOA.</p>"; roda
confere "$estado" 0 "fórmula convertida passa"
confere "$(tem 'ok: 2 fórmula(s)')" 1 "conta as fórmulas"

epub '<p>Livro sem fórmula, com <span class="matematica">palavra</span>, <span class="aftermath">outra</span> e a tag &lt;mstack&gt; escrita.</p>'; roda
confere "$estado" 0 "livro sem fórmula passa, e classe parecida não conta"

epub "<p>$BOA e <span class=\"math inline\">\$\\cfrac{1}{2}\$</span></p>"; roda
confere "$estado" 1 "fórmula que o Quarto não converteu reprova"
confere "$(tem 'ch001.xhtml: o Quarto não converteu $\cfrac{1}{2}$')" 1 "mostra o arquivo e a fórmula"
confere "$(tem '::error::O EPUB tem fórmula quebrada (1 ocorrência(s))')" 1 "mensagem de erro em português"

epub '<p><span
 class="math display">$$
\cfrac{1}{2}
$$</span></p>'; roda
confere "$estado" 1 "fórmula em destaque não convertida, em várias linhas, reprova"

epub "<p>$BOA</p><p><math xmlns=\"http://www.w3.org/1998/Math/MathML\"><semantics><mstack><mn>1</mn><maction>a</maction><mstack></mstack></mstack><annotation encoding=\"application/x-tex\">soma</annotation></semantics></math></p>"; roda
confere "$estado" 1 "elemento fora da lista reprova"
confere "$(tem 'elemento fora da lista da KDP (mstack, maction) em soma')" 1 "diz cada elemento uma vez e a fórmula"

epub '<p><m:math xmlns:m="http://www.w3.org/1998/Math/MathML"><m:mlongdiv></m:mlongdiv></m:math></p>'; roda
confere "$estado" 1 "elemento com prefixo de namespace também é visto"

epub '<p><mstack>fora de fórmula</mstack></p>'; roda
confere "$estado" 0 "elemento fora de uma fórmula não é assunto desta conferência"

# shellcheck disable=SC2016 # cifrões do LaTeX
for texto in '$ n &lt; 10 $' 'vale $ $ sempre' 'com $n &lt; 10 $, sim' 'com $ n$'; do
  epub "<p>$texto</p>"; roda
  confere "$estado" 1 "cifrão separado da fórmula reprova: $texto"
done
# shellcheck disable=SC2016 # cifrões do LaTeX
epub "<p>$BOA e "'$ n &lt; 10 $ aqui</p>'; roda
confere "$estado" 1 "cifrão separado logo depois de uma fórmula boa reprova"
epub '<p>Se $ n &lt; 10 '"$BOA"' 10 reais.</p>'; roda
confere "$estado" 1 "cifrão que ficou sem par reprova"
epub '<p><code>echo $ x $</code> e $ n $</p>'; roda
confere "$estado" 1 "cifrão separado depois de um trecho de código reprova"
epub '<p>com $ n$</p>'; roda
confere "$(tem 'ch001.xhtml: cifrão separado da fórmula por espaço em com $ n$')" 1 "mostra o trecho com o cifrão"

# shellcheck disable=SC2016 # cifrões do texto
epub '<p>De R$ 10 a R$ 20, ou US$ 5 e US$ 6; custa $5 ou $6.</p><pre><code><span>echo $ x $</span></code></pre><p>O <code>$ x $</code> e <br/> fim.</p>'; roda
confere "$estado" 0 "moeda e código com cifrão passam"
confere "$(printf '%s\n' "$saida")" "ok: 0 fórmula(s) convertida(s) em livro.epub" "nada além do total quando está tudo certo"

rm -rf "$tmp/e" "$tmp/livro.epub"; mkdir -p "$tmp/e/EPUB"; echo x >"$tmp/e/EPUB/content.opf"; (cd "$tmp/e" && zip -qr "$tmp/livro.epub" EPUB); roda
confere "$estado$(tem 'não tem nenhuma página de texto')" 21 "EPUB sem página de texto sai com 2 e diz o motivo"

mkdir "$tmp/bin"; printf '#!/bin/sh\nexit 2\n' >"$tmp/bin/awk"; chmod +x "$tmp/bin/awk"
epub "<p>$BOA</p>"; saida=$(PATH="$tmp/bin:$PATH" sh "$cmd" "$tmp/livro.epub" 2>&1); confere "$?" 2 "falha do awk sai com 2, em vez de passar"
confere "$(tem 'o awk falhou em ch001.xhtml')" 1 "diz em que arquivo o awk falhou"

saida=$(sh "$cmd" 2>&1); confere "$?" 2 "sem argumento, sai com 2"
saida=$(sh "$cmd" "$tmp/nao-existe.epub" 2>&1); confere "$?" 2 "arquivo que não existe sai com 2"
printf 'texto\n' >"$tmp/falso.epub"
saida=$(sh "$cmd" "$tmp/falso.epub" 2>&1); confere "$?" 2 "arquivo que não é EPUB sai com 2"

if [ "$falhas" -ne 0 ]; then echo "$falhas caso(s) falharam"; exit 1; fi
echo "Todos os casos passaram"
