# Custom Ware Clothes Email Server

A Node.js server that uses Nodemailer to send emails for the Custom Ware Clothes Flutter application.

## Setup

1. Clone the repository
2. Navigate to the server directory: `cd server`
3. Install dependencies: `npm install`
4. Create a `.env` file based on `.env.example`: `cp .env.example .env`
5. Start the server: `npm start`

## Testing SMTP Configuration

Before running the server, you can test if your SMTP settings are correct:

```bash
node smtp-check.js
```

To send a test email:

```bash
node smtp-check.js --send-test
```

This will verify if your email provider accepts the credentials and can send emails.

## Troubleshooting Server Connection

If your Flutter app can't connect to the server:

1. **Using an Android emulator?** Make sure the server is running and use:

   ```dart
   static const String apiUrl = 'http://10.0.2.2:3000';
   ```

2. **Using a physical device?** Use your computer's actual IP address:

   ```dart
   static const String apiUrl = 'http://192.168.x.x:3000';  // Replace with your IP
   ```

   You can find your IP address by running:

   - Windows: `ipconfig` in Command Prompt
   - Mac/Linux: `ifconfig` or `ip addr` in Terminal

3. **Check that your server is running** with `npm start` and test it in the browser at http://localhost:3000/health

## How It Works

The server receives SMTP configuration directly from the Flutter app with each request, so you don't need to maintain email settings in multiple places. The flow is:

1. Flutter app sends contact form data with SMTP credentials to this server
2. Server uses the provided credentials to send the email
3. Contact form data is saved to your Supabase database separately

## Deployment

For production, deploy this server to a hosting platform:

- Vercel: `vercel`
- Heroku: `git push heroku main`
- Railway: Connect GitHub repository
- Digital Ocean: Deploy via App Platform

Update the `NodemailerConfig.apiUrl` in your Flutter app to point to your deployed server URL.

## API Reference

### POST /send-email

Sends an email using Nodemailer.

**Request Body:**

```json
{
  "name": "John Doe",
  "email": "john@example.com",
  "subject": "Contact Form Submission",
  "message": "Hello, I'm interested in your products.",
  "toEmail": "recipient@example.com",
  "fromName": "Custom Ware Clothes",
  "smtpConfig": {
    "host": "smtp.gmail.com",
    "port": 587,
    "secure": false,
    "auth": {
      "user": "your-email@gmail.com",
      "pass": "your-app-password"
    }
  }
}
```

**Response:**

```json
{
  "success": true,
  "message": "Email sent successfully"
}
```

### GET /health

Health check endpoint.

**Response:**

```json
{
  "status": "up"
}
```
