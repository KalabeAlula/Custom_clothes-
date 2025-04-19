# Send Contact Notification Edge Function

This Edge Function handles sending email notifications when users submit the contact form on your website.

## Description

This function uses the Deno SMTP client to send emails through your configured SMTP server. It requires several environment variables to be properly set up in your Supabase project.

## Required Environment Variables

Before deploying, you must set the following environment variables in your Supabase project:

- `SMTP_HOSTNAME`: Your SMTP server hostname (e.g., smtp.gmail.com)
- `SMTP_PORT`: Your SMTP server port (typically 587 for TLS)
- `SMTP_USERNAME`: Your email address/username
- `SMTP_PASSWORD`: Your email password or app password (for Gmail with 2FA)
- `NOTIFICATION_EMAIL`: The email address to send notifications to/from

## How to Set Environment Variables

You can set these environment variables using the Supabase Dashboard:

1. Go to your Supabase project dashboard
2. Navigate to "Settings" > "API" or "Edge Functions" section
3. Find "Environment Variables" or "Secrets"
4. Add each of the variables listed above

Alternatively, if you have the Supabase CLI installed and configured, you can set them with:

```bash
supabase secrets set SMTP_HOSTNAME="smtp.gmail.com"
supabase secrets set SMTP_PORT="587"
supabase secrets set SMTP_USERNAME="your-email@gmail.com"
supabase secrets set SMTP_PASSWORD="your-app-password"
supabase secrets set NOTIFICATION_EMAIL="notifications@example.com"
```

## Deployment

Deploy the function using the Supabase CLI:

```bash
supabase functions deploy send-contact-notification
```

## Troubleshooting

If you encounter the error "bufio: caught error from `readSlice()` without `partial` property", check:

1. Your SMTP credentials are correct
2. If using Gmail:
   - Make sure 2FA is enabled
   - Generate an App Password (not your regular password)
   - Use the App Password in the SMTP_PASSWORD variable
3. Make sure your SMTP server allows the connection (check firewall settings)
4. Some SMTP providers might have rate limits or additional security restrictions

## Testing Locally

You can test this function locally:

```bash
# First create a .env.local file with your SMTP settings
supabase functions serve send-contact-notification --env-file .env.local
```

Then send a test request:

```bash
curl -i --location --request POST 'http://localhost:54321/functions/v1/send-contact-notification' \
  --header 'Authorization: Bearer YOUR_ANON_KEY' \
  --header 'Content-Type: application/json' \
  --data '{"name":"Test User","email":"test@example.com","subject":"Test Subject","message":"This is a test message"}'
```
