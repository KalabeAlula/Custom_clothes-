# EmailJS Setup Instructions

This guide explains how to configure EmailJS as a fallback email service for Custom Ware Clothes application.

## Why EmailJS?

EmailJS allows you to send emails directly from client-side JavaScript without requiring your own backend server. It's used as a fallback when our primary Node.js email server is unavailable.

## EmailJS API Configuration

The app has been updated to correctly use the EmailJS API. The following changes were made:

- Fixed API endpoint configurations
- Improved health checks using multiple strategies
- Enhanced error handling and fallback mechanisms
- Added better logging for email delivery status

## Setup Steps (REQUIRED)

You're currently seeing errors because EmailJS hasn't been properly configured. Here's how to fix that:

1. **Create an EmailJS Account**

   - Go to [EmailJS.com](https://www.emailjs.com/) and sign up for a free account
   - The free tier allows 200 emails per month

2. **Create an Email Service**

   - In your EmailJS dashboard, go to "Email Services"
   - Click "Add New Service"
   - Choose your email provider (Gmail, Outlook, etc.)
   - Follow the authentication steps for your chosen provider
   - Note your **Service ID** after creation (looks like `service_abc123`)

3. **Create an Email Template**

   - Go to "Email Templates" in your dashboard
   - Click "Create New Template"
   - Design your template with the following variables:
     - `{{to_name}}` - Name of the recipient
     - `{{from_name}}` - Name of the sender
     - `{{from_email}}` - Email of the sender
     - `{{subject}}` - Email subject
     - `{{message}}` - The email content
     - `{{to_email}}` - Email address of the recipient
   - Note your **Template ID** after creation (looks like `template_xyz789`)

4. **Get Your Public Key**

   - Navigate to "Account" → "API Keys" in your EmailJS dashboard
   - Copy your **Public Key** (looks like `user_def456`)
   - This is different from your User ID or Private Key

5. **Configure Your App**
   - Open `lib/services/emailjs_service.dart`
   - Update the following constants with your own values:
   ```dart
   // Update these with your actual EmailJS credentials
   static const String serviceId = 'service_abc123';  // Your actual Service ID
   static const String templateId = 'template_xyz789'; // Your actual Template ID
   static const String userId = 'user_def456';  // Your actual Public Key
   ```

## Common Errors and Solutions

### "The Public Key is invalid"

This error occurs when the `userId` value in your code doesn't match your EmailJS Public Key.

**Solution:**

1. Go to [EmailJS Dashboard](https://dashboard.emailjs.com/admin/account)
2. Find your Public Key in the Account → API Keys section
3. Copy the Public Key (starts with "user\_")
4. Update the `userId` constant in `lib/services/emailjs_service.dart`

### "The Service ID is invalid"

This happens when your `serviceId` doesn't match any service in your EmailJS account.

**Solution:**

1. Go to [Services page](https://dashboard.emailjs.com/admin/services)
2. Check if you have any service created (create one if not)
3. Copy the Service ID (starts with "service\_")
4. Update the `serviceId` constant in your code

### "The Template ID is invalid"

This happens when your `templateId` doesn't match any template in your EmailJS account.

**Solution:**

1. Go to [Email Templates page](https://dashboard.emailjs.com/admin/templates)
2. Check if you have any template created (create one if not)
3. Copy the Template ID (starts with "template\_")
4. Update the `templateId` constant in your code

## Testing the Integration

1. **Basic Test**

   - After updating your credentials, run the app in development mode
   - Try sending a test email via the contact form
   - Check your inbox to verify delivery

2. **Fallback Test**
   - Ensure your Node.js server is not running
   - Try sending a notification or contact message
   - Verify that EmailJS successfully sends the email as a fallback

## Troubleshooting

- **Template Variables Missing**: Ensure your template includes all the required variables mentioned above
- **Rate Limiting**: The free tier has usage limits (200 emails/month), check your dashboard for current usage
- **Network Issues**: Ensure your device has internet connectivity

## Technical Details

The app now uses the correct EmailJS endpoints:

- Base URL: `https://api.emailjs.com/api/v1.0`
- Send endpoint: `/email/send`

Health checks have been improved to:

1. Try direct API connectivity check first
2. Fall back to main website check if API is unreachable
3. Provide detailed logging for troubleshooting

## Advanced Configuration

For production environments, consider:

- Upgrading to a paid EmailJS plan for higher limits
- Creating different templates for different types of notifications
- Adding tracking and analytics

## Support

For EmailJS-specific issues, refer to their [documentation](https://www.emailjs.com/docs/).
For app integration issues, check the error logs in your app console.
