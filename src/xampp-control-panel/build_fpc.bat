@echo off
setlocal
set FPC=C:\lazarus\fpc\3.2.2\bin\i386-win32\fpc.exe
set LAZ=C:\lazarus
if not exist "%~dp0lib\i386-win32" mkdir "%~dp0lib\i386-win32"

"%FPC%" -B -Mdelphi -Twin32 -WG -O2 -CX -XX -Xs ^
  -FU"%~dp0lib\i386-win32" ^
  -FE"%~dp0" ^
  -Fu"%LAZ%\lcl\units\i386-win32" ^
  -Fu"%LAZ%\lcl\units\i386-win32\win32" ^
  -Fu"%LAZ%\components\lazutils\lib\i386-win32" ^
  -Fu"%LAZ%\packager\units\i386-win32" ^
  -Fi"%LAZ%\lcl\include" ^
  "%~dp0xampp_control3.dpr"

if errorlevel 1 (
  echo Build failed!
  exit /b 1
)
echo Build succeeded: %~dp0xampp_control3.exe

for %%D in ("C:\xampp-school" "C:\xampp-school2") do (
  if exist "%%~D\" (
    copy /y "%~dp0xampp_control3.exe" "%%~D\xampp_control3.exe" >nul
    if errorlevel 1 (
      echo Warning: Failed to copy to %%~D\xampp_control3.exe ^(file may be in use^)
    ) else (
      echo Copied to %%~D\xampp_control3.exe
    )
    if exist "%~dp0locale\" (
      xcopy /e /i /y /q "%~dp0locale" "%%~D\locale" >nul
      if errorlevel 1 (
        echo Warning: Failed to copy locale to %%~D\locale
      ) else (
        echo Copied locale to %%~D\locale
      )
    )
  ) else (
    echo Warning: Directory not found: %%~D
  )
)
