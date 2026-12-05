@echo off
"%WINDIR%\SysWOW64\cscript.exe" //nologo "%~dp0artisan.vbs" %*
exit /b %ERRORLEVEL%
