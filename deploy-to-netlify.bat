@echo off
echo ======================================================
echo      CUSTOM WARE CLOTHES - NETLIFY DEPLOY SCRIPT
echo ======================================================
echo.

echo 1. Building Flutter web app with CSP...
call flutter clean
call flutter build web --release --csp

echo.
echo 2. Adding configuration files...

:: Create environment.js file
echo // Make sure environment variables are accessible > build\web\environment.js
echo window.addEventListener('flutterInAppWebViewPlatformReady', function(event) { >> build\web\environment.js
echo   // Trigger a custom event to notify Flutter that environment vars are ready >> build\web\environment.js
echo   window.dispatchEvent(new CustomEvent('environmentVarsReady', { >> build\web\environment.js
echo     detail: { >> build\web\environment.js
echo       supabaseUrl: window.SUPABASE_URL, >> build\web\environment.js
echo       supabaseAnonKey: window.SUPABASE_ANON_KEY, >> build\web\environment.js
echo       chapaSecretKey: window.CHAPA_SECRET_KEY, >> build\web\environment.js
echo       chapaCallbackUrl: window.CHAPA_CALLBACK_URL, >> build\web\environment.js
echo       chapaCurrency: window.CHAPA_CURRENCY >> build\web\environment.js
echo     } >> build\web\environment.js
echo   })); >> build\web\environment.js
echo }); >> build\web\environment.js

:: Create _env file
echo SUPABASE_URL=https://ugalvkgvvczccdgvxbgp.supabase.co > build\web\_env
echo SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4 >> build\web\_env
echo CHAPA_SECRET_KEY=CHASECK_TEST-eliEWDDUNUEQ0ChwEl6zfzcyscMhlc7S >> build\web\_env
echo CHAPA_CALLBACK_URL=https://customized-wearable-clothes.netlify.app/payment/callback >> build\web\_env
echo CHAPA_CURRENCY=ETB >> build\web\_env

:: Update index.html
echo ^<!-- Environment variables for Supabase and Chapa --^> > build\web\environment-script.html
echo ^<script^> >> build\web\environment-script.html
echo   window.SUPABASE_URL = "https://ugalvkgvvczccdgvxbgp.supabase.co"; >> build\web\environment-script.html
echo   window.SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4"; >> build\web\environment-script.html
echo   >> build\web\environment-script.html
echo   // Chapa payment gateway configuration >> build\web\environment-script.html
echo   window.CHAPA_SECRET_KEY = "CHASECK_TEST-eliEWDDUNUEQ0ChwEl6zfzcyscMhlc7S"; >> build\web\environment-script.html
echo   window.CHAPA_CALLBACK_URL = "https://customized-wearable-clothes.netlify.app/payment/callback"; >> build\web\environment-script.html
echo   window.CHAPA_CURRENCY = "ETB"; >> build\web\environment-script.html
echo ^</script^> >> build\web\environment-script.html
echo ^<script src="environment.js" defer^>^</script^> >> build\web\environment-script.html

:: Insert this content before "</head>" in index.html
powershell -Command "(Get-Content build\web\index.html) -replace '</head>', (Get-Content build\web\environment-script.html -Raw)+'</head>' | Set-Content build\web\index.html"

:: Clean up
del build\web\environment-script.html

echo.
echo 3. Deploying to Netlify...
call netlify deploy --dir=build/web --prod

echo.
echo ======================================================
echo Deployment complete! Your website is now live at:
echo https://customized-wearable-clothes.netlify.app
echo ====================================================== 