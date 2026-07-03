@echo off
echo ================================
echo  Jurnal Mengajar - Flutter Web
echo  Port tetap: localhost:3000
echo ================================
cd /d "%~dp0jurnal_mengajar"
flutter run -d chrome --web-port 3000
pause
