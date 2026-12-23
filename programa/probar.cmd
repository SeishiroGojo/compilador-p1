@echo off
setlocal
cd /d "%~dp0"
call :caso test1 6 0 || exit /b 1
call :caso test_reservadas 26 0 || exit /b 1
call :caso test_literales 9 1 || exit /b 1
call :caso test_identificadores 8 1 || exit /b 1
call :caso test_errores 3 8 || exit /b 1
call :caso operadores 27 0 || exit /b 1
findstr /b "MAYOR_IGUAL" tokens.txt >nul || exit /b 1
call :caso navidad 58 0 || exit /b 1
findstr /b "PR_NAVIDAD" tokens.txt >nul || exit /b 1
call :caso errores_andres 7 3 || exit /b 1
findstr /c:"linea 1, columna 6: @" errores.txt >nul || exit /b 1
findstr /c:"linea 3, columna 16: #" errores.txt >nul || exit /b 1
findstr /c:"linea 5, columna 3:" errores.txt >nul || exit /b 1
findstr /b "PR_LOC" tokens.txt >nul || exit /b 1
findstr "ignorar" tokens.txt >nul && exit /b 1
call :caso clase 29 5 || exit /b 1
call :caso limites 21 7 || exit /b 1
echo 10 pruebas correctas
exit /b 0

:caso
echo %1
java -cp "out;lib/*" Main "pruebas/%1.txt" || exit /b 1
if exist pruebas\%1.tokens (
    fc.exe /L pruebas\%1.tokens tokens.txt >nul || exit /b 1
)
if exist pruebas\%1.errores (
    fc.exe /L pruebas\%1.errores errores.txt >nul || exit /b 1
)
set /a filas=%2+1
for /f %%N in ('find /v /c "" ^< tokens.txt') do if not %%N==%filas% exit /b 1
for /f %%N in ('find /v /c "" ^< errores.txt') do if not %%N==%3 exit /b 1
exit /b 0
