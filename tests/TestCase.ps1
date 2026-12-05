function It {
  param([string]$Name, [scriptblock]$Body)
  try {
    & $Body
    Write-Host "PASS: $Name"
  } catch {
    throw "FAIL: ${Name}: $($_.Exception.Message)"
  }
}

function GetPage {
  param([string]$Path, [hashtable]$Headers = @{})
  try {
    Invoke-WebRequest -UseBasicParsing -Uri "http://127.0.0.1:8080$Path" `
      -Headers $Headers -TimeoutSec 30 -ErrorAction Stop
  } catch {
    $failure = $_.Exception.Response
    if ($null -eq $failure) { throw }
    [pscustomobject]@{
      StatusCode = [int]$failure.StatusCode
      Headers = $failure.Headers
      Content = ''
    }
  }
}

function AssertStatus {
  param($Response, [int]$Expected)
  $actual = if ($Response -is [string]) { [int]$Response } else { [int]$Response.StatusCode }
  if ($actual -ne $Expected) {
    throw "Expected HTTP $Expected, got $actual."
  }
}

function AssertSee {
  param($Response, [string]$Text)
  if (-not $Response.Content.Contains($Text)) {
    throw "Response did not contain: $Text"
  }
}

function AssertHeader {
  param($Response, [string]$Name, [string]$Expected)
  if ([string]$Response.Headers[$Name] -ne $Expected) {
    throw "Expected ${Name}: $Expected, got '$($Response.Headers[$Name])'."
  }
}
