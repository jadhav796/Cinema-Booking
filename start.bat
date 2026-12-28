@echo off
cd /d "%~dp0"
taskkill /F /IM ShowService.exe >nul 2>&1
taskkill /F /IM BookingService.exe >nul 2>&1
set ASPNETCORE_ENVIRONMENT=Development
start "ShowService 5001" cmd /k dotnet run --project src/ShowService --no-launch-profile --urls http://localhost:5001
timeout /t 15
start "BookingService 5101" cmd /k dotnet run --project src/BookingService --no-launch-profile --urls http://localhost:5101
start "Website 4200" /d "%~dp0web" cmd /k npm start
timeout /t 20
start http://localhost:4200