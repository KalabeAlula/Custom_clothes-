# Email Server for Custom Ware Clothes

This is the production-ready email server for the Custom Ware Clothes Flutter application.

## Features

- Email notifications for orders and purchases
- Contact form handling
- Security features including rate limiting and request sanitization
- CORS protection for production

## Prerequisites

- Node.js 16.x or higher
- npm or yarn
- SMTP server credentials

## Setup

1. Install dependencies:

   ```bash
   npm ci --only=production
   ```

2. Configure environment variables:

   - Create a `.env` file based on `.env.example`
   - Fill in your SMTP credentials
   - Adjust rate limiting parameters if needed

3. Start in production mode:

   ```bash
   ./start-production.sh
   ```

   Or manually:

   ```bash
   export NODE_ENV=production
   node index.js
   ```

## API Endpoints

- `POST /send-email` - For contact forms
- `POST /send-purchase-notification` - For order notifications
- `GET /health` - For server health checks

## Production Deployment

For detailed deployment instructions, see [DEPLOYMENT.md](DEPLOYMENT.md).

## Configuration Notes

- In production, the server uses stricter CORS and security settings
- Rate limiting is enabled to prevent abuse
- Detailed logs are disabled in production

## Flutter Integration

Make sure your Flutter app's `NodemailerConfig` in `lib/config.dart` points to your deployed server URL:

```dart
class NodemailerConfig {
  static const String apiUrl = 'https://your-production-server-url.com';
  static const String sendEmailEndpoint = '/email/send';
  static String get sendEmailUrl => '$apiUrl$sendEmailEndpoint';
}
```

## Security & Rate Limiting

This server includes several security measures to prevent abuse:

- **Global Rate Limiting**: Limits overall requests from the same IP address
- **Contact Form Rate Limiting**: Restricts how often someone can submit the contact form
- **Cooldown Period**: Enforces a waiting period between submissions
- **Input Sanitization**: Removes any HTML/script tags from user input
- **XSS Protection**: Prevents cross-site scripting attacks
- **HTTP Parameter Pollution Protection**: Guards against parameter pollution attacks
- **Security Headers**: Sets appropriate HTTP security headers
- **Input Validation**: Validates email format and field lengths

You can configure these settings in your `.env` file:

```
# Rate Limiting Configuration
GLOBAL_RATE_LIMIT_WINDOW_MS=900000  # 15 minutes in milliseconds
GLOBAL_RATE_LIMIT_MAX=100           # Max requests per IP in window
CONTACT_RATE_LIMIT_WINDOW_MS=3600000  # 1 hour in milliseconds
CONTACT_RATE_LIMIT_MAX=5            # Max contact form submissions per IP in window
CONTACT_COOLDOWN_MS=60000           # 1 minute cooldown between submissions
```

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
2. Server validates inputs, checks rate limits, and sanitizes the data
3. If limits are not exceeded, the server sends the email using the provided credentials
4. Contact form data is saved to your Supabase database separately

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

**Response Success:**

```json
{
  "success": true,
  "message": "Email sent successfully",
  "messageId": "message-id-from-smtp-server"
}
```

**Response Error (Rate Limited):**

```json
{
  "success": false,
  "message": "Too many contact form submissions from this IP, please try again after an hour"
}
```

**Response Error (Validation):**

```json
{
  "success": false,
  "message": "Invalid email format"
}
```

### GET /health

Health check endpoint.

**Response:**

```json
{
  "status": "up",
  "timestamp": "2023-07-01T12:00:00Z"
}
```
