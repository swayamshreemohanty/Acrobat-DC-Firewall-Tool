@echo off
setlocal enabledelayedexpansion

:: ################################################################
:: ##              🔥 Acrobat DC Blocker 🔥                      #
:: ################################################################
:: #                                                              #
:: # Modified to strictly Block/Unblock Adobe Acrobat DC          #
:: #                                                              #
:: ################################################################

:: Define paths specifically for Adobe Acrobat DC (64-bit and 32-bit locations)
set "target_paths=C:\Program Files\Adobe\Acrobat DC;C:\Program Files (x86)\Adobe\Acrobat DC"
:: Define a unique suffix for rules created by this tool
set "rule_suffix=AcrobatDC-Block"

:: Check if script is run as administrator
:check_admin
    net session >nul 2>&1
    if %errorlevel% neq 0 (
        echo.
        echo This script must be run as Administrator.
        echo Attempting to re-launch with elevated privileges...
        echo.
        powershell -Command "Start-Process '%~f0' -Verb RunAs"
        exit /b
    )

:: If admin, proceed with script
echo Running with Administrator privileges...
goto menu

:: Main menu
:menu
cls
echo ========================================================
echo        Adobe Acrobat DC Firewall Tool
echo ========================================================
echo.
echo 1: BLOCK Internet Access for Acrobat DC
echo 2: UNBLOCK Internet Access (Delete Rules)
echo 3: Exit
echo.

set /p "choice=Enter your choice (1-3): "

if "%choice%"=="1" goto block_acrobat
if "%choice%"=="2" goto unblock_acrobat
if "%choice%"=="3" goto end

echo Invalid choice, try again.
pause
goto menu

:: #######################################################
:: BLOCKING LOGIC
:: #######################################################
:block_acrobat
cls
echo Searching for Acrobat DC executables to block...
echo Paths: %target_paths%
echo.

set "rule_count=0"
set "any_valid_path=false"

:: Loop through the defined paths
for %%P in ("%target_paths:;=" "%") do (
    set "current_path=%%~P"
    
    if exist "!current_path!" (
        set "any_valid_path=true"
        echo [FOUND] Path exists: "!current_path!"
        
        pushd "!current_path!"
        :: Recursive search for .exe files
        for /R %%F in (*.exe) do (
            call :add_firewall_rule "%%F"
        )
        popd
    ) else (
        echo [SKIP] Path not found: "!current_path!"
    )
)

if "!any_valid_path!"=="false" (
    echo.
    echo [ERROR] No Acrobat DC installation directories found.
    echo Please verify you have Adobe Acrobat DC installed.
) 

echo.
echo ========================================================
echo Blocking Completed. Total rules added: %rule_count%
echo ========================================================
pause
goto menu

:: Helper function to add rules
:add_firewall_rule
set "exe_path=%~1"
set "exe_name=%~n1"
set "rule_name=%exe_name%-%rule_suffix%"

:: Check if rule exists to avoid duplicates
netsh advfirewall firewall show rule name="%rule_name%" >nul 2>&1
if %errorlevel%==0 (
    echo [SKIP] Rule already exists for: %exe_name%
) else (
    echo [BLOCK] Blocking: %exe_name%
    netsh advfirewall firewall add rule name="%rule_name%" dir=out program="%exe_path%" action=block >nul
    netsh advfirewall firewall add rule name="%rule_name%" dir=in program="%exe_path%" action=block >nul
    set /a rule_count+=1
)
goto :eof

:: #######################################################
:: UNBLOCKING LOGIC
:: #######################################################
:unblock_acrobat
cls
echo ========================================================
echo Removing Acrobat DC Firewall Rules...
echo ========================================================

:: Use PowerShell to find rules ending in our specific suffix and delete them
powershell -Command "Get-NetFirewallRule | Where-Object { $_.DisplayName -like '*-%rule_suffix%' } | Remove-NetFirewallRule"

echo.
echo [SUCCESS] Acrobat DC rules have been removed.
echo Internet access for Adobe Acrobat DC is restored.
echo.
pause
goto menu

:end
endlocal
exit /b
