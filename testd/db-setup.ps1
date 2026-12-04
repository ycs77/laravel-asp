& "$env:windir\SysWOW64\cscript.exe" //nologo aspisan.vbs db:setup
if ($LASTEXITCODE -ne 0) { throw 'Database setup failed.' }
& "$env:windir\SysWOW64\cscript.exe" //nologo aspisan.vbs db:setup
if ($LASTEXITCODE -ne 0) { throw 'Repeated database setup failed.' }
