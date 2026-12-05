. "$PSScriptRoot\..\TestCase.ps1"

$apiKey = Get-Content -LiteralPath (Join-Path $env:RUNNER_TEMP 'laravel-asp-api-key.txt') -Raw
$headers = @{'X-API-Key' = $apiKey}

It 'rejects API requests without a valid key' {
  foreach ($path in @('/api/users', '/api/users/1')) {
    AssertStatus (GetPage $path) 401
    AssertStatus (GetPage $path @{'X-API-Key' = 'incorrect'}) 401
  }
}

It 'lists seeded users as JSON' {
  $response = GetPage '/api/users' $headers
  AssertStatus $response 200
  if ($response.Headers['Content-Type'] -notmatch '^application/json') {
    throw 'Expected JSON content type.'
  }
  $rows = ConvertFrom-Json $response.Content
  if ($rows.Count -ne 2 -or $rows[0].name -ne 'Ada Lovelace' `
      -or $rows[1].name -ne 'Grace & Hopper') {
    throw 'API list did not return both seeded users.'
  }
}

It 'shows a user by id as JSON' {
  $response = GetPage '/api/users/1' $headers
  AssertStatus $response 200
  if ((ConvertFrom-Json $response.Content).email -ne 'ada@example.test') {
    throw 'API detail did not return the seeded user.'
  }
}

It 'returns 404 for an invalid or missing user id' {
  AssertStatus (GetPage '/api/users/abc') 404
  AssertStatus (GetPage '/api/users/999' $headers) 404
}
