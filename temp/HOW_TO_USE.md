# How to Use Nodemailer Email System

This guide explains how to use the nodemailer system to send emails without relying on Supabase functions.

## Quick Start

1. Find your computer's IP address:

   - Windows: Open command prompt and type `ipconfig`
   - Mac/Linux: Open terminal and type `ifconfig`
   - Look for IPv4 address (usually starts with 192.168.x.x)

2. Update the `config.dart` file:

   - Open `lib/config.dart`
   - Find `NodemailerConfig` class
   - Change the IP address in `apiUrl` to your computer's IP address:
     ```dart
     static const String apiUrl = 'http://YOUR_IP_HERE:3000';
     ```

3. Start the email server:

   - Open command prompt in the `server` folder
   - Run `start-server.bat` (Windows) or `node index.js` (Mac/Linux)
   - You should see "Email server running on port 3000"

4. Test the connection:
   - In a web browser, go to `http://YOUR_IP_HERE:3000/health`
   - You should see `{"status":"up","timestamp":"..."}` if the server is running

## How It Works

1. The Flutter app saves contact messages to Supabase database
2. After saving to Supabase, the app sends the email via nodemailer
3. The nodemailer server handles the actual email sending via SMTP

## Troubleshooting

### Server Connection Issues

- Make sure your device and computer are on the same network
- Check if your firewall is blocking port 3000
- Verify the IP address in config.dart matches your computer's IP
- If using an emulator, use 10.0.2.2 instead of localhost

### Email Sending Issues

- Check the SMTP settings in server/.env and lib/config.dart match
- For Gmail, you may need to use an App Password if 2FA is enabled
- Check server console logs for detailed error messages

## For Production Deployment

When you're ready to deploy:

1. Deploy the Node.js server to a hosting service (Heroku, Railway, Render, etc.)
2. Update the `apiUrl` in `config.dart` to your deployed server URL:
   ```dart
   static const String apiUrl = 'https://your-deployed-server.herokuapp.com';
   ```
3. Update the .env file on your server with your production SMTP credentials
