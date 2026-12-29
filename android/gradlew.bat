@echo off
setlocal
set "VERSION=8.9"
if "%GRADLE_USER_HOME%"=="" set "GRADLE_USER_HOME=%USERPROFILE%\.gradle"
set "BASE=%GRADLE_USER_HOME%\wrapper\dists\umusic-gradle-%VERSION%"
set "GRADLE_HOME=%BASE%\gradle-%VERSION%"
if exist "%GRADLE_HOME%\bin\gradle.bat" goto run
if not exist "%BASE%" mkdir "%BASE%"
set "ZIP=%BASE%\gradle-%VERSION%-all.zip"
if not exist "%ZIP%" powershell -NoProfile -ExecutionPolicy Bypass -Command "Invoke-WebRequest -Uri 'https://services.gradle.org/distributions/gradle-%VERSION%-all.zip' -OutFile '%ZIP%'"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Expand-Archive -Force '%ZIP%' '%BASE%'"
:run
call "%GRADLE_HOME%\bin\gradle.bat" %*
exit /b %ERRORLEVEL%
