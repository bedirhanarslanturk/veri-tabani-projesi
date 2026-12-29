@echo off
setlocal
cd /d "%~dp0backend"
title Otel - Prova ve Savunma
if exist "%ProgramFiles%\Java\jdk-27\bin\java.exe" set "JAVA_HOME=%ProgramFiles%\Java\jdk-27"
if defined JAVA_HOME if exist "%JAVA_HOME%\bin\java.exe" set "PATH=%JAVA_HOME%\bin;%PATH%"
if not exist "target\otel-yonetim-0.0.1-SNAPSHOT.jar" (
    echo Ilk derleme icin Maven kullaniliyor...
    call mvn.cmd -ntp -B package
    if errorlevel 1 goto sorun
)
echo Acilan pencerede once Prova secin ve yerel MySQL parolanizi girin.
echo Panel: http://localhost:8081/  Bu pencereyi acik tutun.
java -Dotel.panel=true -jar "target\otel-yonetim-0.0.1-SNAPSHOT.jar"
if errorlevel 1 goto sorun
exit /b 0
:sorun
echo Java 17+, MySQL 8 ve bos bir 8081 portu gerekiyor. Ayni panel aciksa onu kullanin.
pause
exit /b 1
