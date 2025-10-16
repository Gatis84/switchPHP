:: ========================
:: ADDITIONAL INFO:
:: Save this bat in php folder
:: Install multiple PHP versions in C:\php\{version}. E.g. C:\php\7.4.33, C:\php\8.2, C:\php\8.4
:: Edit each version`s PHP.ini as needed and change line FROM ;extension_dir = "ext" TO extension_dir = "C:\php\on\ext"
:: Run this from .bat location as admin(for me Windows DEV mode didn`t helped) .\switchPHP.bat [version]
:: For VScode add this in user JSON settings(Ctrl + Shift + P): "php.validate.executablePath": "C:\\php\\on\\php.exe"
:: Also don`t forget to create C:\php\on in Windows environment variables PATH
:: ========================

@echo off
setlocal enabledelayedexpansion

:: ========================
:: Configuration
:: ========================
set "PHPS_PATH=C:\php"
set "PHP_PATH_ON=%PHPS_PATH%\on"
set "PHPSWITCHER_VERSION=2.1.0"
set "UPDATE_CURSOR_SETTINGS=false"

:: ========================
:: Header
:: ========================
echo Running PHP Switcher (Auto Junction/Symlink Edition)
echo by Gatis84
echo Version %PHPSWITCHER_VERSION%
echo --------------------------------------


:: ========================
:: Handle PowerShell / CMD argument quirks
:: ========================
if "%~1"=="" (
    if defined args set "PHP_ARG=%args%" else set "PHP_ARG=%1"
) else (
    set "PHP_ARG=%~1"
)

if "%PHP_ARG%"=="" (
    goto :show_help
)

set "PHP_VERSION=%PHP_ARG%"
set "PHP_PATH=%PHPS_PATH%\%PHP_VERSION%"

goto :main

:: ========================
:: Show help / versions
:: ========================
:show_help
echo Current active PHP version:
if exist "%PHP_PATH_ON%\php.exe" (
    "%PHP_PATH_ON%\php.exe" -v | findstr /i "PHP"
) else (
    echo (none)
)
echo.
echo Available versions:
dir /b /ad "%PHPS_PATH%" | findstr /v /i "on"
echo.
echo Usage: switchphp [php-version]
exit /b 1
:: ========================
:: Prevent recursive link creation
:: ========================
:: Main execution label
:main
if /i "%PHP_VERSION%"=="on" (
    echo ERROR: "on" is a reserved name, not a PHP version.
    exit /b 1
)

:: ========================
:: Check if target version exists
:: ========================
if not exist "%PHP_PATH%" (
    echo ERROR: PHP version "%PHP_VERSION%" not found in "%PHPS_PATH%".
    echo Available versions:
    dir /b /ad "%PHPS_PATH%" | findstr /v /i "on"
    exit /b 1
)

:: ========================
:: Remove existing junction or symlink at /on
:: ========================
if exist "%PHP_PATH_ON%" (
    fsutil reparsepoint query "%PHP_PATH_ON%" >nul 2>&1
    if %errorlevel%==0 (
        :: It's a junction/symlink – safe to remove
        rmdir "%PHP_PATH_ON%"
    ) else (
        echo ERROR: "%PHP_PATH_ON%" exists and is not a junction.
        echo Please delete it manually: rd /s /q "%PHP_PATH_ON%"
        exit /b 1
    )
)

:: ========================
:: Try creating symlink first, fallback to junction
:: ========================
set "LINK_CREATED=0"
mklink /D "%PHP_PATH_ON%" "%PHP_PATH%" >nul 2>&1
if exist "%PHP_PATH_ON%" (
    set "LINK_CREATED=1"
    set "LINK_TYPE=symlink"
) else (
    :: Fallback to junction
    mklink /J "%PHP_PATH_ON%" "%PHP_PATH%" >nul 2>&1
    if exist "%PHP_PATH_ON%" (
        set "LINK_CREATED=1"
        set "LINK_TYPE=junction"
    )
)

if "!LINK_CREATED!"=="0" (
    echo ERROR: Failed to create symlink or junction. Check folder permissions.
    pause
    exit /b 1
)

:: ========================
:: Confirm switch
:: ========================
echo Switched to PHP %PHP_VERSION%
echo !LINK_TYPE! created: "%PHP_PATH_ON%" -> "%PHP_PATH%"
echo.

:: ========================
:: Optional: Update Cursor IDE settings
:: ========================
if "%UPDATE_CURSOR_SETTINGS%"=="true" (
    set "CURSOR_SETTINGS=%APPDATA%\Cursor\User\settings.json"
    if exist "%CURSOR_SETTINGS%" (
        powershell -Command "(Get-Content '%CURSOR_SETTINGS%') -replace '\"php.validate.executablePath\":.+,', '\"php.validate.executablePath\": \"%PHP_PATH_ON%\\php.exe\",' | Set-Content '%CURSOR_SETTINGS%'"
        echo Cursor IDE settings updated.
        echo.
    )
)

:: ========================
:: Optional: Add %PHP_PATH_ON% to system PATH if missing
:: ========================
for /f "tokens=2* delims= " %%a in ('reg query "HKLM\SYSTEM\CurrentControlSet\Control\Session Manager\Environment" /v Path 2^>nul') do set "SYS_PATH=%%b"
echo !SYS_PATH! | find /i "%PHP_PATH_ON%" >nul
if errorlevel 1 (
    echo Adding "%PHP_PATH_ON%" to system PATH...
    setx PATH "!SYS_PATH!;%PHP_PATH_ON%" >nul
    echo PATH updated successfully.
    echo (You may need to reopen your terminal.)
)

:: ========================
:: Automatically show active PHP version
:: ========================
if exist "%PHP_PATH_ON%\php.exe" (
    echo Active PHP version:
    "%PHP_PATH_ON%\php.exe" -v
) else (
    echo WARNING: php.exe not found in "%PHP_PATH_ON%"
)

echo Done.
endlocal