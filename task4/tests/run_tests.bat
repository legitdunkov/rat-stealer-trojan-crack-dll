@echo off
setlocal
cd /d "%~dp0.."

if "%~1"=="" (
    set "CHECKER=..\task2\program.exe"
) else (
    set "CHECKER=%~f1"
)

if not exist "%CHECKER%" (
    echo Task 2 checker is not found: %CHECKER%
    echo Use: tests\run_tests.bat path_to_task2_program.exe
    exit /b 1
)

g++ -std=c++17 -O2 -Wall -Wextra main.cpp -o program.exe
if errorlevel 1 exit /b 1

set "FAILED=0"

for %%C in (cauchi circl ffh) do (
    for %%N in (4 5 6 7 8) do call :test %%C %%N
)

call :test_involutory 4
call :test_involutory 8

del tests\current_matrix.txt >nul 2>nul

if "%FAILED%"=="1" (
    echo Some tests failed
    exit /b 1
)

echo All tests passed
exit /b 0

:test
powershell -NoProfile -Command "$t=Measure-Command { & '.\program.exe' '-construction=%1' '-n=%2' '-seed=2002' | Out-File -Encoding ascii 'tests\current_matrix.txt' }; Write-Host ('%1 n=%2: {0:F3} ms' -f $t.TotalMilliseconds)"
if errorlevel 1 (
    set "FAILED=1"
    exit /b
)

"%CHECKER%" tests\current_matrix.txt | findstr /C:"MDS: yes" >nul
if errorlevel 1 (
    echo MDS check failed
    set "FAILED=1"
) else (
    echo MDS: yes
)
exit /b

:test_involutory
powershell -NoProfile -Command "$t=Measure-Command { & '.\program.exe' '-construction=ffh' '-n=%1' '-seed=2002' '-involutory' | Out-File -Encoding ascii 'tests\current_matrix.txt' }; Write-Host ('ffh involutory n=%1: {0:F3} ms' -f $t.TotalMilliseconds)"
if errorlevel 1 (
    set "FAILED=1"
    exit /b
)

"%CHECKER%" tests\current_matrix.txt | findstr /C:"MDS: yes" >nul
if errorlevel 1 (
    echo MDS check failed
    set "FAILED=1"
) else (
    echo MDS: yes
)
exit /b
