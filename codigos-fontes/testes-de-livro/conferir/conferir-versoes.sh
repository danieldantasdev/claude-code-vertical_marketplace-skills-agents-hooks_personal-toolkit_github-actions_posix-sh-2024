#!/bin/sh
# Procura nos capítulos, nos apêndices, no prefácio e nos diagramas três deslizes que a revisão repetiu e que o PADROES.md manda evitar.
# Uso: conferir-versoes.sh [pasta] [capítulos-com-aviso]
# Três achados:
#  - tempo relativo sem data: "hoje", "atualmente", "atual", "recente" ou "até pouco tempo" numa frase sem um ano
#    de quatro dígitos ("em dezembro de 2026"); vale em prosa, em título e em tabela; nos diagramas de
#    documentacoes/diagramas/, vale também "ainda não" (o Mermaid fica de fora, como todo bloco de código);
#  - "só usa recursos do C# X" e variantes ("usa só", "escrito só com", "só a sintaxe"): o teste prova que o exemplo
#    compila nessa versão, e não que só usa recursos dela; o texto certo é "compila no modo de linguagem do C# X";
#  - código de erro do compilador (CS e quatro dígitos), "teste automatizado" ou LangVersion nas seções Exercícios e
#    Gabarito; o LangVersion fica permitido no exercício que manda o leitor mudá-lo (verbo no imperativo na linha).
# Não conta bloco de código nem código em linha (salvo o código de erro e o LangVersion do terceiro achado, que
# costumam vir em código em linha). Achado em capítulo falha (status 1), salvo o da lista "com aviso", que só avisa.
# "Atual" depois de um substantivo de código ("a compilação atual", "o valor atual") não é tempo e fica de fora.
# Sem a pasta como argumento, lê os capítulos, os apêndices, o prefácio (index.qmd) e, se existirem, os diagramas.
# Os diagramas sempre dão erro (a lista "com aviso" é só de capítulos) e aparecem no achado pelo caminho dentro de
# documentacoes/diagramas/ (por exemplo, contexto/visao-geral.md). Com a pasta como argumento, o script não lê os diagramas.
# A linha "Última conferência: AAAA-MM-DD" tem a data completa e não é achado.
# A data da frase tem de ser a da leitura, o que o script não confere.
# Limites: a frase que atravessa duas linhas é vista em partes, e a data de outra frase não vale para a palavra.

pasta=$1
avisos=${2:-codigos-fontes/scripts/capitulos-com-aviso.txt}

status=0
# Sem a pasta como argumento, lê os capítulos, os apêndices e o prefácio (index.qmd).
if [ -n "$pasta" ]; then
  set -- "$pasta"/*.qmd
else
  [ -d codigos-fontes/apendices ] && [ -f codigos-fontes/index.qmd ] || { echo "apêndices ou prefácio não encontrados em codigos-fontes/" >&2; exit 2; }
  set -- codigos-fontes/capitulos/*.qmd codigos-fontes/apendices/*.qmd codigos-fontes/index.qmd
  if [ -d documentacoes/diagramas ]; then set -- "$@" documentacoes/diagramas/README.md documentacoes/diagramas/*/*.md; fi
fi
lidos=0
for arquivo in "$@"; do
  [ -f "$arquivo" ] || continue
  lidos=$((lidos + 1))
  nome=$(basename "$arquivo")
  nivel=erro
  diagrama=0
  case "$arquivo" in
    */documentacoes/diagramas/*|documentacoes/diagramas/*) diagrama=1; nome=${arquivo#*documentacoes/diagramas/} ;;
    *) if [ -f "$avisos" ] && grep -qxF "$nome" "$avisos"; then nivel=aviso; fi ;;
  esac
  achados=$(LC_ALL=C awk -v nome="$nome" -v nivel="$nivel" -v diagrama="$diagrama" '
    /^```/ { bloco = !bloco; next }
    bloco { next }
    /^## / { secao = ($0 ~ /^## (Exerc|Gabarito)/) ? ($0 ~ /^## Gabarito/ ? "gabarito" : "exercicios") : "" }
    {
      bruta = $0
      l = $0; gsub(/`[^`]*`/, "", l); gsub(/\[@[^]]*\]/, "", l)
      n = split(l, frases, /[.?!] +/)
      for (i = 1; i <= n; i++) {
        f = tolower(frases[i])
        gsub(/(compilação|projeto|arquivo|diretório|pasta|contexto|método|classe|valor|posição|instância|objeto|elemento|linha|iteração|escopo|assembly) +atual/, "", f)
        if ((f ~ /(^|[^a-zà-ú])(hoje|atualmente|atuais|atual|recentes?|até pouco tempo)([^a-zà-ú]|$)/ || (diagrama && f ~ /(^|[^a-zà-ú])ainda não([^a-zà-ú]|$)/)) && f !~ /[0-9][0-9][0-9][0-9]/)
          print nome ":" FNR ": tempo relativo sem data: " substr(frases[i], 1, 60) " [" nivel "]"
      }
      t = tolower(l)
      if (t ~ /só (usa|utiliza)(m)? (os |as )?(recursos|a sintaxe)|(usa|utiliza)(m)? (só|apenas) (os |as )?(recursos|a sintaxe)|escrito só (com|em)|só com (recursos|a sintaxe)|só a sintaxe/)
        print nome ":" FNR ": \"só usa recursos\": diga \"compila no modo de linguagem do C# X\" [" nivel "]"
      if (secao != "") {
        if (bruta ~ /CS[0-9][0-9][0-9][0-9]/) print nome ":" FNR ": código de erro do compilador em " secao " [" nivel "]"
        if (tolower(bruta) ~ /testes? automatizados?/) print nome ":" FNR ": \"teste automatizado\" em " secao " [" nivel "]"
        if (bruta ~ /LangVersion/ && (secao == "gabarito" || bruta !~ /(Acrescente|Mude|Troque|Altere|Defina|Ajuste|Configure|Fixe|Coloque|Adicione|Use|Compile|Edite|Remova|Retire)/))
          print nome ":" FNR ": LangVersion em " secao " sem instrução ao leitor [" nivel "]"
      }
    }
  ' "$arquivo")
  if [ -n "$achados" ]; then
    echo "$achados"
    [ "$nivel" = erro ] && status=1
  fi
done
[ "$lidos" -gt 0 ] || { echo "nenhum arquivo .qmd encontrado" >&2; exit 2; }
exit $status
