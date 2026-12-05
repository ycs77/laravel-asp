. "$PSScriptRoot\..\TestCase.ps1"

function ShowIisDiagnostics {
  & curl.exe -i -s 'http://127.0.0.1:8080/' | Select-Object -First 30
  Get-ChildItem 'C:\inetpub\logs\LogFiles' -Filter '*.log' -Recurse | ForEach-Object {
    Get-Content -LiteralPath $_.FullName -Tail 8
  }
  Get-WinEvent -LogName Application -MaxEvents 10 |
    Select-Object TimeCreated, ProviderName, Id, Message | Format-List
}

It 'renders the welcome page with global headers' {
  try {
    $response = GetPage '/'
  } catch {
    ShowIisDiagnostics
    throw
  }
  if ($response.StatusCode -ne 200) { ShowIisDiagnostics }
  AssertStatus $response 200
  if ($response.Headers['Content-Type'] -notmatch '^text/html(?:\s*;|$)') {
    throw "Expected text/html, got '$($response.Headers['Content-Type'])'."
  }
  AssertSee $response 'Hello, Ada Lovelace.'
  AssertHeader $response 'X-App' 'Laravel ASP'
  AssertHeader $response 'X-Powered-By' 'Laravel ASP'
  AssertHeader $response 'X-Understanding' 'optional'
}

It 'lists seeded users with UTF-8 and escaped HTML' {
  $response = GetPage '/users'
  AssertStatus $response 200
  if ($response.Headers['Content-Type'] -notmatch '^text/html;\s*charset=utf-8$') {
    throw "Expected UTF-8 HTML response, got '$($response.Headers['Content-Type'])'."
  }
  AssertSee $response ('Users ' + [char]0x00B7 + ' Laravel ASP')
  AssertSee $response 'Ada Lovelace'
  AssertSee $response 'Grace &amp; Hopper'
}

It 'shows a user by id' {
  $response = GetPage '/users/1'
  AssertStatus $response 200
  AssertSee $response 'ada@example.test'
}

It 'returns 404 for a missing user and unknown route' {
  foreach ($path in @('/users/999', '/missing')) {
    AssertStatus (GetPage $path) 404
  }
}

It 'keeps application files outside the public site' {
  foreach ($path in @('/app/Models/User.asp', '/database/laravel-asp.mdb')) {
    AssertStatus (GetPage $path) 404
  }
}
