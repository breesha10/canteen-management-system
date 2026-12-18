@echo off
cd /d "%~dp0"
echo Keep Spring Boot running on 8080. Open http://127.0.0.1:5173/ in your browser.
java -m jdk.httpserver -b 127.0.0.1 -p 5173 -d "%CD%\dist"
pause
