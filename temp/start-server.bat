@echo off
echo Starting Custom Ware Clothes Email Server...
echo.
echo Make sure you have updated the config.dart file with your computer's IP address!
echo Your local IP address is:
ipconfig | findstr /i "IPv4"
echo.
echo Press Ctrl+C to stop the server when done.
echo.
node index.js 