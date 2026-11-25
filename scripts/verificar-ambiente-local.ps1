param([string]$Url = 'http://localhost:3000')

$ErrorActionPreference = 'Stop'
$base = $Url.TrimEnd('/')
$id = 'srv-cras-aracaju-01'

try {
    $pagina = Invoke-WebRequest -UseBasicParsing -TimeoutSec 10 -Uri "$base/"
    if ($pagina.StatusCode -ne 200 -or $pagina.Content -notmatch '<div id="root"') {
        throw 'A pagina inicial nao retornou o HTML do InformAju.'
    }

    $categorias = Invoke-RestMethod -TimeoutSec 10 -Uri "$base/api/v1/categorias"
    if (-not $categorias.success -or 'assistencia-social' -notin $categorias.data.categorias.slug) {
        throw 'A API nao retornou a categoria inicial de assistencia social.'
    }

    $busca = Invoke-RestMethod -TimeoutSec 10 -Uri "$base/api/v1/servicos?termo=cras"
    if ($id -notin $busca.data.servicoId) {
        throw 'A busca nao retornou o servico CRAS do catalogo inicial.'
    }

    $detalhe = Invoke-RestMethod -TimeoutSec 10 -Uri "$base/api/v1/servicos/$id"
    if ($detalhe.data.servicoId -ne $id) {
        throw 'A API nao retornou os detalhes do CRAS.'
    }
    $rota = Invoke-WebRequest -UseBasicParsing -TimeoutSec 10 -Uri "$base/servicos/$id"
    if ($rota.StatusCode -ne 200 -or $rota.Content -notmatch '<div id="root"') {
        throw 'O link direto para os detalhes nao retornou o HTML do InformAju.'
    }

    Write-Output "OK: pagina inicial, categorias, busca e link direto em $base"
} catch {
    Write-Error "Falha em ${base}: $($_.Exception.Message)" -ErrorAction Continue
    exit 1
}
