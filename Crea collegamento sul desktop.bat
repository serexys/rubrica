@echo off
rem Crea sul desktop il collegamento "Rubrica" con l'icona.
rem Funziona da qualunque posto: usa i percorsi relativi a questo file, che sta nella cartella principale della rubrica.
rem Se sposti la cartella della rubrica, riesegui questo file.
rem Si apre in una scheda normale del browser (senza --app: la finestra --app mostrava la favicon sgranata).
setlocal
set "RUBRICA=%~dp0rubrica\index.html"
set "ICONA=%~dp0icon\rubrica.ico"

if not exist "%RUBRICA%" (
  echo Non trovo rubrica\index.html accanto a questo file.
  echo Lascia questo file nella cartella principale della rubrica, insieme alle cartelle rubrica, excel e icon.
  pause
  exit /b 1
)

rem Cerca Edge, poi Chrome.
set "BROWSER="
for %%P in (
  "%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe"
  "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe"
  "%ProgramFiles%\Google\Chrome\Application\chrome.exe"
  "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe"
  "%LocalAppData%\Google\Chrome\Application\chrome.exe"
) do (
  if not defined BROWSER if exist %%P set "BROWSER=%%~P"
)

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ErrorActionPreference='Stop';" ^
  "$html=(Resolve-Path -LiteralPath $env:RUBRICA).Path;" ^
  "$ico=(Resolve-Path -LiteralPath $env:ICONA).Path;" ^
  "$desk=[Environment]::GetFolderPath('Desktop');" ^
  "$s=(New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $desk 'Rubrica.lnk'));" ^
  "if($env:BROWSER){ $s.TargetPath=$env:BROWSER; $s.Arguments=([System.Uri]$html).AbsoluteUri } else { $s.TargetPath=$html };" ^
  "$s.IconLocation=$ico;" ^
  "$s.Description='Rubrica';" ^
  "$s.Save()"

if errorlevel 1 (
  echo.
  echo Non sono riuscito a creare il collegamento.
) else if defined BROWSER (
  echo.
  echo Fatto: sul desktop trovi "Rubrica". Si apre in una scheda del browser.
) else (
  echo.
  echo Collegamento creato, ma non ho trovato Edge o Chrome.
  echo Si aprira nel browser predefinito: per modificare i contatti servono Edge o Chrome.
)
echo.
pause
endlocal
