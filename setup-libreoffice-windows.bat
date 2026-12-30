@echo off
chcp 65001 >nul
setlocal

echo =========================================================================
echo  EcoSkeleton Ultra Pro - LibreOffice Graudruck-Sparmodus (Windows)
echo  Alleiniger Eigentuemer: Enrico Siebert (geb. 1978)
echo =========================================================================
echo.

set "SCRIPT_DIR=%~dp0"
set "TPL_SRC=%SCRIPT_DIR%EcoSkeleton_Sparvorlage.ott"

if not exist "%TPL_SRC%" (
    echo Fehler: "EcoSkeleton_Sparvorlage.ott" wurde im Ordner nicht gefunden.
    pause
    exit /b 1
)

tasklist /FI "IMAGENAME eq soffice.bin" 2>NUL | find /I /N "soffice.bin">NUL
if "%ERRORLEVEL%"=="0" (
    echo HINWEIS: Bitte schliessen Sie LibreOffice zuerst vollstaendig und starten
    echo Sie dieses Skript danach erneut.
    pause
    exit /b 1
)

set "LO_USER=%APPDATA%\LibreOffice\4\user"
set "TPL_DIR=%LO_USER%\template"

if not exist "%TPL_DIR%" mkdir "%TPL_DIR%"
copy /Y "%TPL_SRC%" "%TPL_DIR%\EcoSkeleton_Sparvorlage.ott" >nul

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$regFile = Join-Path $env:APPDATA 'LibreOffice\4\user\registrymodifications.xcu'; " ^
  "$tplPath = Join-Path $env:APPDATA 'LibreOffice\4\user\template\EcoSkeleton_Sparvorlage.ott'; " ^
  "$tplUri = ([System.Uri]$tplPath).AbsoluteUri; " ^
  "$fontName = 'EcoSkeleton Ultra Pro'; " ^
  "if (-not (Test-Path $regFile)) { " ^
  "  '<?xml version=\"1.0\" encoding=\"UTF-8\"?><oor:items xmlns:oor=\"http://openoffice.org/2001/registry\" xmlns:xs=\"http://www.w3.org/2001/XMLSchema\"></oor:items>' | Set-Content -Path $regFile -Encoding UTF8 " ^
  "}; " ^
  "[xml]$xml = Get-Content -Path $regFile -Encoding UTF8; " ^
  "$oor = 'http://openoffice.org/2001/registry'; " ^
  "$entries = @( " ^
  "  @('/org.openoffice.Office.Writer/DefaultFont', 'Standard', $fontName), " ^
  "  @('/org.openoffice.Office.Writer/DefaultFont', 'Heading', $fontName), " ^
  "  @('/org.openoffice.Office.Writer/DefaultFont', 'List', $fontName), " ^
  "  @('/org.openoffice.Office.Writer/DefaultFont', 'Caption', $fontName), " ^
  "  @('/org.openoffice.Office.Writer/DefaultFont', 'Index', $fontName), " ^
  "  @('/org.openoffice.Office.Writer/DefaultFont', 'StandardHeight', '370'), " ^
  "  @('/org.openoffice.Office.Writer/DefaultFont', 'HeadingHeight', '494'), " ^
  "  @('/org.openoffice.Setup/Office/Factories/org.openoffice.Setup:Factory[''com.sun.star.text.TextDocument'']', 'ooSetupFactoryTemplateFile', $tplUri) " ^
  "); " ^
  "foreach ($e in $entries) { " ^
  "  $item = $xml.SelectSingleNode(\"//*[local-name()='item' and @*[local-name()='path']='$($e[0])']/*[local-name()='prop' and @*[local-name()='name']='$($e[1])']\"); " ^
  "  if ($item -ne $null) { " ^
  "    $item.value = $e[2] " ^
  "  } else { " ^
  "    $newItem = $xml.CreateElement('item', $oor); " ^
  "    $newItem.SetAttribute('path', $oor, $e[0]); " ^
  "    $newProp = $xml.CreateElement('prop', $oor); " ^
  "    $newProp.SetAttribute('name', $oor, $e[1]); " ^
  "    $newProp.SetAttribute('op', $oor, 'fuse'); " ^
  "    $newVal = $xml.CreateElement('value', $oor); " ^
  "    $newVal.InnerText = $e[2]; " ^
  "    $newProp.AppendChild($newVal) | Out-Null; " ^
  "    $newItem.AppendChild($newProp) | Out-Null; " ^
  "    $xml.DocumentElement.AppendChild($newItem) | Out-Null " ^
  "  } " ^
  "}; " ^
  "$xml.Save($regFile)"

echo.
echo FERTIG! LibreOffice Writer wurde unter Windows auf EcoSkeleton Ultra Pro
echo (10,5 pt) und 82 %% Dunkelgrau (#2E2E2E) als Standardvorlage eingerichtet!
echo.
pause
