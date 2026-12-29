@echo off
setlocal
pushd "%~dp0" || exit /b 1
where flutter >nul 2>&1
if errorlevel 1 (
  echo Flutter introuvable. Verifiez l'installation et le PATH.
  goto :failed
)
call flutter pub get
if errorlevel 1 goto :failed
call flutter test
if errorlevel 1 goto :failed
if not exist ".env" copy /-Y ".env.example" ".env" >nul
if not exist ".env" goto :failed
findstr /R /C:"^FIREBASE_WEB_API_KEY=[A-Za-z0-9_-]" ".env" >nul
if errorlevel 1 (
  echo Renseignez FIREBASE_WEB_API_KEY dans .env sans guillemets.
  echo Enregistrez le fichier puis relancez Lancer-Chrome.cmd.
  start "" notepad.exe "%CD%\.env"
  goto :failed
)
call flutter run -d chrome --dart-define-from-file=.env
if errorlevel 1 goto :failed
popd
exit /b 0
:failed
popd
pause
exit /b 1
