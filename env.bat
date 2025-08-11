@echo off
REM Set ROOT_DIR to current directory
set "ROOT_DIR=%cd%"

REM Add tools to PATH
set "PATH=tools;%PATH%"

REM Find Vivado installation directory
for /f "delims=" %%i in ('where vivado') do set "VIVADO_EXE=%%i"
set "VIVADO_DIR=%VIVADO_EXE%\.."
for %%i in ("%VIVADO_DIR%") do set "VIVADO_DIR=%%~dpi"
set "VIVADO_DIR=%VIVADO_DIR:~0,-1%"  REM Remove trailing slash

REM Initialize git repository if not already there
if not exist ".git" (
    git init
    git add .
)

REM Copy glbl.v if not present
if not exist "sim\common\glbl.v" (
    mkdir "sim\common"
    copy "%VIVADO_DIR%\data\verilog\src\glbl.v" "sim\common\glbl.v"
)
