@echo off
:: Start the server in production mode
set NODE_ENV=production

:: Install production dependencies only
call npm ci --only=production

:: Start the server
node index.js 