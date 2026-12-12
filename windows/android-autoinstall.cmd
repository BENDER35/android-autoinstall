@echo off
rem Lanzador Windows para android autoinstall (delega en el .ps1 de esta carpeta)
setlocal
powershell -ExecutionPolicy Bypass -File "%~dp0android-autoinstall.ps1" %*
exit /b %ERRORLEVEL%
