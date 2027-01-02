# Funções comuns dos hooks (POSIX sh). Incluir com: . "$(dirname -- "$0")/comum.sh"
# Os hooks falham abertos: sem jq ou com entrada inesperada, saem com 0 e não bloqueiam nada.
# shellcheck disable=SC2034 # COMANDO, COMANDO_SEM_HEREDOC e DIRETORIO são lidos pelos scripts que incluem este arquivo

ler_entrada() {
  ENTRADA=$(cat)
  command -v jq >/dev/null 2>&1 || exit 0
  COMANDO=$(printf '%s' "$ENTRADA" | jq -r '.tool_input.command // empty' 2>/dev/null) || exit 0
  DIRETORIO=$(printf '%s' "$ENTRADA" | jq -r '.cwd // empty' 2>/dev/null) || DIRETORIO=""
  [ -n "$COMANDO" ] || exit 0
  tirar_corpos_de_heredoc
}

# COMANDO_SEM_HEREDOC: o comando sem o corpo dos heredocs que escrevem texto (por exemplo
# "cat > arquivo <<EOF"), para que um texto que só cita git ou gh não pareça uma chamada.
# Só sai o corpo cuja marca de fim aparece mais adiante, numa linha só com ela; heredoc aberto
# sem fechar, "<<" dentro de aspas e heredoc lido por um shell (sh, bash, zsh, eval, source),
# cujo corpo é executado, ficam como estão. Falhando o awk, vale o comando inteiro.
tirar_corpos_de_heredoc() {
  COMANDO_SEM_HEREDOC=$(printf '%s\n' "$COMANDO" | awk '
    { linha[NR] = $0 }
    END {
      i = 1
      while (i <= NR) {
        print linha[i]
        marca = ""
        if (match(linha[i], /<<-?[ \t]*["'"'"']?[A-Za-z_][A-Za-z0-9_.-]*/) && substr(linha[i], RSTART - 1, 1) != "<" &&
            linha[i] !~ /(^|[^A-Za-z0-9_])(sh|bash|zsh|dash|ksh|eval|source)([^A-Za-z0-9_]|$)/) {
          marca = substr(linha[i], RSTART, RLENGTH)
          sub(/^<<-?[ \t]*["'"'"']?/, "", marca)
        }
        fim = 0
        if (marca != "") {
          for (j = i + 1; j <= NR; j++) {
            corpo = linha[j]; sub(/^\t+/, "", corpo)
            if (corpo == marca) { fim = j; break }
          }
        }
        if (fim) i = fim + 1; else i++
      }
    }') || COMANDO_SEM_HEREDOC=$COMANDO
  [ -n "$COMANDO_SEM_HEREDOC" ] || COMANDO_SEM_HEREDOC=$COMANDO
}

# Verdadeiro se o texto inteiro do comando contém o padrão (regex estendida, sem diferenciar
# maiúsculas). Serve para o que pode estar dentro de um heredoc, como a mensagem de um commit.
comando_contem() {
  printf '%s\n' "$COMANDO" | grep -Eiq -- "$1"
}

# Verdadeiro se o comando, sem o corpo dos heredocs de texto, contém o padrão. Serve para
# reconhecer a chamada (git commit, git push, gh pr create) e as opções dela.
chamada_contem() {
  printf '%s\n' "$COMANDO_SEM_HEREDOC" | grep -Eiq -- "$1"
}

eh_git_commit() { chamada_contem 'git([[:space:]]+[^[:space:]]+)*[[:space:]]+commit'; }
eh_git_push() { chamada_contem 'git([[:space:]]+[^[:space:]]+)*[[:space:]]+push'; }

# Uma parte por linha: separa em ; & | e quebras de linha, abre uma parte nova em cada palavra
# git ou gh solta e fica só com as que começam por git ou gh (depois de espaços, parênteses,
# chaves, variáveis de ambiente, sudo, command ou exec).
partes_do_comando() {
  printf '%s\n' "$COMANDO_SEM_HEREDOC" | tr ';' '\n' | tr '&' '\n' | tr '|' '\n' |
    sed -E -e "s/[\"'](git|gh|push)[\"']/\\1/g" |
    sed -E -e 's/(^|[^[:alnum:]_.-])(git|gh)([[:space:]])/\1\
\2\3/g' |
    sed -E -e 's/^[[:space:](){}!]*//' -e ':a' -e 's/^[A-Za-z_][A-Za-z0-9_]*=[^[:space:]]*[[:space:]]+//' -e 'ta' \
      -e 's/^(sudo|command|exec|time)[[:space:]]+//' |
    grep -E '^(git|gh)([[:space:]]|$)' || true
}

# alvos_do_git SUBCOMANDO: uma linha para cada "git ... SUBCOMANDO" do comando, na ordem, com cinco
# campos separados pelo caractere 037: a pasta em que ele roda, o --git-dir, o --work-tree, a branch
# para a qual o mesmo comando mudou antes nessa pasta e a chamada a partir do subcomando. A pasta começa na da
# conversa e segue cd, pushd e git -C, também dentro de ( ). O texto entre aspas só vale como comando
# depois de sh -c ou eval e dentro de $( ). Pasta "?" é repositório desconhecido: caminho com variável
# (salvo PWD e HOME), crases ou curinga, "cd -", popd, GIT_DIR ou GIT_WORK_TREE. Uma pasta que não
# existe sai como está escrita.
# Com "nova-branch" no lugar do subcomando, sai só a pasta de cada criação de branch (switch, checkout e
# worktree add), e ela serve de prova: o que deixa dúvida sai como "?". A pasta começa desconhecida, porque a
# gravada na conversa pode não ser a do comando, e volta a ser com uma função no comando, com o cd depois de
# || ou de um teste com &&, num pipe ou em segundo plano, e no fim do if, do laço, do case ou das chaves que a
# mudaram. A variável é trocada pelo valor se o nome dela só aparece, sem o $, onde é definida, fora de uma
# condição, e o mktemp vira /tmp/mktemp.
alvos_do_git() {
  printf '%s\n' "$COMANDO_SEM_HEREDOC" | sed "s/[\"']git[\"']/git/g" |
    SUBCOMANDO="$1" PASTA="${DIRETORIO:-$PWD}" LC_ALL=C awk '
    # lê a palavra que começa em i, sem as aspas, e deixa i depois dela
    function palavra(   c, p, aspa, dentro) {
      while (substr(t, i, 1) ~ /[ \t]/) i++
      p = ""; aspa = ""; dentro = 0
      for (; i <= n; i++) {
        c = substr(t, i, 1)
        if (aspa == "" && dentro == 0 && (c == fim || c ~ /[ \t\n;&|()<>]/)) break
        if (c == "\\" && aspa != "\047") { i++; p = p substr(t, i, 1); continue }
        if (c == "$" && substr(t, i + 1, 1) == "(" && aspa != "\047") { dentro++; i++; p = p "$("; continue }
        if (dentro && c == ")") dentro--
        if (aspa == "" && c ~ /["\047]/) { aspa = c; continue }
        if (c == aspa) { aspa = ""; continue }
        p = p c
      }
      return p
    }
    # o nome da variável aparece sem o $ uma vez só, a da definição: for, read, declare e unset também contam
    function unica(nome,   resto, vezes) {
      if (nome in contada) return contada[nome]
      resto = t; vezes = 0
      while (match(resto, "(^|[^A-Za-z0-9_$.{/-])" nome "([^A-Za-z0-9_]|$)")) { vezes++; resto = substr(resto, RSTART + (RLENGTH > 1 ? RLENGTH - 1 : 1)) }
      return contada[nome] = vezes == 1
    }
    # troca as variáveis que o comando definiu e a pasta criada pelo mktemp
    function resolve(p,   nome, v, resto_p) {
      while (match(p, /[$]([A-Za-z_][A-Za-z0-9_]*|[{][A-Za-z_][A-Za-z0-9_]*[}])/)) {
        nome = substr(p, RSTART + 1, RLENGTH - 1); v = substr(p, RSTART, RLENGTH); resto_p = substr(p, RSTART + RLENGTH); p = substr(p, 1, RSTART - 1)
        gsub(/[{}]/, "", nome)
        if (nome in valor && unica(nome)) v = valor[nome]
        gsub(/[$]/, "\001", v); p = p v resto_p
      }
      gsub("\001", "$", p)
      if (match(p, /^[$][(]mktemp[ \t]+-d[)]/)) p = "/tmp/mktemp" substr(p, RLENGTH + 1)
      else if (match(p, /^[$][(]mktemp[ \t]+-d[ \t]+[^ \t()$`]+[)]/)) { v = substr(p, 1, RLENGTH - 1); sub(/^.*[ \t]/, "", v); p = v substr(p, RLENGTH + 1) }
      return p
    }
    # guarda o valor da variável definida em i, salvo o que só vale para um comando (A=1 B=2 comando)
    function define(   nome, volta, v) {
      if (substr(t, 1, i - 1) ~ /[&|][ \t\n]*$/) return
      volta = i; nome = substr(t, i, 80); sub(/=.*/, "", nome); i += length(nome) + 1
      v = resolve(palavra())
      while (substr(t, i, 80) ~ /^[ \t]+[A-Za-z_][A-Za-z0-9_]*=/) palavra()
      if (substr(t, i, 80) !~ /^[ \t]+[^ \t\n;&|()#]/) { valor[nome] = v; vale_em[nome] = nivel; bloco_de[nome] = blocos }
      i = volta
    }
    # o cd lido até i pode não rodar ou não valer para o que vem depois
    function incerto(antes,   resto) {
      if (antes ~ /[|][ \t\n]*$/) return 1
      resto = antes; sub(/.*[;\n]/, "", resto)
      if (antes ~ /&&[ \t\n]*$/ && resto ~ /(^|[ \t(&|])(\[+|test|grep|!)[ \t]/) return 1
      resto = substr(t, i); sub(/[;\n)].*/, "", resto); gsub(/[<>]&|&>/, "", resto)
      antes = resto; sub(/(&&|[|][|]).*/, "", antes); gsub(/&&/, "", resto)
      return antes ~ /[|]/ || resto ~ /&/
    }
    function junta(base, caminho) {
      if (criacao) caminho = resolve(caminho)
      if (caminho == "" || caminho == "$(git rev-parse --show-toplevel)") return base
      if (match(caminho, /^([$]PWD|[$][{]PWD[}]|[$][(]pwd[)])(\/|$)/)) return junta(base, substr(caminho, RLENGTH + 1))
      if (match(caminho, /^(~|[$]HOME|[$][{]HOME[}])(\/|$)/)) return junta(ENVIRON["HOME"], substr(caminho, RLENGTH + 1))
      if (caminho == "-" || caminho ~ /[$`*?[]|^~/) return "?"
      if (caminho ~ /^\//) return caminho
      return base == "?" ? "?" : base "/" caminho
    }
    # a branch para a qual o comando mudou na pasta, ou numa que a contém
    function branch_de(onde) {
      while (!(onde in mudou)) if (onde ~ /(^|\/)[.][.]$/ || !sub(/\/[^\/]*$/, "", onde)) return ""
      return mudou[onde]
    }
    function chamada(   onde, dir, arvore, p, resto, nova) {
      onde = pasta; dir = arvore = ""
      while ((p = palavra()) ~ /^-/) {
        if (p == "-C") onde = junta(onde, palavra())
        else if (p == "-c" || p == "--namespace" || p == "--config-env") palavra()
        else if (p == "--git-dir") dir = palavra()
        else if (p ~ /^--git-dir=/) dir = substr(p, 11)
        else if (p == "--work-tree") arvore = palavra()
        else if (p ~ /^--work-tree=/) arvore = substr(p, 13)
      }
      if (criacao) {
        resto = substr(t, i); sub(/[\n;&|].*/, "", resto)
        if (!texto && (p == "switch" && resto ~ /[ \t](-[A-Za-z]*[cC]|--create|--force-create)([ \t=]|$)/ || p == "checkout" && resto ~ /[ \t]-[A-Za-z]*[bB]([ \t]|$)/ || p == "worktree" && resto ~ /^[ \t]+add[ \t]/))
          print (dir != "" || arvore != "" || ambiente || exportada ? "?" : onde)
        return
      }
      if (p == "switch" || p == "checkout") {
        if (texto) return
        nova = p == "switch"
        while ((p = palavra()) ~ /^-/) if (p ~ /^-[A-Za-z]*[bB]$/) { p = palavra(); nova = 1; break }
        if (nova) mudou[onde] = p
        else if (p ~ /^(main|master)$/ || branch_de(onde) ~ /^(main|master)$/) delete mudou[onde]
        return
      }
      if (p != ENVIRON["SUBCOMANDO"]) return
      if (dir != "") dir = junta(onde, dir)
      if (arvore != "") arvore = junta(onde, arvore)
      if (dir == "?" || arvore == "?" || ambiente || exportada) onde = "?"
      resto = substr(t, i)
      if (match(resto, /[\n;&|]/)) resto = substr(resto, 1, RSTART - 1)
      if (match(resto, /[^A-Za-z0-9_.-](git|gh)[ \t]/)) resto = substr(resto, 1, RSTART)
      printf "%s\037%s\037%s\037%s\037%s\n", onde, dir, arvore, (dir == "" ? branch_de(onde) : ""), p resto
    }
    # abre um trecho que termina em FECHA; em TEXTO nada é comando, e o que ISOLA não muda a pasta de fora
    function abre(fecha, eh_texto, isola) {
      nivel++
      antes_fim[nivel] = fim; antes_texto[nivel] = texto; antes_pasta[nivel] = pasta; antes_exportada[nivel] = exportada; antes_ambiente[nivel] = ambiente; isolado[nivel] = isola
      fim = fecha; texto = eh_texto
    }
    function fecha_trecho(   p) {
      if (isolado[nivel]) { pasta = antes_pasta[nivel]; exportada = antes_exportada[nivel] }
      fim = antes_fim[nivel]; texto = antes_texto[nivel]; ambiente = antes_ambiente[nivel]; nivel--
      for (p in vale_em) if (vale_em[p] > nivel) { delete valor[p]; delete vale_em[p] }
    }
    { t = t (NR > 1 ? "\n" : "") $0 }
    END {
      gsub(/\\\n/, " ", t); n = length(t)
      criacao = ENVIRON["SUBCOMANDO"] == "nova-branch"; pasta = criacao ? "?" : ENVIRON["PASTA"]
      fim = ""; texto = nivel = ambiente = exportada = 0
      comeco = "(^|[;&|(){\n\"\047`]|(^|[^A-Za-z0-9_])(if|then|elif|else|while|until|do|command|builtin|time|!))[ \t]*([A-Za-z_][A-Za-z0-9_]*=[^ \t;&|()]*[ \t]+)*$"
      definicao = comeco; sub(/[$]$/, "((export|readonly)[ \t]+)?$", definicao)
      for (i = 1; i <= n; i++) {
        c = substr(t, i, 1); anterior = i > 1 ? substr(t, i - 1, 1) : "\n"
        if (c == "\\" && !(fim == "\047" && substr(t, i + 1, 1) == "\047")) { if (substr(t, i + 1, 4) !~ /^git[ \t]/) i++; continue }
        if (c == fim) { fecha_trecho(); continue }
        if (c == "`" && !(texto && fim == "\047")) { abre("`", 0, 1); continue }
        if (criacao && !texto && c == "(" && substr(t, i + 1, 1) == ")") { print "?"; exit }
        if (c == "(" && (!texto || fim == "\"" && anterior == "$")) { abre(")", 0, 1); continue }
        if (c == "g" && anterior !~ /[A-Za-z0-9_.-]/ && substr(t, i, 4) ~ /^git[ \t]/) { i += 3; chamada(); i--; continue }
        if (texto) continue
        if (c ~ /["\047]/) {
          perto = substr(t, i > 200 ? i - 200 : 1, i > 200 ? 200 : i - 1)
          if (perto ~ /(^|[^A-Za-z0-9_])eval[ \t]+$/) abre(c, 0, 0)
          else abre(c, perto !~ /(^|[^A-Za-z0-9_])(ba|z|da|k)?sh([ \t]+([-+][^ \t]*o[ \t]+[a-z]+|[-+][^ \t]+))*[ \t]+-[A-Za-z]*c[ \t]+[$]?$/, 1)
          continue
        }
        if (c == "#" && anterior ~ /[ \t\n;]/) { while (i < n && substr(t, i + 1, 1) != "\n" && !(fim ~ /["\047`]/ && substr(t, i + 1, 1) == fim)) i++; continue }
        if (criacao && blocos && substr(t, i, 2) == ";;") pasta = antes_do_bloco[blocos]
        if (c ~ /[;&|\n]/) { ambiente = 0; continue }
        if (anterior ~ /[A-Za-z0-9_.-]/) continue
        if (substr(t, i, 14) ~ /^GIT_(DIR|WORK_TREE)([^A-Za-z0-9_]|$)/) {
          if (substr(t, 1, i - 1) ~ /export([ \t]+[^ \t\n;&|]+)*[ \t]+$/) exportada = 1
          else if (substr(t, i, 14) ~ /=/) ambiente = 1
          continue
        }
        if (criacao && substr(t, i, 80) ~ /^[A-Za-z_][A-Za-z0-9_]*=/ && substr(t, 1, i - 1) ~ definicao) { define(); continue }
        if (criacao && (match(substr(t, i, 9), /^(if|case|while|until|for|select|elif|else|fi|done|esac|function)([ \t\n;&|)]|$)/) || match(substr(t, i, 2), /^[{][ \t\n]/) || c == "}" && anterior ~ /[ \t\n;]/) && substr(t, 1, i - 1) ~ comeco) {
          p = c ~ /[{}]/ ? c : substr(t, i, RLENGTH); gsub(/[^a-z{}]/, "", p)
          if (p == "function") { print "?"; exit }
          if (p ~ /^(fi|done|esac|})$/) {
            if (blocos && pasta != antes_do_bloco[blocos--]) pasta = "?"
            for (p in bloco_de) if (bloco_de[p] > blocos) { delete valor[p]; delete bloco_de[p] }
          } else if (p !~ /^el/) antes_do_bloco[++blocos] = pasta
          else if (blocos) pasta = antes_do_bloco[blocos]
          continue
        }
        if (c ~ /[cp]/ && match(substr(t, i, 6), /^(cd|pushd|popd)([ \t\n;&|)`"\047]|$)/) && substr(t, 1, i - 1) ~ comeco) {
          resto = substr(t, 1, i - 1); p = substr(t, i, 4); i += (p ~ /^cd/ ? 2 : p == "popd" ? 4 : 5)
          if (p == "popd") { pasta = "?"; i--; continue }
          while ((p = palavra()) ~ /^-[A-Za-z@-]+$/) { }
          pasta = criacao && incerto(resto) ? "?" : junta(pasta, p == "" ? "~" : p); i--
        }
      }
    }'
}

# git_no_alvo LINHA ARGUMENTOS...: roda o git no repositório de uma linha de alvos_do_git
# (falha quando ele é desconhecido ou a pasta não existe)
git_no_alvo() (
  IFS=$(printf '\037') read -r onde dir arvore _ <<ALVO
$1
ALVO
  shift
  [ "$onde" != "?" ] && cd -- "$onde" 2>/dev/null || exit 1
  if [ -n "$dir" ]; then set -- --git-dir="$dir" --work-tree="${arvore:-$onde}" "$@"
  elif [ -n "$arvore" ]; then set -- --work-tree="$arvore" "$@"; fi
  git "$@" 2>/dev/null
)

# Bloqueia a chamada: a mensagem vai para o Claude pelo stderr, e o código 2 impede o comando.
bloquear() {
  printf 'Bloqueado pelo plugin base: %s\n' "$1" >&2
  exit 2
}
