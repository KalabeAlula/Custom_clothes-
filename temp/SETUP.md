# Nodemailer Server Local Setup

Follow these instructions to set up and run the Nodemailer server locally for testing the email functionality.

## Prerequisites

- Node.js (v14 or higher)
- npm (Node Package Manager)

## Setup Steps

1. Clone this repository (if you haven't already)
2. Navigate to the server directory:
   ```
   cd server
   ```
3. Install dependencies:
   ```
   npm install
   ```
4. Create a `.env` file based on `.env.example`:

   ```
   cp .env.example .env
   ```

   > **Note**: The SMTP credentials in `.env` will only be used as fallback. The Flutter app will pass its own EmailConfig settings directly to the server.

5. Start the server:

   ```
   npm run dev
   ```

6. Verify the server is running by accessing:
   ```
   http://localhost:3000/health
   ```
   You should see a response like:
   ```json
   {
     "status": "up",
     "message": "Server is running"
   }
   ```

## How It Works

The NodemailerService in the Flutter app now sends the SMTP configuration directly to the Node.js server. This means:

1. The SMTP credentials from `EmailConfig` in Flutter are passed to the server with each request
2. The server uses these credentials to send the email
3. No need to duplicate SMTP settings in both your Flutter app and server

This approach keeps everything in sync and avoids having to update credentials in multiple places.

## Testing with Flutter

In your Flutter app:

1. Make sure your `EmailConfig` in `lib/config.dart` has the correct SMTP settings:

   ```dart
   class EmailConfig {
     static const String smtpHostname = 'smtp.gmail.com';
     static const int smtpPort = 587;
     static const String smtpUsername = 'your-email@gmail.com';
     static const String smtpPassword = 'your-app-password';
     static const String notificationEmail = 'your-email@gmail.com';
   }
   ```

2. Update the `NodemailerConfig` class in `lib/config.dart`:

   ```dart
   class NodemailerConfig {
     // For emulator testing
     static const String apiUrl = 'http://10.0.2.2:3000';

     // For physical device testing, use your computer's IP address:
     // static const String apiUrl = 'http://192.168.x.x:3000';

     static const String sendEmailEndpoint = '/send-email';
     static String get sendEmailUrl => '$apiUrl$sendEmailEndpoint';
   }
   ```

3. Run your Flutter app and navigate to the email test page at `/email-test` to test the functionality

## Troubleshooting

- **CORS Issues**: The server has CORS enabled by default. If you encounter CORS issues, check that your Flutter app is using the correct URL.
- **Connection Refused**: Ensure the server is running and that you're using the correct IP/port.
- **Email Not Sending**: Verify your SMTP credentials are correct.
- **Gmail Specific**: If using Gmail and getting authentication errors, make sure you're using an App Password, not your regular password.
