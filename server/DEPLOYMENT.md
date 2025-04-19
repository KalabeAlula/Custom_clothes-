# Email Server Deployment Guide

This guide explains how to deploy the Nodemailer email server to a production environment.

## Features

1. **Contact Form Email Notifications** - Sends emails when users submit the contact form
2. **Purchase Notifications** - Sends detailed order emails when customers make purchases

## Deployment Options

### Option 1: Deploy to Render (Recommended for beginners)

1. **Create a Render account** at [render.com](https://render.com)

2. **Create a new Web Service**

   - Connect your GitHub repository
   - Select the repository with your code
   - Configure the service:
     - Name: `custom-ware-email-server`
     - Environment: `Node`
     - Build Command: `npm install`
     - Start Command: `node index.js`
     - Plan: Free (or paid if you need more resources)

3. **Add Environment Variables**

   - Add each of the variables from your `.env` file:
     - `SMTP_HOST`: Your SMTP server hostname (e.g., smtp.gmail.com)
     - `SMTP_PORT`: Your SMTP server port (e.g., 587)
     - `SMTP_SECURE`: Whether to use secure connection (e.g., false)
     - `SMTP_USER`: Your SMTP username/email
     - `SMTP_PASSWORD`: Your SMTP password or app password
     - `ADMIN_EMAIL`: Email to receive notifications
     - `PORT`: 10000 (Render will provide the actual port as `PORT`)

4. **Deploy the service**
   - Click "Create Web Service"
   - Wait for the deployment to complete

### Option 2: Deploy to Heroku

1. **Create a Heroku account** at [heroku.com](https://heroku.com)

2. **Install Heroku CLI** from [devcenter.heroku.com/articles/heroku-cli](https://devcenter.heroku.com/articles/heroku-cli)

3. **Login to Heroku**

   ```bash
   heroku login
   ```

4. **Navigate to your server directory**

   ```bash
   cd path/to/server
   ```

5. **Create a Heroku app**

   ```bash
   heroku create custom-ware-email
   ```

6. **Add a Procfile**
   Create a file named `Procfile` (no extension) with:

   ```
   web: node index.js
   ```

7. **Set environment variables**

   ```bash
   heroku config:set SMTP_HOST=smtp.gmail.com
   heroku config:set SMTP_PORT=587
   heroku config:set SMTP_SECURE=false
   heroku config:set SMTP_USER=your-email@gmail.com
   heroku config:set SMTP_PASSWORD=your-password
   heroku config:set ADMIN_EMAIL=admin@example.com
   ```

8. **Deploy the app**
   ```bash
   git subtree push --prefix server heroku main
   ```

### Option 3: Deploy to Railway

1. **Create a Railway account** at [railway.app](https://railway.app)

2. **Create a new project**

   - Click "New Project"
   - Choose "Deploy from GitHub repo"
   - Select your repository

3. **Configure the service**

   - Add environment variables from your `.env` file
   - Set the start command to `node index.js`

4. **Deploy the service**
   - Railway will automatically deploy your app

## Updating Your Flutter App Configuration

Once deployed, you need to update your Flutter app to use the deployed server:

1. **Update NodemailerConfig in lib/config.dart**:

   ```dart
   class NodemailerConfig {
     // Comment out local testing URLs
     // static const String apiUrl = 'http://10.0.2.2:3000';
     // static const String apiUrl = 'http://192.168.100.9:3000';

     // Use your deployed URL
     static const String apiUrl = 'https://your-deployed-url.com';

     // Keep the rest the same
     static const String sendEmailEndpoint = '/send-email';
     static String get sendEmailUrl => '$apiUrl$sendEmailEndpoint';
   }
   ```

2. **Build and deploy your Flutter app**

## Using the Purchase Notification Feature

The server includes a purchase notification endpoint that sends detailed order emails to you whenever a customer completes a purchase.

### Testing the Purchase Notification

Once your server is deployed, you can test the purchase notification feature:

1. Visit `https://your-deployed-url.com/test-purchase-notification` in your browser
2. This will send a test purchase notification email to your configured ADMIN_EMAIL

### Integrating Purchase Notifications in Your Flutter App

Use the `PurchaseNotificationService` from your Flutter app:

```dart
import 'package:custom_ware_clothes/services/purchase_notification_service.dart';

// When a purchase is completed:
await PurchaseNotificationService.sendPurchaseNotification(
  customerInfo: {
    'fullName': customer.fullName,
    'email': customer.email,
    'phone': customer.phone,
    'address': customer.address,
    'city': customer.city,
    'state': customer.state,
    'postalCode': customer.postalCode,
    'country': customer.country,
    'notes': customer.notes,
  },
  orderDetails: {
    'orderId': order.id,
    'orderDate': order.createdAt.toIso8601String(),
    'currency': 'ETB',
    'subtotal': order.subtotal,
    'shippingCost': order.shippingCost,
    'tax': order.tax,
    'totalAmount': order.totalAmount,
    'shippingMethod': order.shippingMethod,
    'items': order.items.map((item) => {
      'name': item.productName,
      'quantity': item.quantity,
      'size': item.size,
      'color': item.color,
      'unitPrice': item.unitPrice,
      'totalPrice': item.totalPrice,
    }).toList(),
  },
  paymentInfo: {
    'method': payment.method,
    'transactionId': payment.transactionId,
    'status': payment.status,
    'date': payment.createdAt.toIso8601String(),
  },
  uploadedLogo: logoFile != null ? {
    'fileName': logoFile.name,
    'fileType': logoFile.mimeType,
    'url': logoUrl,
  } : null,
);
```

## Production Email Services

For a production environment, consider using dedicated email services:

1. **SendGrid**

   - Sign up at [sendgrid.com](https://sendgrid.com)
   - Create API Key
   - Update your .env with:
     ```
     SMTP_HOST=smtp.sendgrid.net
     SMTP_PORT=587
     SMTP_USER=apikey
     SMTP_PASSWORD=your_sendgrid_api_key
     ```

2. **Mailgun**

   - Sign up at [mailgun.com](https://mailgun.com)
   - Get SMTP credentials
   - Update your .env file

3. **Amazon SES**
   - Set up in AWS console
   - Get SMTP credentials
   - Update your .env file

## Security Considerations

1. **CORS Configuration**

   - Update the CORS settings in index.js to only allow your app's domain:
     ```javascript
     app.use(
       cors({
         origin: "https://your-flutter-app-domain.com",
         methods: ["POST", "GET"],
       })
     );
     ```

2. **Rate Limiting**

   - Add rate limiting to prevent abuse:
     ```bash
     npm install express-rate-limit
     ```
   - Then add to your index.js:

     ```javascript
     const rateLimit = require("express-rate-limit");

     const limiter = rateLimit({
       windowMs: 15 * 60 * 1000, // 15 minutes
       max: 100, // Limit each IP to 100 requests per windowMs
     });

     app.use("/send-email", limiter);
     app.use("/send-purchase-notification", limiter);
     ```

3. **Secure Your API**
   - Consider adding API key authentication
   - Use HTTPS only (provided by your hosting platform)
   - Don't expose sensitive logs

## Monitoring and Maintenance

- Set up monitoring with your hosting provider
- Check logs regularly for issues
- Consider a service like Sentry or LogRocket for error tracking

## Troubleshooting

If emails are not sending:

1. Check server logs for specific errors
2. Verify SMTP credentials are correct
3. Check if your SMTP provider has restrictions or requires additional setup
4. Test your email service with a tool like [MailTrap](https://mailtrap.io)

For server connection issues:

1. Verify your server is running (visit the /health endpoint)
2. Check firewall rules on your hosting provider
3. Ensure your Flutter app is using the correct URL
