$apiKey = Get-Content -LiteralPath (Join-Path $env:RUNNER_TEMP 'laravel-asp-api-key.txt') -Raw
foreach ($path in @('/api/users', '/api/users/1')) {
  $uri = "http://127.0.0.1:8080$path"
  $status = & curl.exe -s -o NUL -w '%{http_code}' $uri
  if ($status -ne '401') { throw "Expected 401 without an API key for $path, got $status." }
  $status = & curl.exe -s -o NUL -w '%{http_code}' -H 'X-API-Key: incorrect' $uri
  if ($status -ne '401') { throw "Expected 401 with an incorrect API key for $path, got $status." }
}
$apiUsers = Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:8080/api/users' `
  -Headers @{'X-API-Key' = $apiKey}
if ($apiUsers.Headers['Content-Type'] -notmatch '^application/json') { throw 'Expected JSON content type.' }
$apiRows = ConvertFrom-Json $apiUsers.Content
if ($apiRows.Count -ne 2 -or $apiRows[0].name -ne 'Ada Lovelace' `
    -or $apiRows[1].name -ne 'Grace & Hopper') {
  Write-Host $apiUsers.Content
  throw 'API list did not return both seeded users.'
}
$users = Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:8080/users'
if ($users.Headers['Content-Type'] -notmatch '^text/html;\s*charset=utf-8$') {
  throw "Expected UTF-8 HTML response, got '$($users.Headers['Content-Type'])'."
}
if ($users.Content -notmatch ('Users ' + [char]0x00B7 + ' Laravel ASP')) {
  throw 'User list title was not decoded as UTF-8.'
}
if ($users.Content -notmatch 'Ada Lovelace') { throw 'User list did not render.' }
if ($users.Content -notmatch 'Grace &amp; Hopper') {
  Write-Host $users.Content
  throw 'Blade did not HTML-escape the second user.'
}
$user = Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:8080/users/1'
if ($user.Content -notmatch 'ada@example.test') { throw 'User detail did not render.' }
$apiUser = Invoke-WebRequest -UseBasicParsing 'http://127.0.0.1:8080/api/users/1' `
  -Headers @{'X-API-Key' = $apiKey}
if ((ConvertFrom-Json $apiUser.Content).email -ne 'ada@example.test') { throw 'API detail did not return the seeded user.' }

foreach ($path in @('/users/999', '/api/users/abc', '/missing',
    '/app/Models/User.asp', '/database/laravel-asp.mdb')) {
  $uri = "http://127.0.0.1:8080$path"
  $status = & curl.exe -s -o NUL -w '%{http_code}' $uri
  if ($status -ne '404') { throw "Expected HTTP 404 for $uri, got $status." }
}
$status = & curl.exe -s -o NUL -w '%{http_code}' -H "X-API-Key: $apiKey" `
  'http://127.0.0.1:8080/api/users/999'
if ($status -ne '404') { throw "Expected authenticated API missing user to return 404, got $status." }
