@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

echo =========================================================================
echo  EcoSkeleton Ultra Pro - Windows-Installation
echo  Alleiniger Eigentuemer: Enrico Siebert (geb. 1978)
echo =========================================================================
echo.

set "SCRIPT_DIR=%~dp0"
set "FOUND=0"

for %%F in ("%SCRIPT_DIR%*EcoSkeleton*.ttc" "%SCRIPT_DIR%*EcoSkeleton*.ttf" "%SCRIPT_DIR%*EcoSkeleton*.otf") do (
    if exist "%%~fF" (
        set /a FOUND+=1
        echo Gefundene Schriftdatei: %%~nxF
    )
)

if "%FOUND%"=="0" (
    echo HINWEIS: In diesem Ordner wurde noch keine .ttc / .ttf Schriftdatei gefunden.
    echo Bitte legen Sie Ihre "EcoSkeletonUltra Pro" Schriftdatei (.ttc oder .ttf)
    echo direkt in diesen Ordner:
    echo   %SCRIPT_DIR%
    echo und starten Sie "install-windows.bat" danach erneut.
    echo.
    pause
    exit /b 1
)

echo.
echo Starte Installation der Schriftart unter Windows...

net session >nul 2>&1
if %errorlevel%==0 (
    echo Modus: Systemweite Installation fuer alle Windows-Benutzer...
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "$fontsFolder = (New-Object -ComObject Shell.Application).Namespace(0x14); " ^
      "Get-ChildItem -Path '%SCRIPT_DIR%' -Include '*EcoSkeleton*.ttc','*EcoSkeleton*.ttf','*EcoSkeleton*.otf' -File | ForEach-Object { " ^
      "  $dest = Join-Path $env:WINDIR ('Fonts\' + $_.Name); " ^
      "  if (-not (Test-Path $dest)) { $fontsFolder.CopyHere($_.FullName, 0x14) } " ^
      "}"
    echo.
    echo ERFOLG: EcoSkeleton Ultra Pro wurde systemweit installiert!
) else (
    echo Modus: Benutzer-Installation (ohne Administratorrechte)...
    powershell -NoProfile -ExecutionPolicy Bypass -Command ^
      "$userFonts = Join-Path $env:LOCALAPPDATA 'Microsoft\Windows\Fonts'; " ^
      "if (-not (Test-Path $userFonts)) { New-Item -ItemType Directory -Path $userFonts -Force | Out-Null }; " ^
      "$regPath = 'HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts'; " ^
      "Get-ChildItem -Path '%SCRIPT_DIR%' -Include '*EcoSkeleton*.ttc','*EcoSkeleton*.ttf','*EcoSkeleton*.otf' -File | ForEach-Object { " ^
      "  $dest = Join-Path $userFonts $_.Name; " ^
      "  Copy-Item -Path $_.FullName -Destination $dest -Force; " ^
      "  $type = if ($_.Extension -eq '.otf') { '(OpenType)' } else { '(TrueType)' }; " ^
      "  New-ItemProperty -Path $regPath -Name ($_.BaseName + ' ' + $type) -Value $dest -PropertyType String -Force | Out-Null " ^
      "}"
    echo.
    echo ERFOLG: EcoSkeleton Ultra Pro wurde fuer Ihren Windows-Benutzer installiert!
    echo (Tipp: Fuer alle PC-Benutzer Rechtsklick auf install-windows.bat -> Als Administrator ausfuehren.)
)

echo.
echo Optional: Starten Sie jetzt "setup-libreoffice-windows.bat", falls Sie
echo LibreOffice Writer nutzen und 82 %% Dunkelgrau (#2E2E2E) aktivieren moechten.
echo.
pause
