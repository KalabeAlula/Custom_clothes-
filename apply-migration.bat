@echo off
echo Applying Supabase migration...
echo.
echo Make sure you have Supabase CLI installed and are logged in.
echo.
supabase db push
echo.
echo Migration applied successfully!
pause
