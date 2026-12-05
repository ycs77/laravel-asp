. "$PSScriptRoot\..\TestCase.ps1"

$baseUri = 'http://127.0.0.1:8080'

function NewCsrfSession {
  $cookies = Join-Path $env:RUNNER_TEMP "laravel-asp-cookies-$([guid]::NewGuid().ToString('N')).txt"
  $form = & curl.exe -fsS -c $cookies "$baseUri/users"
  if ($LASTEXITCODE -ne 0) { throw 'The user form could not be loaded.' }
  $tokenMatch = [regex]::Match(($form -join "`n"), 'name="_token" value="([^"]+)"')
  if (-not $tokenMatch.Success) { throw 'The user form did not render a CSRF token.' }
  [pscustomobject]@{ Cookies = $cookies; Token = $tokenMatch.Groups[1].Value }
}

It 'renders a CSRF token in the user form' {
  $session = NewCsrfSession
  if (-not $session.Token) { throw 'The CSRF token is empty.' }
}

It 'rejects a POST without a CSRF token' {
  $session = NewCsrfSession
  $status = & curl.exe -s -b $session.Cookies -o NUL -w '%{http_code}' `
    -d 'name=Ada&email=ada%40example.test' "$baseUri/users"
  AssertStatus $status 419
}

It 'rejects a CSRF token without its session' {
  $session = NewCsrfSession
  $status = & curl.exe -s -o NUL -w '%{http_code}' `
    --data-urlencode "_token=$($session.Token)" -d 'name=Ada&email=ada%40example.test' "$baseUri/users"
  AssertStatus $status 419
}

It 'rejects invalid user input' {
  $session = NewCsrfSession
  $status = & curl.exe -s -b $session.Cookies -o NUL -w '%{http_code}' `
    --data-urlencode "_token=$($session.Token)" -d 'name=&email=invalid' "$baseUri/users"
  AssertStatus $status 422
}

It 'creates a user and redirects to the detail page' {
  $session = NewCsrfSession
  $headers = Join-Path $env:RUNNER_TEMP 'laravel-asp-post-headers.txt'
  $status = & curl.exe -s -b $session.Cookies -D $headers -o NUL -w '%{http_code}' `
    --data-urlencode "_token=$($session.Token)" --data-urlencode 'name=Ada Example' `
    --data-urlencode 'email=ada.new@example.test' "$baseUri/users"
  AssertStatus $status 302
  $location = [regex]::Match((Get-Content -LiteralPath $headers -Raw), '(?im)^Location: (/users/[0-9]+)\r?$')
  if (-not $location.Success) { throw 'The new user redirect is missing.' }
  $created = GetPage ($location.Groups[1].Value)
  AssertStatus $created 200
  AssertSee $created 'Ada Example'
  AssertSee $created 'ada.new@example.test'
}
