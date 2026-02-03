const express = require('express');
const bodyParser = require('body-parser');
const nodemailer = require('nodemailer');
const cors = require('cors');
const axios = require('axios');
require('dotenv').config();

// New imports for rate limiting and security
const rateLimit = require('express-rate-limit');
const helmet = require('helmet');
const xss = require('xss-clean');
const hpp = require('hpp');
const sanitizeHtml = require('sanitize-html');

const app = express();
const PORT = process.env.PORT || 3000;

// Security middleware
app.use(helmet()); // Set security HTTP headers
app.use(xss()); // Prevent XSS attacks
app.use(hpp()); // Prevent HTTP Parameter Pollution

// Define rate limiters
const globalLimiter = rateLimit({
  windowMs: parseInt(process.env.GLOBAL_RATE_LIMIT_WINDOW_MS) || 15 * 60 * 1000, // 15 minutes
  max: parseInt(process.env.GLOBAL_RATE_LIMIT_MAX) || 100, // Limit each IP to 100 requests per windowMs
  message: 'Too many requests from this IP, please try again after 15 minutes'
});

const contactFormLimiter = rateLimit({
  windowMs: parseInt(process.env.CONTACT_RATE_LIMIT_WINDOW_MS) || 60 * 60 * 1000, // 1 hour
  max: parseInt(process.env.CONTACT_RATE_LIMIT_MAX) || 5, // Limit each IP to 5 contact form submissions per hour
  message: 'Too many contact form submissions from this IP, please try again after an hour'
});

// Apply global rate limiting to all requests
app.use(globalLimiter);

// Middleware
// Production CORS configuration - allow Vercel deployments and local development
const allowedOrigins = [
  'https://customwear-three.vercel.app',     // Flutter frontend on Vercel
  'https://customwear.vercel.app',           // Alternative Vercel URL
  'https://custom-ware-clothes.vercel.app',  // Another possible Vercel URL
  'http://localhost:3000',                   // Local development
  'http://localhost:8080',                   // Local Flutter web
  'http://localhost:52448',                  // Flutter web dev server
  'http://localhost:5000',                   // Alternative dev port
  'http://127.0.0.1:52448',                  // Alternative localhost
  'http://127.0.0.1:5000'                    // Alternative localhost
];

app.use(cors({
  origin: function(origin, callback) {
    // Allow requests with no origin (like mobile apps, Postman, or server-to-server)
    if (!origin) return callback(null, true);
    
    // Allow any localhost origin for development
    if (origin.startsWith('http://localhost:') || origin.startsWith('http://127.0.0.1:')) {
      return callback(null, true);
    }
    
    // Allow any Vercel deployment (covers preview deployments too)
    if (origin.includes('.vercel.app') || origin.includes('.vercel.sh')) {
      return callback(null, true);
    }
    
    // Allow Netlify deployments
    if (origin.includes('.netlify.app') || origin.includes('.netlify.com')) {
      return callback(null, true);
    }
    
    if (allowedOrigins.indexOf(origin) === -1) {
      console.log('CORS blocked origin:', origin);
      const msg = 'The CORS policy for this site does not allow access from the specified Origin.';
      return callback(new Error(msg), false);
    }
    return callback(null, true);
  },
  methods: ['GET', 'POST', 'OPTIONS', 'PUT', 'DELETE'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With', 'Accept'],
  credentials: true
}));

// Handle preflight OPTIONS requests explicitly
app.options('*', cors());

app.use(bodyParser.json({ limit: '1mb' }));

// Production logging - minimal in production to avoid log spam
app.use((req, res, next) => {
  // Only log errors and important events in production
  if (process.env.NODE_ENV === 'production') {
    // Only log errors (will be logged in error handlers)
    next();
    return;
  }
  
  // More detailed logging in development
  console.log(`${new Date().toISOString()} - ${req.method} ${req.path} - IP: ${req.headers['x-forwarded-for'] || req.socket.remoteAddress}`);
  next();
});

// Store last submission time per IP for additional rate limiting
const lastSubmissionTimes = new Map();

// Helper function to sanitize input
function sanitizeInput(input) {
  if (typeof input !== 'string') return '';
  // Basic sanitization using sanitize-html
  return sanitizeHtml(input, {
    allowedTags: [], // No HTML tags allowed
    allowedAttributes: {}, // No attributes allowed
    disallowedTagsMode: 'recursiveEscape' // Escape any tags
  });
}

// Email sending endpoint - Apply contact form rate limiter
app.post('/send-email', contactFormLimiter, async (req, res) => {
  try {
    const clientIp = req.headers['x-forwarded-for'] || req.socket.remoteAddress;
    
    // Check if this IP has submitted recently (custom time-based throttling)
    const lastSubmission = lastSubmissionTimes.get(clientIp);
    const now = Date.now();
    const cooldownMs = parseInt(process.env.CONTACT_COOLDOWN_MS) || 60000; // 1 minute cooldown
    
    if (lastSubmission && (now - lastSubmission < cooldownMs)) {
      return res.status(429).json({
        success: false,
        message: `Please wait ${Math.ceil(cooldownMs/1000)} seconds before sending another message`
      });
    }
    
    // Update last submission time
    lastSubmissionTimes.set(clientIp, now);
    
    // Clean old entries from the Map every hour
    if (lastSubmissionTimes.size > 1000) { // Prevent memory leaks
      const oneHourAgo = now - 3600000;
      for (const [ip, time] of lastSubmissionTimes.entries()) {
        if (time < oneHourAgo) {
          lastSubmissionTimes.delete(ip);
        }
      }
    }
    
    console.log('Received email request from IP:', clientIp);
    
    // Sanitize inputs
    const name = sanitizeInput(req.body.name);
    const email = sanitizeInput(req.body.email);
    const subject = sanitizeInput(req.body.subject);
    const message = sanitizeInput(req.body.message);
    const toEmail = req.body.toEmail ? sanitizeInput(req.body.toEmail) : null;
    const fromName = req.body.fromName ? sanitizeInput(req.body.fromName) : null;
    
    // Validate email format
    const emailRegex = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    if (!emailRegex.test(email)) {
      return res.status(400).json({
        success: false,
        message: 'Invalid email format'
      });
    }
    
    if (!name || !email || !subject || !message) {
      console.log('Missing required fields in request');
      return res.status(400).json({ 
        success: false, 
        message: 'Missing required fields' 
      });
    }
    
    // Maximum length validation to prevent abuse
    if (name.length > 100 || email.length > 100 || subject.length > 200 || message.length > 3000) {
      return res.status(400).json({
        success: false,
        message: 'One or more fields exceed maximum allowed length'
      });
    }

    // Use SMTP config from request if provided, otherwise fall back to env variables
    const transportConfig = req.body.smtpConfig || {
      host: process.env.SMTP_HOST || 'smtp.gmail.com',
      port: parseInt(process.env.SMTP_PORT || '587'),
      secure: process.env.SMTP_SECURE === 'true',
      auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASSWORD,
      },
    };

    console.log('Using SMTP config:', {
      host: transportConfig.host,
      port: transportConfig.port,
      secure: transportConfig.secure,
      // Don't log auth credentials
      auth: transportConfig.auth ? { user: transportConfig.auth.user, pass: '***' } : null
    });

    // Create transporter with provided or fallback config
    const transporter = nodemailer.createTransport(transportConfig);

    // Verify transporter configuration before sending
    try {
      await transporter.verify();
      console.log('SMTP connection verified successfully');
    } catch (error) {
      console.error('SMTP verification failed:', error.message);
      return res.status(500).json({ 
        success: false, 
        message: 'SMTP server connection failed', 
        error: error.message 
      });
    }

    // Configure email options
    const mailOptions = {
      from: `"${fromName || 'Custom Ware Clothes'}" <${transportConfig.auth.user}>`,
      to: toEmail || process.env.ADMIN_EMAIL,
      subject: `Contact Form: ${subject}`,
      html: `
        <html>
        <head>
          <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 600px; margin: 0 auto; padding: 20px; }
            .header { background-color: #e91e63; color: white; padding: 20px; border-radius: 5px 5px 0 0; }
            .content { background-color: #f9f9f9; padding: 20px; border: 1px solid #ddd; border-radius: 0 0 5px 5px; }
            .message-box { background-color: white; padding: 15px; border-left: 4px solid #e91e63; margin: 15px 0; white-space: pre-wrap; word-wrap: break-word; }
            .footer { text-align: center; margin-top: 20px; font-size: 12px; color: #999; }
          </style>
        </head>
        <body>
          <div class="container">
            <div class="header">
              <h2 style="margin: 0;">New Contact Form Submission</h2>
            </div>
            <div class="content">
              <p><strong>From:</strong> ${name}</p>
              <p><strong>Email:</strong> <a href="mailto:${email}">${email}</a></p>
              <p><strong>Subject:</strong> ${subject}</p>
              <p><strong>Message:</strong></p>
              <div class="message-box">${message}</div>
              <div class="footer">
                <p>This email was sent from the Custom Ware Clothes contact form.</p>
                <p><small>Sent from IP: ${clientIp}</small></p>
              </div>
            </div>
          </div>
        </body>
        </html>
      `,
      replyTo: email,
    };
    
    console.log('Sending email to:', mailOptions.to);
    
    // Send email
    const info = await transporter.sendMail(mailOptions);
    console.log('Email sent successfully:', info.messageId);
    
    res.status(200).json({ 
      success: true, 
      message: 'Email sent successfully',
      messageId: info.messageId
    });
  } catch (error) {
    console.error('Error sending email:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Failed to send email',
      error: error.message
    });
  }
});

// Purchase notification endpoint
app.post('/send-purchase-notification', async (req, res) => {
  try {
    console.log('Received purchase notification request');
    
    const { 
      customerInfo, 
      orderDetails, 
      paymentInfo, 
      uploadedLogo,
      adminEmail
    } = req.body;
    
    if (!customerInfo || !orderDetails || !paymentInfo) {
      console.log('Missing required purchase information');
      return res.status(400).json({ 
        success: false, 
        message: 'Missing required purchase information' 
      });
    }

    // Use SMTP config from env variables
    const transportConfig = {
      host: process.env.SMTP_HOST || 'smtp.gmail.com',
      port: parseInt(process.env.SMTP_PORT || '587'),
      secure: process.env.SMTP_SECURE === 'true',
      auth: {
        user: process.env.SMTP_USER,
        pass: process.env.SMTP_PASSWORD,
      },
    };

    console.log('Using SMTP config for purchase notification');

    // Create transporter
    const transporter = nodemailer.createTransport(transportConfig);

    // Verify transporter configuration
    try {
      await transporter.verify();
      console.log('SMTP connection verified for purchase notification');
    } catch (error) {
      console.error('SMTP verification failed:', error.message);
      return res.status(500).json({ 
        success: false, 
        message: 'SMTP server connection failed', 
        error: error.message 
      });
    }

    // Generate order details HTML
    const orderItemsHtml = orderDetails.items.map(item => `
      <tr>
        <td style="padding: 8px; border: 1px solid #ddd;">${item.name}</td>
        <td style="padding: 8px; border: 1px solid #ddd;">${item.quantity}</td>
        <td style="padding: 8px; border: 1px solid #ddd;">${item.size || 'N/A'}</td>
        <td style="padding: 8px; border: 1px solid #ddd;">${item.color || 'N/A'}</td>
        <td style="padding: 8px; border: 1px solid #ddd;">${item.unitPrice}</td>
        <td style="padding: 8px; border: 1px solid #ddd;">${item.totalPrice}</td>
      </tr>
    `).join('');

    // Format logo info if available
    let logoHtml = '<p>No logo was uploaded for this order.</p>';
    if (uploadedLogo && uploadedLogo.url) {
      logoHtml = `
        <h3>Uploaded Logo</h3>
        <p><strong>File name:</strong> ${uploadedLogo.fileName || 'N/A'}</p>
        <p><strong>File type:</strong> ${uploadedLogo.fileType || 'N/A'}</p>
        <p><strong>Logo URL:</strong> <a href="${uploadedLogo.url}">${uploadedLogo.url}</a></p>
        <p><img src="${uploadedLogo.url}" alt="Customer Logo" style="max-width: 300px; max-height: 200px; border: 1px solid #ddd; padding: 5px;"></p>
      `;
    }

    // Configure email options
    const mailOptions = {
      from: `"Custom Ware Clothes Orders" <${transportConfig.auth.user}>`,
      to: adminEmail || process.env.ADMIN_EMAIL,
      subject: `New Order #${orderDetails.orderId} - ${customerInfo.fullName}`,
      html: `
        <html>
        <head>
          <style>
            body { font-family: Arial, sans-serif; line-height: 1.6; color: #333; }
            .container { max-width: 800px; margin: 0 auto; padding: 20px; }
            h1 { color: #e91e63; border-bottom: 2px solid #f8bbd0; padding-bottom: 10px; }
            h2 { color: #333; margin-top: 20px; border-bottom: 1px solid #eee; padding-bottom: 5px; }
            table { border-collapse: collapse; width: 100%; margin: 15px 0; }
            th { background-color: #f8bbd0; color: #333; font-weight: bold; text-align: left; padding: 10px; border: 1px solid #ddd; }
            td { padding: 8px; border: 1px solid #ddd; }
            .total-row { font-weight: bold; background-color: #f9f9f9; }
            .section { margin-bottom: 25px; background: #fff; padding: 15px; border: 1px solid #eee; border-radius: 5px; }
          </style>
        </head>
        <body>
          <div class="container">
            <h1>New Order Notification</h1>
            
            <div class="section">
              <h2>Order Information</h2>
              <p><strong>Order ID:</strong> ${orderDetails.orderId}</p>
              <p><strong>Order Date:</strong> ${orderDetails.orderDate}</p>
              <p><strong>Total Amount:</strong> ${orderDetails.currency} ${orderDetails.totalAmount}</p>
              <p><strong>Shipping Method:</strong> ${orderDetails.shippingMethod || 'N/A'}</p>
            </div>
            
            <div class="section">
              <h2>Customer Information</h2>
              <p><strong>Full Name:</strong> ${customerInfo.fullName}</p>
              <p><strong>Email:</strong> ${customerInfo.email}</p>
              <p><strong>Phone:</strong> ${customerInfo.phone || 'N/A'}</p>
              <p><strong>Address:</strong> ${customerInfo.address}</p>
              <p><strong>City:</strong> ${customerInfo.city}</p>
              <p><strong>State/Province:</strong> ${customerInfo.state || 'N/A'}</p>
              <p><strong>Postal Code:</strong> ${customerInfo.postalCode}</p>
              <p><strong>Country:</strong> ${customerInfo.country}</p>
              <p><strong>Additional Notes:</strong> ${customerInfo.notes || 'None'}</p>
            </div>
            
            <div class="section">
              <h2>Order Details</h2>
              <table>
                <thead>
                  <tr>
                    <th>Product</th>
                    <th>Quantity</th>
                    <th>Size</th>
                    <th>Color</th>
                    <th>Unit Price</th>
                    <th>Total</th>
                  </tr>
                </thead>
                <tbody>
                  ${orderItemsHtml}
                  <tr class="total-row">
                    <td colspan="5" style="text-align: right; font-weight: bold;">Subtotal:</td>
                    <td>${orderDetails.currency} ${orderDetails.subtotal}</td>
                  </tr>
                  <tr>
                    <td colspan="5" style="text-align: right;">Shipping:</td>
                    <td>${orderDetails.currency} ${orderDetails.shippingCost}</td>
                  </tr>
                  <tr>
                    <td colspan="5" style="text-align: right;">Tax:</td>
                    <td>${orderDetails.currency} ${orderDetails.tax}</td>
                  </tr>
                  <tr class="total-row">
                    <td colspan="5" style="text-align: right; font-weight: bold;">Total:</td>
                    <td>${orderDetails.currency} ${orderDetails.totalAmount}</td>
                  </tr>
                </tbody>
              </table>
            </div>
            
            <div class="section">
              <h2>Logo Information</h2>
              ${logoHtml}
            </div>
            
            <div class="section">
              <h2>Payment Information</h2>
              <p><strong>Payment Method:</strong> ${paymentInfo.method}</p>
              <p><strong>Transaction ID:</strong> ${paymentInfo.transactionId}</p>
              <p><strong>Payment Status:</strong> ${paymentInfo.status}</p>
              <p><strong>Payment Date:</strong> ${paymentInfo.date}</p>
            </div>
            
            <p style="font-size: 12px; color: #999; text-align: center; margin-top: 30px;">
              This is an automated notification from Custom Ware Clothes. Please do not reply to this email.
            </p>
          </div>
        </body>
        </html>
      `,
    };
    
    console.log('Sending purchase notification email to:', mailOptions.to);
    
    // Send email
    const info = await transporter.sendMail(mailOptions);
    console.log('Purchase notification email sent successfully:', info.messageId);
    
    res.status(200).json({ 
      success: true, 
      message: 'Purchase notification email sent successfully',
      messageId: info.messageId
    });
  } catch (error) {
    console.error('Error sending purchase notification email:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Failed to send purchase notification email',
      error: error.message
    });
  }
});

// Test endpoint for purchase notification (only for demonstration/debugging)
app.get('/test-purchase-notification', async (req, res) => {
  try {
    console.log('Received test purchase notification request');
    
    // Generate sample data
    const customerInfo = {
      fullName: 'Test Customer',
      email: 'test@example.com',
      phone: '+1234567890',
      address: '123 Test Street',
      city: 'Test City',
      state: 'Test State',
      postalCode: '12345',
      country: 'Test Country',
      notes: 'This is a test order.',
    };
    
    const orderDetails = {
      orderId: `ORD-TEST-${Date.now()}`,
      orderDate: new Date().toISOString(),
      currency: 'ETB',
      subtotal: 1200.00,
      shippingCost: 50.00,
      tax: 0.00,
      totalAmount: 1250.00,
      shippingMethod: 'Standard Delivery',
      items: [
        {
          name: 'Custom T-Shirt',
          quantity: 2,
          size: 'L',
          color: 'Blue',
          unitPrice: 300.00,
          totalPrice: 600.00,
        },
        {
          name: 'Custom Cap',
          quantity: 1,
          size: 'One Size',
          color: 'Black',
          unitPrice: 200.00,
          totalPrice: 200.00,
        },
        {
          name: 'Custom Hoodie',
          quantity: 1,
          size: 'XL',
          color: 'Gray',
          unitPrice: 400.00,
          totalPrice: 400.00,
        },
      ],
    };
    
    const paymentInfo = {
      method: 'Chapa',
      transactionId: `TXN-TEST-${Date.now()}`,
      status: 'Completed',
      date: new Date().toISOString(),
    };
    
    const uploadedLogo = {
      fileName: 'test_logo.png',
      fileType: 'image/png',
      url: 'https://via.placeholder.com/300x200?text=Test+Logo',
    };
    
    // Create a test request object for the purchase notification endpoint
    const testReq = {
      body: {
        customerInfo,
        orderDetails,
        paymentInfo,
        uploadedLogo,
        adminEmail: process.env.ADMIN_EMAIL,
      }
    };
    
    // Create a fake response object to capture the result
    const testRes = {
      status: (code) => ({
        json: (data) => {
          res.status(code).json({
            test: 'Purchase notification test',
            result: data,
          });
        }
      })
    };
    
    // Call the purchase notification endpoint handler directly
    await app._router.stack
      .find(layer => layer.route && layer.route.path === '/send-purchase-notification')
      .handle(testReq, testRes);
      
  } catch (error) {
    console.error('Error in test purchase notification:', error);
    res.status(500).json({ 
      success: false, 
      message: 'Test purchase notification failed',
      error: error.message
    });
  }
});

// Chapa payment proxy endpoints
app.post('/chapa/initialize', async (req, res) => {
  try {
    console.log('Received Chapa payment initialization request');
    
    const {
      amount,
      currency = 'ETB',
      email,
      first_name,
      last_name,
      tx_ref,
      callback_url,
      title,
      description,
      secret_key
    } = req.body;
    
    // Validate required fields
    if (!amount || !email || !first_name || !last_name || !tx_ref || !secret_key) {
      return res.status(400).json({
        success: false,
        message: 'Missing required fields: amount, email, first_name, last_name, tx_ref, secret_key'
      });
    }
    
    // Prepare request body for Chapa API
    const chapaRequestBody = {
      amount,
      currency,
      email,
      first_name,
      last_name,
      tx_ref,
      callback_url: callback_url || 'https://custom-ware-clothes.netlify.app/payment-callback'
    };
    
    // Add optional fields
    if (title) chapaRequestBody.title = title;
    if (description) chapaRequestBody.description = description;
    
    console.log('Forwarding request to Chapa API:', JSON.stringify(chapaRequestBody, null, 2));
    
    // Make request to Chapa API using axios
    const chapaResponse = await axios.post('https://api.chapa.co/v1/transaction/initialize', chapaRequestBody, {
      headers: {
        'Authorization': `Bearer ${secret_key}`,
        'Content-Type': 'application/json'
      }
    });
    
    console.log('Chapa API response status:', chapaResponse.status);
    console.log('Chapa API response:', JSON.stringify(chapaResponse.data, null, 2));
    
    res.status(200).json({
      success: true,
      data: chapaResponse.data.data,
      message: 'Payment initialized successfully'
    });
    
  } catch (error) {
    console.error('Error in Chapa payment initialization:', error);
    
    if (error.response) {
      // Chapa API returned an error response
      console.log('Chapa API error response:', error.response.data);
      res.status(error.response.status).json({
        success: false,
        message: error.response.data.message || 'Failed to initialize payment',
        error: error.response.data
      });
    } else {
      // Network or other error
      res.status(500).json({
        success: false,
        message: 'Internal server error during payment initialization',
        error: error.message
      });
    }
  }
});

app.get('/chapa/verify/:tx_ref', async (req, res) => {
  try {
    const { tx_ref } = req.params;
    const { secret_key } = req.query;
    
    console.log('Received Chapa payment verification request for tx_ref:', tx_ref);
    
    if (!tx_ref || !secret_key) {
      return res.status(400).json({
        success: false,
        message: 'Missing required parameters: tx_ref and secret_key'
      });
    }
    
    // Make request to Chapa API using axios
    const chapaResponse = await axios.get(`https://api.chapa.co/v1/transaction/verify/${tx_ref}`, {
      headers: {
        'Authorization': `Bearer ${secret_key}`,
        'Content-Type': 'application/json'
      }
    });
    
    console.log('Chapa verification response status:', chapaResponse.status);
    console.log('Chapa verification response:', JSON.stringify(chapaResponse.data, null, 2));
    
    res.status(200).json({
      success: true,
      data: chapaResponse.data.data,
      message: 'Payment verified successfully'
    });
    
  } catch (error) {
    console.error('Error in Chapa payment verification:', error);
    
    if (error.response) {
      // Chapa API returned an error response
      console.log('Chapa API error response:', error.response.data);
      res.status(error.response.status).json({
        success: false,
        message: error.response.data.message || 'Failed to verify payment',
        error: error.response.data
      });
    } else {
      // Network or other error
      res.status(500).json({
        success: false,
        message: 'Internal server error during payment verification',
        error: error.message
      });
    }
  }
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({ 
    status: 'up',
    timestamp: new Date().toISOString(),
    environment: process.env.NODE_ENV || 'development',
    smtpConfigured: !!(process.env.SMTP_USER && process.env.SMTP_PASSWORD),
    adminEmailConfigured: !!process.env.ADMIN_EMAIL
  });
});

// Diagnostic endpoint to check configuration
app.get('/api/status', (req, res) => {
  const origin = req.headers.origin || 'no-origin';
  res.status(200).json({
    status: 'connected',
    timestamp: new Date().toISOString(),
    requestOrigin: origin,
    corsAllowed: true,
    serverVersion: '1.0.0',
    endpoints: {
      health: '/health',
      sendEmail: '/send-email',
      chapaInitialize: '/chapa/initialize',
      chapaVerify: '/chapa/verify/:tx_ref',
      purchaseNotification: '/send-purchase-notification'
    }
  });
});

// Root path for when people access the base URL
app.get('/', (req, res) => {
  res.status(200).send('Custom Ware Clothes Email Server is running. Use /health to check server status.');
});

// Error handling for unmatched routes
app.use((req, res) => {
  res.status(404).json({ success: false, message: 'Route not found' });
});

// Global error handler
app.use((err, req, res, next) => {
  console.error(`${new Date().toISOString()} - ERROR: ${err.message}`);
  
  // Don't expose error details in production
  if (process.env.NODE_ENV === 'production') {
    return res.status(500).json({ success: false, message: 'Internal server error' });
  }
  
  res.status(500).json({ 
    success: false, 
    message: err.message,
    stack: process.env.NODE_ENV === 'production' ? undefined : err.stack
  });
});

// Start server
const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`Email server running on port ${PORT}`);
  console.log(`Health check: http://localhost:${PORT}/health`);
});

// Handle graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM signal received: closing HTTP server');
  server.close(() => {
    console.log('HTTP server closed');
  });
}); 