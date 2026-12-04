Import-Module WebAdministration
$deploymentRoot = Join-Path $env:SystemDrive 'inetpub\laravel-asp-ci'
New-Item -ItemType Directory -Path $deploymentRoot | Out-Null
Copy-Item -LiteralPath (Join-Path $env:GITHUB_WORKSPACE 'public') -Destination $deploymentRoot -Recurse
foreach ($directory in @('app', 'framework', 'routes', 'resources')) {
  Copy-Item -LiteralPath (Join-Path $env:GITHUB_WORKSPACE $directory) -Destination $deploymentRoot -Recurse
}
$databaseDirectory = Join-Path $deploymentRoot 'database'
New-Item -ItemType Directory -Path $databaseDirectory -Force | Out-Null
Copy-Item -LiteralPath (Join-Path $env:GITHUB_WORKSPACE 'database\laravel-asp.mdb') `
  -Destination $databaseDirectory -Force
$siteRoot = Join-Path $deploymentRoot 'public'
icacls.exe $deploymentRoot /grant 'IUSR:(OI)(CI)(RX)' 'IIS_IUSRS:(OI)(CI)(RX)'
if ($LASTEXITCODE -ne 0) {
  throw 'Could not grant IIS read access to the smoke test site.'
}

Start-Service W3SVC
Set-ItemProperty IIS:\AppPools\DefaultAppPool -Name enable32BitAppOnWin64 -Value $true
$apiKey = [guid]::NewGuid().ToString('N')
Set-Content -LiteralPath (Join-Path $env:RUNNER_TEMP 'laravel-asp-api-key.txt') `
  -Value $apiKey -NoNewline
& "$env:windir\System32\inetsrv\appcmd.exe" set apppool 'DefaultAppPool' `
  "/+environmentVariables.[name='LARAVEL_ASP_API_KEY',value='$apiKey']"
if ($LASTEXITCODE -ne 0) { throw 'Could not set the API key for the IIS application pool.' }
New-Website -Name 'Laravel ASP CI' -IPAddress '127.0.0.1' -Port 8080 `
  -PhysicalPath $siteRoot -ApplicationPool 'DefaultAppPool'
& "$env:windir\System32\inetsrv\appcmd.exe" set config 'Laravel ASP CI' `
  -section:system.webServer/asp /enableParentPaths:true /commit:apphost
if ($LASTEXITCODE -ne 0) { throw 'Could not enable ASP parent paths.' }
Set-WebConfigurationProperty -PSPath 'IIS:\' -Location 'Laravel ASP CI' `
  -Filter 'system.webServer/asp' -Name 'scriptErrorSentToBrowser' -Value $true
Set-WebConfigurationProperty -PSPath 'IIS:\' -Location 'Laravel ASP CI' `
  -Filter 'system.webServer/httpErrors' -Name 'errorMode' -Value 'Detailed'
icacls.exe $databaseDirectory /grant 'IUSR:(OI)(CI)(M)' `
  'IIS AppPool\DefaultAppPool:(OI)(CI)(M)' /T
if ($LASTEXITCODE -ne 0) { throw 'Could not grant database write access.' }
