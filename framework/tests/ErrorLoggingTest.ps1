. "$PSScriptRoot\..\..\tests\TestCase.ps1"

It 'logs unexpected ASP errors without exposing details' {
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
  & "$env:windir\System32\netsh.exe" http flush logbuffer
  if ($LASTEXITCODE -ne 0) { throw 'Could not flush the IIS log buffer.' }

  $found = $false
  for ($attempt = 0; $attempt -lt 10 -and -not $found; $attempt++) {
    $logFiles = Get-ChildItem 'C:\inetpub\logs\LogFiles' -Filter '*.log' -Recurse
    foreach ($logFile in $logFiles) {
      if ((Get-Content -LiteralPath $logFile.FullName -Raw) -match 'CI_ERR_LOG') {
        $found = $true
        break
      }
    }
    if (-not $found) { Start-Sleep -Seconds 1 }
  }
  if (-not $found) {
    foreach ($logFile in $logFiles) {
      Write-Host $logFile.FullName
      Get-Content -LiteralPath $logFile.FullName -Tail 5
    }
    throw 'The injected ASP error was not found in the IIS log.'
  }
}
