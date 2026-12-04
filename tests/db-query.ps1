& "$env:windir\SysWOW64\cscript.exe" //nologo tests\database.vbs
if ($LASTEXITCODE -ne 0) { throw 'Generic database query failed.' }
