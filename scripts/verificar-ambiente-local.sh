#!/usr/bin/env bash
set -eu

base="${1:-http://localhost:3000}"
base="${base%/}"
id='srv-cras-aracaju-01'

verificar() {
    local caminho="$1" padrao="$2" descricao="$3" resposta
    if ! resposta="$(curl --fail --silent --show-error --max-time 10 "$base$caminho")" ||
       ! grep -Eq "$padrao" <<< "$resposta"; then
        printf 'Falha: %s (%s%s)\n' "$descricao" "$base" "$caminho" >&2
        exit 1
    fi
}

verificar / '<div id="root"' 'pagina inicial'
verificar /api/v1/categorias '"slug"[[:space:]]*:[[:space:]]*"assistencia-social"' 'categoria inicial'
verificar '/api/v1/servicos?termo=cras' "\"servicoId\"[[:space:]]*:[[:space:]]*\"$id\"" 'busca por CRAS'
verificar "/api/v1/servicos/$id" "\"servicoId\"[[:space:]]*:[[:space:]]*\"$id\"" 'API de detalhes'
verificar "/servicos/$id" '<div id="root"' 'link direto para detalhes'

printf 'OK: pagina inicial, categorias, busca e link direto em %s\n' "$base"
