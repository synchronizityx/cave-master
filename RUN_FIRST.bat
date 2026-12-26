@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"
title Cave Master  -  RUN FIRST
color 0E

set "ROOT=%~dp0"
set "MANUAL=%ROOT%Cave_Master_Players_Manual.pdf"
set "PC_EXE="
set "MOBILE_EXE="
set "GODOT="
set "BUILDS_LATEST=%USERPROFILE%\Cave Master Builds\LATEST"

call :find_exes
call :find_godot

:menu
cls
echo.
echo   ============================================================
echo     CAVE MASTER   v0.5.315b  Bronze Age Sovereign Gauntlet II
echo     RUN FIRST  -  Windows PC players
echo   ============================================================
echo.
if defined PC_EXE (
  echo     PC build ........ FOUND
  echo       !PC_EXE!
) else (
  echo     PC build ........ not found yet
)
if defined MOBILE_EXE (
  echo     Mobile Tester ... FOUND
  echo       !MOBILE_EXE!
) else (
  echo     Mobile Tester ... not found yet
)
if defined GODOT (
  echo     Godot 4 ......... FOUND
  echo       !GODOT!
) else (
  echo     Godot 4 ......... not installed
)
echo.
echo     1  Play the PC build          ^(widescreen 16:9^)
echo     2  Play the Mobile Tester     ^(portrait phone window^)
echo     3  Run from source with Godot
echo     4  Build standalone .exe files
echo     5  Open the Players Manual
echo     6  Install Godot 4 with WinGet
echo     0  Quit
echo.
choice /c 1234560 /n /m "    Pick a number: "
if errorlevel 7 goto bye
if errorlevel 6 goto install_godot
if errorlevel 5 goto open_manual
if errorlevel 4 goto build_exes
if errorlevel 3 goto run_source
if errorlevel 2 goto play_mobile
if errorlevel 1 goto play_pc
goto bye

:play_pc
call :find_exes
if not defined PC_EXE (
  echo.
  echo     No PC .exe yet. Build it first, or run from Godot.
  echo     Use option 4 if Godot is installed, or option 6 if it is not.
  pause
  goto menu
)
echo.
echo     Launching the PC build...
start "" "!PC_EXE!"
goto menu

:play_mobile
call :find_exes
if not defined MOBILE_EXE (
  echo.
  echo     No Mobile Tester .exe yet. Build it first with option 4.
  pause
  goto menu
)
echo.
echo     Launching the Mobile Tester...
start "" "!MOBILE_EXE!"
goto menu

:run_source
call :find_godot
if not defined GODOT (
  echo.
  echo     Godot 4 is not on this PC.
  echo     Install it with this one line, then come back:
  echo.
  echo       winget install --id GodotEngine.GodotEngine -e --accept-package-agreements --accept-source-agreements
  echo.
  echo     Or pick option 6 and this menu will run that line for you.
  pause
  goto menu
)
echo.
echo     Opening Cave Master in Godot 4...
start "" "!GODOT!" --path "%ROOT%"
goto menu

:build_exes
call :find_godot
if not defined GODOT (
  echo.
  echo     Building from source needs Godot 4.
  echo     One-line install:
  echo.
  echo       winget install --id GodotEngine.GodotEngine -e --accept-package-agreements --accept-source-agreements
  echo.
  pause
  goto menu
)
if not exist "%ROOT%tools\export_windows_build.ps1" (
  echo.
  echo     Missing tools\export_windows_build.ps1
  pause
  goto menu
)
echo.
echo     Building the PC and Mobile Tester .exe files...
echo     This can take a few minutes. Leave this window open.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%ROOT%tools\export_windows_build.ps1" -GodotPath "!GODOT!"
if errorlevel 1 (
  echo.
  echo     The build did not finish. Read the messages above.
  pause
  goto menu
)
call :find_exes
echo.
echo     Build finished. Pick 1 or 2 to play.
pause
goto menu

:open_manual
if not exist "%MANUAL%" (
  echo.
  echo     Cave_Master_Players_Manual.pdf is missing from this folder.
  pause
  goto menu
)
echo.
echo     Opening the Players Manual...
start "" "%MANUAL%"
goto menu

:install_godot
echo.
echo     Installing Godot 4 with WinGet...
echo       winget install --id GodotEngine.GodotEngine -e --accept-package-agreements --accept-source-agreements
echo.
where winget >nul 2>&1
if errorlevel 1 (
  echo     WinGet is not on this PC. Install App Installer from the Microsoft Store,
  echo     then run the line above in a new Command Prompt.
  pause
  goto menu
)
winget install --id GodotEngine.GodotEngine -e --accept-package-agreements --accept-source-agreements
call :find_godot
if defined GODOT (
  echo.
  echo     Godot 4 is ready.
) else (
  echo.
  echo     WinGet finished, but Godot is not on PATH yet.
  echo     Close this window, open RUN_FIRST.bat again, and retry.
)
pause
goto menu

:bye
echo.
echo     The cave will wait.
timeout /t 1 >nul
exit /b 0

:find_exes
set "PC_EXE="
set "MOBILE_EXE="
call :pick_exe_in PC_EXE "%ROOT%" "Cave_Master*_PC.exe"
call :pick_exe_in MOBILE_EXE "%ROOT%" "Cave_Master*_MobileTester.exe"
if not defined PC_EXE call :pick_exe_in PC_EXE "%ROOT%" "CaveMaster*_PC.exe"
if not defined MOBILE_EXE call :pick_exe_in MOBILE_EXE "%ROOT%" "CaveMaster*_MobileTester.exe"
if not defined PC_EXE call :pick_exe_in PC_EXE "%ROOT%build" "Cave_Master*_PC.exe"
if not defined MOBILE_EXE call :pick_exe_in MOBILE_EXE "%ROOT%build" "Cave_Master*_MobileTester.exe"
if not defined PC_EXE call :pick_exe_in PC_EXE "%ROOT%build" "CaveMaster*_PC.exe"
if not defined MOBILE_EXE call :pick_exe_in MOBILE_EXE "%ROOT%build" "CaveMaster*_MobileTester.exe"
if not defined PC_EXE call :pick_exe_in PC_EXE "%BUILDS_LATEST%" "Cave_Master*_PC.exe"
if not defined MOBILE_EXE call :pick_exe_in MOBILE_EXE "%BUILDS_LATEST%" "Cave_Master*_MobileTester.exe"
if not defined PC_EXE call :pick_exe_in PC_EXE "%BUILDS_LATEST%" "CaveMaster*_PC.exe"
if not defined MOBILE_EXE call :pick_exe_in MOBILE_EXE "%BUILDS_LATEST%" "CaveMaster*_MobileTester.exe"
exit /b 0

:pick_exe_in
if defined %~1 exit /b 0
if not exist "%~2\" exit /b 0
for /f "delims=" %%F in ('dir /b /a-d "%~2\%~3" 2^>nul') do (
  if exist "%~2\%%F" (
    set "%~1=%~2\%%F"
    exit /b 0
  )
)
exit /b 0

:find_godot
set "GODOT="
for %%G in (godot.exe Godot_v4.8-stable_win64_console.exe Godot_v4.8-stable_win64.exe Godot_v4-stable_win64_console.exe Godot_v4-stable_win64.exe) do (
  for /f "delims=" %%P in ('where %%G 2^>nul') do (
    if not defined GODOT set "GODOT=%%P"
  )
)
if defined GODOT exit /b 0

set "WINGET_GODOT=%LOCALAPPDATA%\Microsoft\WinGet\Packages"
if exist "%WINGET_GODOT%\" (
  for /f "delims=" %%P in ('dir /s /b "%WINGET_GODOT%\Godot_v4*_win64_console.exe" 2^>nul') do (
    if not defined GODOT set "GODOT=%%P"
  )
  if not defined GODOT (
    for /f "delims=" %%P in ('dir /s /b "%WINGET_GODOT%\Godot_v4*_win64.exe" 2^>nul') do (
      if not defined GODOT set "GODOT=%%P"
    )
  )
)
if defined GODOT exit /b 0

for %%P in (
  "%ProgramFiles%\Godot\Godot_v4.8-stable_win64_console.exe"
  "%ProgramFiles%\Godot\Godot.exe"
  "%LOCALAPPDATA%\Programs\Godot\Godot.exe"
  "%USERPROFILE%\scoop\apps\godot\current\godot.exe"
) do (
  if not defined GODOT if exist "%%~P" set "GODOT=%%~P"
)
exit /b 0
