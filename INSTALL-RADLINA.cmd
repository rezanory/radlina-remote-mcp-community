@echo off
setlocal
set "INSTALLER=%TEMP%\RadlinaCommunityInstaller.ps1"
set "INSTALLER_URL=https://raw.githubusercontent.com/rezanory/radlina-remote-mcp-community/9181863bef3b6d43ef469971c65827d8a1542a27/INSTALL-RADLINA.ps1"

echo Radlina Remote MCP Community installer
echo Downloading the reviewed installer from the pinned GitHub revision...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -UseBasicParsing -Uri '%INSTALLER_URL%' -OutFile '%INSTALLER%'; & '%INSTALLER%'; if (-not $?) { exit 1 }; exit 0 } catch { Write-Error $_; exit 1 }"
set "RESULT=%ERRORLEVEL%"

if exist "%INSTALLER%" del "%INSTALLER%" >nul 2>&1
echo.
if "%RESULT%"=="0" (
  echo Installer finished. Review the PASS / BLOCKED summary above.
) else (
  echo Installer stopped with an error. Review the log at %USERPROFILE%\radlina-community-install.log
)
echo.
pause
exit /b %RESULT%
