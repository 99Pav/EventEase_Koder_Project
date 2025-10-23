@echo off
REM Run Flutter frontend (Windows desktop)
cd /d "%~dp0"
echo Running flutter pub get...
flutter pub get
echo Launching Flutter for Windows...
flutter run -d windows
pause
