$ErrorActionPreference = 'Stop'
$repository = Split-Path -Parent $PSScriptRoot
$destination = Join-Path $repository 'public\_app'

if (Test-Path -LiteralPath $destination) {
    Remove-Item -LiteralPath $destination -Recurse -Force
}
New-Item -ItemType Directory -Path $destination | Out-Null

foreach ($directory in @('app', 'framework', 'routes', 'resources', 'database')) {
    Copy-Item -LiteralPath (Join-Path $repository $directory) -Destination $destination -Recurse
}

$database = Join-Path $destination 'database\data\laravel-asp.mdb'
if (-not (Test-Path -LiteralPath $database)) {
    throw 'Run the Seeder before building: the Access database is missing.'
}
