$baseUri = 'http://127.0.0.1:8080'
$cookies = Join-Path $env:RUNNER_TEMP 'laravel-asp-cookies.txt'
$headers = Join-Path $env:RUNNER_TEMP 'laravel-asp-post-headers.txt'
$form = & curl.exe -s -c $cookies "$baseUri/users"
$tokenMatch = [regex]::Match(($form -join "`n"), 'name="_token" value="([^"]+)"')
if (-not $tokenMatch.Success) { throw 'The user form did not render a CSRF token.' }
$token = $tokenMatch.Groups[1].Value

$status = & curl.exe -s -b $cookies -o NUL -w '%{http_code}' `
  -d 'name=Ada&email=ada%40example.test' "$baseUri/users"
if ($status -ne '419') {
  & curl.exe -i -s -b $cookies -d 'name=Ada&email=ada%40example.test' "$baseUri/users"
  throw "Expected 419 for a missing CSRF token, got $status."
}

$status = & curl.exe -s -o NUL -w '%{http_code}' `
  --data-urlencode "_token=$token" -d 'name=Ada&email=ada%40example.test' "$baseUri/users"
if ($status -ne '419') { throw "Expected 419 when a token is used without its session, got $status." }

$status = & curl.exe -s -b $cookies -o NUL -w '%{http_code}' `
  --data-urlencode "_token=$token" -d 'name=&email=invalid' "$baseUri/users"
if ($status -ne '422') { throw "Expected 422 for invalid user data, got $status." }

$status = & curl.exe -s -b $cookies -D $headers -o NUL -w '%{http_code}' `
  --data-urlencode "_token=$token" --data-urlencode 'name=Ada Example' `
  --data-urlencode 'email=ada.new@example.test' "$baseUri/users"
if ($status -ne '302') { throw "Expected 302 after creating a user, got $status." }
$location = [regex]::Match((Get-Content -LiteralPath $headers -Raw), '(?im)^Location: (/users/[0-9]+)\r?$')
if (-not $location.Success) { throw 'The new user redirect is missing.' }
$created = Invoke-WebRequest -UseBasicParsing "$baseUri$($location.Groups[1].Value)"
if ($created.Content -notmatch 'Ada Example' -or $created.Content -notmatch 'ada.new@example.test') {
  throw 'The new user page did not render the saved data.'
}
