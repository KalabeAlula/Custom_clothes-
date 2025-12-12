@echo off
echo Deploying Supabase Edge Functions...

echo.
echo Deploying Chapa webhook...
supabase functions deploy chapa-webhook

echo.
echo Deployment complete!
echo.
echo Webhook URL:
echo Chapa: https://your-project-id.supabase.co/functions/v1/chapa-webhook
echo.
echo Remember to update your Chapa webhook URL to point to this endpoint.
pause