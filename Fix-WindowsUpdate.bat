@echo off
echo ============================================================
echo Fix Windows Update error "Your device is missing important
echo security echo and quality fixes" 
REM  Steps: 1) Elevate to Admin  2) DISM RestoreHealth
REM         3) SFC /scannow       4) Reboot (optional)
echo ============================================================
echo Author: Noah
echo Licence: MIT
echo ============================================================

echo [Step 1] Relaunch as Administrator if not already elevated ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator privileges...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo Running with Administrator rights.
echo.

REM --- Step 2: DISM component store repair (run FIRST) ---
echo [Step 2] Running DISM /Online /Cleanup-Image /RestoreHealth ...
echo This can take 10-30 minutes. Please do not close this window.
DISM.exe /Online /Cleanup-Image /RestoreHealth
set DISM_RC=%errorlevel%
echo.

if %DISM_RC% neq 0 (
    echo [WARNING] DISM finished with error code %DISM_RC%.
    echo Common fix codes: 87 = typo/options issue, 112 = not enough disk space,
    echo 0x800f081f = missing source files ^(may need a Windows ISO as repair source^).
) else (
    echo [OK] DISM completed successfully.
)
echo.

REM --- Step 3: System File Checker (only after DISM finishes) ---
echo [Step 3] Running SFC /scannow ...
sfc /scannow
set SFC_RC=%errorlevel%
echo.

if %SFC_RC% equ 0 (
    echo [OK] SFC did not find any integrity violations.
) else if %SFC_RC% equ 1 (
    echo [OK] SFC found and repaired corrupted files.
    echo Review details in: %windir%\Logs\CBS\CBS.log
) else (
    echo [WARNING] SFC finished with code %SFC_RC%. See CBS.log for details.
)

REM --- Step 4: Reboot to complete the repairs ---
echo.
set /p REBOOT="Reboot now to complete repairs? [Y/N]: "
if /i "%REBOOT%"=="Y" (
    echo Rebooting in 30 seconds... Run 'shutdown /a' to cancel.
    shutdown /r /t 30 /c "Windows Update repair completed. Rebooting."
) else (
    echo Remember to reboot manually to finish the repair.
)

echo.
echo Done. Press any key to close.
pause >nul
