""":"
@echo off
setlocal enabledelayedexpansion

:: =================================================
::                  Settings block
:: =================================================
set VPN_SERVER=server
set USERNAME=username
set PASSWORD=password
set SECRET="your_OTP_secret"

:: default path for cisco vpn
set VPNCLI="C:\Program Files (x86)\Cisco\Cisco AnyConnect Secure Mobility Client\vpncli.exe"
set VPNUI="C:\Program Files (x86)\Cisco\Cisco AnyConnect Secure Mobility Client\vpnui.exe"
set TEMP_FILE="%TEMP%\vpn_input.txt"
:: =================================================

echo Checking VPN status...

:: Checking connetion
%VPNCLI% stats | findstr /C:"state: Connected" >nul
if %errorlevel% equ 0 (
    echo Already connected to VPN.
    goto :START_UI
)

:: Get otp code
echo OTP getting...
for /f "tokens=*" %%i in ('python "%~f0" "%SECRET%"') do set "OTP=%%i"

if "%OTP%"=="" (
    echo [ERROR] Cant get OTP. Check settings.
    pause
    exit /b
)
echo [OK] OTP was got: %OTP%

:: temp command file for cisco cli
(
    echo connect %VPN_SERVER%
    #echo 0
    echo %USERNAME%
    echo %PASSWORD%
    #echo %OTP%
    #echo y
) > %TEMP_FILE%

:: Connceting to VPN
echo [..] Connceting to %VPN_SERVER%...
%VPNCLI% -s < %TEMP_FILE%

:: Cleaning
del %TEMP_FILE%

:START_UI
start "" %VPNUI%
exit /b
" """

# --- PYTHON CODE ---
import subprocess
import sys
import importlib

def ensure_pyotp():
    try:
        importlib.import_module('pyotp')
    except ImportError:
        # silent install for clean console input
        subprocess.check_call([sys.executable, "-m", "pip", "install", "pyotp", "--quiet"])

if __name__ == "__main__":
    if len(sys.argv) < 2:
        sys.exit(1)

    ensure_pyotp()
    import pyotp
    
    secret_arg = sys.argv[1].replace(" ", "")
    try:
        totp = pyotp.TOTP(secret_arg)
        print(totp.now())
    except Exception:
        sys.exit(1)