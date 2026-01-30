@echo off
setlocal EnableDelayedExpansion

:: ============================================================
:: DriverTool.bat — резервне копіювання та відновлення драйверів
:: Автор: Андрій
:: Призначення: простий інструмент для збереження драйверів
:: перед перевстановленням Windows та їх відновлення після.
:: ============================================================

:: 🔐 Перевірка прав адміністратора
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Запуск з правами адміністратора...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

:: 📁 Шляхи
set BACKUPDIR=%~dp0DriverBackup
set LOGFILE=%BACKUPDIR%\DriverTool.log

if not exist "%BACKUPDIR%" mkdir "%BACKUPDIR%"

:: 🕒 Запис дати й часу запуску
echo =============================== >> "%LOGFILE%"
echo [%DATE% %TIME%] Запуск DriverTool >> "%LOGFILE%"
echo =============================== >> "%LOGFILE%"

:: 📋 Меню
echo ===============================
echo   Driver Backup/Restore Tool
echo ===============================
echo 1. Зберегти драйвери
echo 2. Встановити драйвери
echo 3. Вихід
echo ===============================
set /p choice=Виберіть дію (1/2/3):

if "%choice%"=="1" (
    echo Експорт драйверів у %BACKUPDIR% ...
    echo [%DATE% %TIME%] Експорт драйверів >> "%LOGFILE%"
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "Start-Transcript -Path '%LOGFILE%' -Append; dism /online /export-driver /destination:'%BACKUPDIR%'; Stop-Transcript"
    echo ✅ Драйвери збережено у %BACKUPDIR%
    echo [%DATE% %TIME%] Експорт завершено >> "%LOGFILE%"

    :: Список драйверів у зрозумілому вигляді
    echo ------------------------------- >> "%LOGFILE%"
    echo Список драйверів у системі: >> "%LOGFILE%"
    pnputil /enum-drivers >> "%LOGFILE%"
    echo ------------------------------- >> "%LOGFILE%"

    pause
) else if "%choice%"=="2" (
    echo Встановлення драйверів з %BACKUPDIR% ...
    echo [%DATE% %TIME%] Встановлення драйверів >> "%LOGFILE%"
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "Start-Transcript -Path '%LOGFILE%' -Append; pnputil /add-driver '%BACKUPDIR%\*' /subdirs /install; Stop-Transcript"
    echo ✅ Драйвери встановлено
    echo [%DATE% %TIME%] Встановлення завершено >> "%LOGFILE%"
    pause
) else (
    echo Вихід...
    echo [%DATE% %TIME%] Вихід з програми >> "%LOGFILE%"
    pause
)

endlocal
