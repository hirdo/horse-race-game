@echo off
rem Chay server (duoc goi an tu run-hidden.vbs). Log ghi de moi lan khoi dong de file khong phinh ra.
cd /d "%~dp0.."
node server.js > "%~dp0server.log" 2>&1
