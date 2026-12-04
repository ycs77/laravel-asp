$script = "$env:windir\SysWOW64\cscript.exe"
$commands = & $script //nologo aspisan.vbs list
if ($LASTEXITCODE -ne 0 -or ($commands -join "`n") -notmatch 'make:controller') {
  throw 'The CLI did not list its commands.'
}
$routes = & $script //nologo aspisan.vbs route:list
$routeText = $routes -join "`n"
if ($LASTEXITCODE -ne 0 -or $routeText -notmatch 'GET /users/\{id\} UserController@Show' `
    -or $routeText -notmatch 'POST /users UserController@Store') {
  throw 'The CLI did not list the registered routes.'
}
& $script //nologo aspisan.vbs make:controller ReportController
if ($LASTEXITCODE -ne 0) { throw 'Controller generation failed.' }
$controller = 'app\Http\Controllers\ReportController.asp'
if ((Get-Content -LiteralPath $controller -Raw) -notmatch 'Class ReportController') {
  throw 'The generated controller is missing its class.'
}
$source = (Get-Content -LiteralPath $controller -Raw).Replace('<%', '').Replace('%>', '')
$syntaxFile = Join-Path $env:RUNNER_TEMP 'generated-controller.vbs'
Set-Content -LiteralPath $syntaxFile -Value $source -Encoding Ascii
& $script //nologo $syntaxFile
if ($LASTEXITCODE -ne 0) { throw 'The generated controller has invalid VBScript.' }
& $script //nologo aspisan.vbs make:controller ReportController
if ($LASTEXITCODE -eq 0) { throw 'Controller generation overwrote an existing file.' }
$global:LASTEXITCODE = 0
Remove-Item -LiteralPath $controller
