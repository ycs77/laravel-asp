try {
  $response = Invoke-WebRequest -UseBasicParsing -Uri 'http://127.0.0.1:8080/' `
    -MaximumRedirection 0 -TimeoutSec 30
} catch {
  if ($_.Exception.Response) {
    Write-Host "HTTP status: $([int]$_.Exception.Response.StatusCode)"
    $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
    Write-Host $reader.ReadToEnd()
  }
  & curl.exe -i -s 'http://127.0.0.1:8080/' | Select-Object -First 30
  Get-ChildItem 'C:\inetpub\logs\LogFiles' -Filter '*.log' -Recurse | ForEach-Object {
    Get-Content -LiteralPath $_.FullName -Tail 8
  }
  Get-WinEvent -LogName Application -MaxEvents 10 |
    Select-Object TimeCreated, ProviderName, Id, Message | Format-List
  throw
}
if ($response.StatusCode -ne 200) {
  throw "Expected HTTP 200, got $($response.StatusCode)."
}
$contentType = $response.Headers['Content-Type']
if ($contentType -notmatch '^text/html(?:\s*;|$)') {
  throw "Expected text/html, got '$contentType'."
}
if ($response.Content -notmatch 'Hello, Ada Lovelace\.') {
  throw 'Expected the Blade welcome view to render the seeded user.'
}
if ($response.Headers['X-App'] -ne 'Laravel ASP') {
  throw 'Expected the global middleware header.'
}
if ($response.Headers['X-Powered-By'] -ne 'Laravel ASP') {
  throw "Expected X-Powered-By: Laravel ASP, got '$($response.Headers['X-Powered-By'])'."
}
if ($response.Headers['X-Understanding'] -ne 'optional') {
  throw 'Expected X-Understanding: optional.'
}
