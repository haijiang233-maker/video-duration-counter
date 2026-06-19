@echo off
chcp 65001 >nul
setlocal

set "SCRIPT=%~dp0Windows视频时长统计.ps1"

if "%~1"=="" (
  set "TARGET=%~dp0"
) else (
  set "TARGET=%~1"
)

if not exist "%SCRIPT%" (
  echo 找不到脚本主体：
  echo %SCRIPT%
  echo.
  echo 请把 Windows视频时长统计.bat 和 Windows视频时长统计.ps1 放在同一个文件夹里。
  echo.
  pause
  exit /b 1
)

where powershell >nul 2>nul
if errorlevel 1 (
  echo 这台电脑找不到 PowerShell，无法运行统计工具。
  echo.
  pause
  exit /b 1
)

powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%" -TargetDir "%TARGET%"
set "RESULT=%ERRORLEVEL%"

echo.
if not "%RESULT%"=="0" (
  echo 运行时出错，错误码：%RESULT%
  echo 把上面的报错截图发给我，我可以继续修。
  echo.
)

pause
exit /b %RESULT%
