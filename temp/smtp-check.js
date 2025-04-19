// SMTP Test Utility
// This script helps verify if your SMTP configuration works correctly
// Run with: node smtp-check.js

const nodemailer = require('nodemailer');
require('dotenv').config();

// Get config either from .env file or use the sample
const config = {
  host: process.env.SMTP_HOST || 'smtp.gmail.com',
  port: parseInt(process.env.SMTP_PORT || '587'),
  secure: process.env.SMTP_SECURE === 'true',
  auth: {
    user: process.env.SMTP_USER || 'your-email@gmail.com',
    pass: process.env.SMTP_PASSWORD || 'your-app-password',
  },
};

// If using sample credentials, exit early
if (config.auth.user === 'your-email@gmail.com') {
  console.error('Error: No SMTP credentials found.');
  console.log('Please set up your .env file with SMTP_USER and SMTP_PASSWORD values first.');
  console.log('See .env.example for reference.');
  process.exit(1);
}

async function testSmtp() {
  console.log('Testing SMTP connection with the following configuration:');
  console.log(`Host: ${config.host}`);
  console.log(`Port: ${config.port}`);
  console.log(`Secure: ${config.secure}`);
  console.log(`Username: ${config.auth.user}`);
  console.log(`Password: ${'*'.repeat(8)}`);
  
  try {
    console.log('\nCreating transporter...');
    const transporter = nodemailer.createTransport(config);
    
    console.log('Verifying connection...');
    const verification = await transporter.verify();
    
    console.log('\n✅ SUCCESS: SMTP connection verified! Your email configuration is working.');
    
    // Optionally send a test email
    if (process.argv.includes('--send-test')) {
      console.log('\nSending a test email...');
      const info = await transporter.sendMail({
        from: `"SMTP Test" <${config.auth.user}>`,
        to: process.env.ADMIN_EMAIL || config.auth.user,
        subject: "SMTP Test Email",
        text: "This is a test email to verify your SMTP configuration is working.",
        html: "<b>This is a test email to verify your SMTP configuration is working.</b>",
      });
      
      console.log(`✅ Test email sent: ${info.messageId}`);
    }
    
  } catch (error) {
    console.error('\n❌ ERROR: SMTP connection failed!');
    console.error(`Error message: ${error.message}`);
    
    // Common errors and solutions
    if (error.message.includes('Invalid login')) {
      console.log('\nPossible solutions:');
      console.log('1. Check that your email and password are correct');
      console.log('2. If using Gmail, make sure you\'re using an App Password, not your regular password');
      console.log('3. Verify that "Less secure app access" is enabled for your account (if applicable)');
    } else if (error.message.includes('Connection refused')) {
      console.log('\nPossible solutions:');
      console.log('1. Check if your host and port are correct');
      console.log('2. Make sure your network allows connections to this port');
    }
  }
}

testSmtp();

// Tips for fixing issues
console.log('\n--- Gmail-specific tips ---');
console.log('1. Enable 2-Step Verification: https://myaccount.google.com/security');
console.log('2. Create an App Password: https://myaccount.google.com/apppasswords');
console.log('3. Use the App Password instead of your regular Gmail password'); 