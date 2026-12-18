@echo off
rem exe_check: can compiled executables run on this PC?
rem usage: check.bat [path\to\other.exe]
setlocal EnableExtensions

set "HERE=%~dp0"
set "EXE=%~1"
if "%EXE%"=="" set "EXE=%HERE%hello.exe"
set "OUT=%TEMP%\exe_check_out.txt"
set "OKN=0"
set "NGN=0"

rem --- log file: script folder if writable, otherwise %TEMP%
set "LOG=%HERE%result.txt"
(type nul >"%LOG%") 2>nul
if errorlevel 1 set "LOG=%TEMP%\exe_check_result.txt"
(type nul >"%LOG%") 2>nul

call :log "=== exe_check ==="
call :log "date    : %DATE% %TIME%"
call :log "computer: %COMPUTERNAME%"
call :log "user    : %USERNAME%"
call :log "script  : %HERE%"
call :log "target  : %EXE%"
for /f "delims=" %%v in ('ver') do call :log "os      : %%v"
call :log ""

if not exist "%EXE%" (
  call :log "[ERROR] target exe not found: %EXE%"
  goto :end
)

call :log "--- 1. run the exe in each folder ---"
call :runexe "script folder (in place)" "%EXE%"
call :runcopy "TEMP"      "%TEMP%"
call :runcopy "Desktop"   "%USERPROFILE%\Desktop"
call :runcopy "Documents" "%USERPROFILE%\Documents"
call :runcopy "Downloads" "%USERPROFILE%\Downloads"
call :runcopy "AppData"   "%APPDATA%"
call :runcopy "Public"    "%PUBLIC%"
call :log ""

call :log "--- 2. compilers and runtimes on PATH ---"
for %%T in (gcc cc clang cl tcc python py node powershell) do call :tool %%T
call :log ""

call :log "--- 3. execution policy hints ---"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\SrpV2" >nul 2>&1
if not errorlevel 1 (call :log "[INFO] AppLocker policy keys exist") else call :log "[none ] AppLocker policy keys"
reg query "HKLM\SOFTWARE\Policies\Microsoft\Windows\Safer\CodeIdentifiers" >nul 2>&1
if not errorlevel 1 (call :log "[INFO] Software Restriction Policy keys exist") else call :log "[none ] Software Restriction Policy keys"
sc query AppIDSvc 2>nul | findstr /i "RUNNING" >nul
if not errorlevel 1 (call :log "[INFO] AppIDSvc (needed by AppLocker) is running") else call :log "[none ] AppIDSvc running"
call :log ""

:end
call :log "=== summary: OK=%OKN%  NG=%NGN% ==="
call :log "log saved to: %LOG%"
del /f /q "%OUT%" >nul 2>&1
echo.
pause
endlocal
exit /b 0

rem ---------------------------------------------------------------
:log
echo(%~1
>>"%LOG%" echo(%~1
exit /b 0

:tool
where %1 >nul 2>&1
if errorlevel 1 (call :log "[none ] %1") else call :log "[FOUND] %1"
exit /b 0

:runcopy
rem %1 = label, %2 = folder
set "DEST=%~2\exe_check_tmp.exe"
if not exist "%~2\" (
  call :log "[SKIP] %~1: folder not found"
  exit /b 0
)
copy /y "%EXE%" "%DEST%" >nul 2>&1
if errorlevel 1 (
  call :log "[NG]   %~1: cannot copy the exe here (write denied?)"
  set /a NGN+=1
  exit /b 0
)
rem give antivirus a moment to remove the file
ping -n 2 127.0.0.1 >nul
if not exist "%DEST%" (
  call :log "[NG]   %~1: file disappeared after copy (antivirus?)"
  set /a NGN+=1
  exit /b 0
)
call :runexe "%~1" "%DEST%"
del /f /q "%DEST%" >nul 2>&1
exit /b 0

:runexe
rem %1 = label, %2 = exe path
"%~2" >"%OUT%" 2>&1
set "RC=%errorlevel%"
findstr /c:"HELLO_OK" "%OUT%" >nul 2>&1
if errorlevel 1 goto :runexe_ng
call :log "[OK]   %~1"
set /a OKN+=1
exit /b 0
:runexe_ng
call :log "[NG]   %~1: no HELLO_OK in output, exit code %RC%"
for /f "usebackq delims=" %%l in ("%OUT%") do call :log "         out: %%l"
set /a NGN+=1
exit /b 0
