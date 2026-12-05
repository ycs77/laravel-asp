. "$PSScriptRoot\..\..\tests\TestCase.ps1"

It 'writes unexpected ASP errors to the application log without exposing details' {
  Import-Module WebAdministration
  $controller = Join-Path $env:SystemDrive `
    'inetpub\laravel-asp-ci\app\Http\Controllers\WelcomeController.asp'
  $source = [System.IO.File]::ReadAllText($controller)
  $needle = 'Dim model, userRow, data'
  if (-not $source.Contains($needle)) { throw 'Could not inject the CI error.' }
  $injected = $needle + "`r`n" + '        Err.Raise vbObjectError + 199, "CI", "CI_ERR_LOG"'
  $source = $source.Replace($needle, $injected)
  [System.IO.File]::WriteAllText($controller, $source,
    (New-Object System.Text.UTF8Encoding($false)))
  Restart-WebAppPool -Name 'DefaultAppPool'
  Start-Sleep -Seconds 2

  $bodyFile = Join-Path $env:RUNNER_TEMP 'laravel-asp-error-body.txt'
  $status = & curl.exe -s -o $bodyFile -w '%{http_code}' 'http://127.0.0.1:8080/'
  if ($status -ne '500') { throw "Expected an injected error to return 500, got $status." }
  if ((Get-Content -LiteralPath $bodyFile -Raw) -ne 'Internal Server Error') {
    throw 'The error response exposed details or changed unexpectedly.'
  }
  $logFile = Join-Path $env:SystemDrive 'inetpub\laravel-asp-ci\storage\logs\laravel.log'
  if (-not (Test-Path -LiteralPath $logFile)) {
    throw 'The application log was not created.'
  }
  $log = Get-Content -LiteralPath $logFile -Raw
  if ($log -notmatch 'local\.ERROR: GET / ASP [0-9A-F]+ CI: CI_ERR_LOG') {
    throw 'The injected ASP error was not found in the application log.'
  }
}
