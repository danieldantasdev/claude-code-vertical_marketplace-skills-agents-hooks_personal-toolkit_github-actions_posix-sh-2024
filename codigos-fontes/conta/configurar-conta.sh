#!/bin/sh
# Configura, na conta do GitHub, os tipos de issue e os campos de issue em português.
# Idempotente: renomeia os padrões em inglês, cria o que falta e não mexe no que já está certo.
# POSIX sh. Requer gh com o escopo "user" (gh auth refresh -s user) e jq.

set -eu

gql() { gh api graphql -f query="$1"; }
erro() { printf 'erro: %s\n' "$1" >&2; exit 1; }
command -v jq >/dev/null 2>&1 || erro "jq não encontrado"

conta=$(gql '{viewer{id issueTypes(first:25){nodes{id name}} issueFields(first:50){nodes{__typename ... on IssueFieldSingleSelect{id name} ... on IssueFieldDate{id name} ... on IssueFieldNumber{id name} ... on IssueFieldText{id name}}}}}') \
  || erro "sem permissão para ler a conta; rode: gh auth refresh -s user"
dono_id=$(printf '%s' "$conta" | jq -r .data.viewer.id)

tipo_id() { printf '%s' "$conta" | jq -r --arg n "$1" '.data.viewer.issueTypes.nodes[] | select(.name == $n) | .id'; }
campo_id() { printf '%s' "$conta" | jq -r --arg n "$1" '.data.viewer.issueFields.nodes[] | select(.name == $n) | .id'; }

# Tipos: nome antigo (ou vazio), nome novo, descrição, cor
tipo() {
  antigo=$1 novo=$2 descricao=$3 cor=$4
  id=$(tipo_id "$novo")
  [ -n "$id" ] || { [ -n "$antigo" ] && id=$(tipo_id "$antigo"); } || true
  if [ -n "$id" ]; then
    gql "mutation{updateIssueType(input:{issueTypeId:\"$id\",name:\"$novo\",description:\"$descricao\",color:$cor,isEnabled:true}){issueType{name}}}" >/dev/null
    printf 'tipo atualizado: %s\n' "$novo"
  else
    gql "mutation{createIssueType(input:{ownerId:\"$dono_id\",isEnabled:true,name:\"$novo\",description:\"$descricao\",color:$cor}){issueType{name}}}" >/dev/null
    printf 'tipo criado: %s\n' "$novo"
  fi
}

tipo Feature "Funcionalidade" "Nova funcionalidade, melhoria ou ideia" BLUE
tipo Bug "Erro" "Problema ou comportamento inesperado; em produção, usar prioridade Urgente" RED
tipo Task "Tarefa" "Trabalho que não é funcionalidade nem erro, como estudo ou organização" YELLOW
tipo "" "Documentação" "Só documentação, sem mudança de código" GRAY
tipo "" "Manutenção" "Configuração, dependências, scripts e CI" ORANGE
tipo "" "Refatoração" "Reestruturação sem mudar comportamento" PURPLE
tipo "" "Testes" "Testes automatizados, sem mudança de código de produção" GREEN

# Visibilidade pública (ALL): com a restrita (RESTRICTED), o GitHub não deixa um Project com esses campos ficar público.
# Campos: nome antigo (ou vazio), nome novo, descrição, tipo de dado, opções (GraphQL) ou vazio
campo() {
  antigo=$1 novo=$2 descricao=$3 dado=$4 opcoes=$5
  extra=""
  id=$(campo_id "$novo")
  if [ -z "$id" ]; then
    [ -n "$opcoes" ] && extra=",options:[$opcoes]"
    [ -n "$antigo" ] && id=$(campo_id "$antigo")
  fi
  if [ -n "$id" ]; then
    gql "mutation{updateIssueField(input:{id:\"$id\",name:\"$novo\",description:\"$descricao\",visibility:ALL$extra}){clientMutationId}}" >/dev/null
    printf 'campo atualizado: %s\n' "$novo"
  else
    gql "mutation{createIssueField(input:{ownerId:\"$dono_id\",name:\"$novo\",description:\"$descricao\",dataType:$dado,visibility:ALL$extra}){clientMutationId}}" >/dev/null
    printf 'campo criado: %s\n' "$novo"
  fi
}

campo Priority "Prioridade" "Importância atual da tarefa" SINGLE_SELECT \
  '{name:"Urgente",color:PINK,priority:1},{name:"Alta",color:RED,priority:2},{name:"Média",color:YELLOW,priority:3},{name:"Baixa",color:GREEN,priority:4}'
campo Effort "Esforço" "Esforço relativo para concluir a tarefa" SINGLE_SELECT \
  '{name:"Alto",color:RED,priority:1},{name:"Médio",color:YELLOW,priority:2},{name:"Baixo",color:GREEN,priority:3}'
campo "Start date" "Data de início" "Data em que o trabalho começa" DATE ""
campo "Target date" "Data de entrega" "Data prevista para concluir a tarefa" DATE ""
campo "" "Estimativa (horas)" "Horas previstas para concluir a tarefa" NUMBER ""
campo "" "Modelo sugerido" "Família do modelo de linguagem que vale a pena usar na tarefa, sem a versão" SINGLE_SELECT \
  '{name:"Fable",color:PURPLE,priority:1},{name:"Opus",color:BLUE,priority:2},{name:"Sonnet",color:GREEN,priority:3},{name:"Haiku",color:GRAY,priority:4}'
campo "" "Esforço de raciocínio" "Quanto o modelo de linguagem deve pensar; o tamanho do trabalho fica no Esforço" SINGLE_SELECT \
  '{name:"Máximo",color:PINK,priority:1},{name:"Extra",color:RED,priority:2},{name:"Alto",color:ORANGE,priority:3},{name:"Médio",color:YELLOW,priority:4},{name:"Baixo",color:GREEN,priority:5}'
