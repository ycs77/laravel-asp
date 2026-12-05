$artisan = '.\artisan.bat'
$commands = & $artisan
$commandText = $commands -join "`n"
if ($LASTEXITCODE -ne 0 -or $commandText -notmatch 'make:controller' `
    -or $commandText -notmatch 'db:create' -or $commandText -notmatch 'migrate' `
    -or $commandText -notmatch 'migrate:fresh' -or $commandText -notmatch 'make:migration' `
    -or $commandText -notmatch 'db:seed' -or $commandText -match 'db:setup' `
    -or $commandText -match '(?m)^\s*list\s') {
  throw 'The CLI did not list its commands.'
}
$listedCommands = @($commands | Select-Object -Skip 1 | ForEach-Object { ($_.Trim() -split '\s+')[0] })
if (($listedCommands -join ',') -ne (($listedCommands | Sort-Object) -join ',')) {
  throw 'The CLI commands are not alphabetically ordered.'
}
$routes = & $artisan route:list
$routeText = $routes -join "`n"
if ($LASTEXITCODE -ne 0 -or $routeText -notmatch 'GET /users/\{id\} UserController@Show' `
    -or $routeText -notmatch 'POST /users UserController@Store') {
  throw 'The CLI did not list the registered routes.'
}
& $artisan make:controller ReportController
if ($LASTEXITCODE -ne 0) { throw 'Controller generation failed.' }
$controller = 'app\Http\Controllers\ReportController.asp'
if ((Get-Content -LiteralPath $controller -Raw) -notmatch 'Class ReportController') {
  throw 'The generated controller is missing its class.'
}
$source = (Get-Content -LiteralPath $controller -Raw).Replace('<%', '').Replace('%>', '')
$syntaxFile = Join-Path $env:RUNNER_TEMP 'generated-controller.vbs'
Set-Content -LiteralPath $syntaxFile -Value $source -Encoding Ascii
& "$env:windir\SysWOW64\cscript.exe" //nologo $syntaxFile
if ($LASTEXITCODE -ne 0) { throw 'The generated controller has invalid VBScript.' }
& $artisan make:controller ReportController
if ($LASTEXITCODE -eq 0) { throw 'Controller generation overwrote an existing file.' }
$global:LASTEXITCODE = 0
Remove-Item -LiteralPath $controller

& $artisan make:migration create_reports_table
if ($LASTEXITCODE -ne 0) { throw 'Migration generation failed.' }
$migration = Get-ChildItem 'database\migrations\*_create_reports_table.asp' | Select-Object -Last 1
if (-not $migration) { throw 'The generated migration is missing.' }
$migrationSource = Get-Content -LiteralPath $migration.FullName -Raw
if ($migrationSource -notmatch 'Class CreateReportsTable' `
    -or $migrationSource -notmatch 'Schema.Table\("reports"\)' `
    -or $migrationSource -notmatch 'Schema.Drop "reports"') {
  throw 'The generated migration is missing its schema methods.'
}
& $artisan make:migration create_reports_table
if ($LASTEXITCODE -eq 0) { throw 'Migration generation overwrote an existing file.' }
$global:LASTEXITCODE = 0
Remove-Item -LiteralPath $migration.FullName

$schemaSource = ''
foreach ($schemaPath in @(
  'framework\src\Database\Schema\SchemaIdentifier.asp',
  'framework\src\Database\Schema\SchemaBlueprint.asp',
  'framework\src\Database\Schema\SchemaBuilder.asp'
)) {
  $schemaSource += (Get-Content -LiteralPath $schemaPath -Raw).Replace('<%', '').Replace('%>', '') + "`r`n"
}
$schemaFile = Join-Path $env:RUNNER_TEMP 'schema.vbs'
Set-Content -LiteralPath $schemaFile -Value $schemaSource -Encoding Ascii
$schemaOutput = & "$env:windir\SysWOW64\cscript.exe" //nologo $schemaFile 2>&1
if ($LASTEXITCODE -ne 0 -or ($schemaOutput -join "`n") -match 'compilation error') {
  $schemaOutput | Write-Host
  throw 'The schema builder has invalid VBScript.'
}
