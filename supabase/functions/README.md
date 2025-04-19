# Supabase Edge Functions for Custom Ware Clothes

This directory contains Edge Functions for the Custom Ware Clothes application.

## Available Functions

1. `send-contact-notification` - Sends email notifications when users submit contact forms

## Deployment Instructions

### Prerequisites

1. Install Supabase CLI: https://supabase.com/docs/guides/cli
2. Login to Supabase CLI: `supabase login`
3. Link your project: `supabase link --project-ref YOUR_PROJECT_ID`

### Setting Up Environment Variables

Before deploying, you need to set up SMTP environment variables:

```bash
# Set SMTP configuration variables
supabase secrets set SMTP_HOSTNAME="smtp.example.com"
supabase secrets set SMTP_PORT="587"
supabase secrets set SMTP_USERNAME="your-email@example.com"
supabase secrets set SMTP_PASSWORD="your-smtp-password"
supabase secrets set NOTIFICATION_EMAIL="notifications@example.com"
```

### Deploying Functions

To deploy a function:

```bash
cd supabase/functions
supabase functions deploy send-contact-notification
```

### Local Development

To run functions locally for testing:

```bash
cd supabase/functions
supabase functions serve --env-file .env.local
```

Create a `.env.local` file with the following variables:

```
SMTP_HOSTNAME=smtp.example.com
SMTP_PORT=587
SMTP_USERNAME=your-email@example.com
SMTP_PASSWORD=your-smtp-password
NOTIFICATION_EMAIL=notifications@example.com
```

## Testing

You can test functions locally using curl:

```bash
curl -i --location --request POST 'http://localhost:54321/functions/v1/send-contact-notification' \
  --header 'Authorization: Bearer YOUR_ANON_KEY' \
  --header 'Content-Type: application/json' \
  --data '{"name":"John Doe","email":"johndoe@example.com","subject":"Test Message","message":"This is a test message"}'
```

## Notes

- Make sure to never commit sensitive information like SMTP passwords to your repository
- For production use, consider using a dedicated email service like Mailgun, SendGrid, or Amazon SES
- Set appropriate CORS headers in production to restrict cross-origin requests
