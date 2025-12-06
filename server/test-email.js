const axios = require('axios');

// Configuration
const SERVER_URL = 'http://localhost:3000';

// Color codes for console output
const colors = {
    reset: '\x1b[0m',
    green: '\x1b[32m',
    red: '\x1b[31m',
    yellow: '\x1b[33m',
    blue: '\x1b[34m',
    cyan: '\x1b[36m',
};

function log(message, color = colors.reset) {
    console.log(`${color}${message}${colors.reset}`);
}

// Test 1: Health Check
async function testHealthCheck() {
    log('\n=== Test 1: Health Check ===', colors.cyan);
    try {
        const response = await axios.get(`${SERVER_URL}/health`);
        log(`✓ Server is running`, colors.green);
        log(`Response: ${JSON.stringify(response.data, null, 2)}`);
        return true;
    } catch (error) {
        log(`✗ Health check failed: ${error.message}`, colors.red);
        return false;
    }
}

// Test 2: Send Contact Form Email
async function testContactFormEmail() {
    log('\n=== Test 2: Contact Form Email ===', colors.cyan);
    try {
        const response = await axios.post(`${SERVER_URL}/send-email`, {
            name: 'Test User',
            email: 'testuser@example.com',
            subject: 'Test Email from Automated Test',
            message: 'This is a test message sent from the automated test script. If you receive this, the email function is working correctly!'
        });

        log(`✓ Contact form email sent successfully`, colors.green);
        log(`Response: ${JSON.stringify(response.data, null, 2)}`);
        return true;
    } catch (error) {
        log(`✗ Contact form email failed: ${error.response?.data?.message || error.message}`, colors.red);
        if (error.response?.data) {
            log(`Error details: ${JSON.stringify(error.response.data, null, 2)}`, colors.yellow);
        }
        return false;
    }
}

// Test 3: Send Email with Missing Fields
async function testMissingFields() {
    log('\n=== Test 3: Missing Required Fields (Should Fail) ===', colors.cyan);
    try {
        const response = await axios.post(`${SERVER_URL}/send-email`, {
            name: 'Test User',
            email: 'testuser@example.com',
            // Missing subject and message
        });

        log(`✗ Test failed - should have rejected missing fields`, colors.red);
        return false;
    } catch (error) {
        if (error.response?.status === 400) {
            log(`✓ Correctly rejected missing fields`, colors.green);
            log(`Response: ${JSON.stringify(error.response.data, null, 2)}`);
            return true;
        }
        log(`✗ Unexpected error: ${error.message}`, colors.red);
        return false;
    }
}

// Test 4: Send Email with Invalid Email Format
async function testInvalidEmail() {
    log('\n=== Test 4: Invalid Email Format (Should Fail) ===', colors.cyan);
    try {
        const response = await axios.post(`${SERVER_URL}/send-email`, {
            name: 'Test User',
            email: 'invalid-email-format',
            subject: 'Test Subject',
            message: 'Test message'
        });

        log(`✗ Test failed - should have rejected invalid email`, colors.red);
        return false;
    } catch (error) {
        if (error.response?.status === 400) {
            log(`✓ Correctly rejected invalid email format`, colors.green);
            log(`Response: ${JSON.stringify(error.response.data, null, 2)}`);
            return true;
        }
        log(`✗ Unexpected error: ${error.message}`, colors.red);
        return false;
    }
}

// Test 5: Send Purchase Notification Email
async function testPurchaseNotification() {
    log('\n=== Test 5: Purchase Notification Email ===', colors.cyan);
    try {
        const response = await axios.post(`${SERVER_URL}/send-purchase-notification`, {
            customerInfo: {
                fullName: 'John Doe',
                email: 'john.doe@example.com',
                phone: '+1234567890',
                address: '123 Main Street',
                city: 'Test City',
                state: 'Test State',
                postalCode: '12345',
                country: 'Test Country',
                notes: 'Please deliver between 9 AM - 5 PM'
            },
            orderDetails: {
                orderId: `TEST-${Date.now()}`,
                orderDate: new Date().toISOString(),
                currency: 'ETB',
                subtotal: 1000.00,
                shippingCost: 50.00,
                tax: 0.00,
                totalAmount: 1050.00,
                shippingMethod: 'Standard Delivery',
                items: [
                    {
                        name: 'Custom T-Shirt',
                        quantity: 2,
                        size: 'L',
                        color: 'Blue',
                        unitPrice: 300.00,
                        totalPrice: 600.00
                    },
                    {
                        name: 'Custom Cap',
                        quantity: 1,
                        size: 'One Size',
                        color: 'Black',
                        unitPrice: 400.00,
                        totalPrice: 400.00
                    }
                ]
            },
            paymentInfo: {
                method: 'Chapa',
                transactionId: `TXN-TEST-${Date.now()}`,
                status: 'Completed',
                date: new Date().toISOString()
            },
            uploadedLogo: {
                fileName: 'test_logo.png',
                fileType: 'image/png',
                url: 'https://via.placeholder.com/300x200?text=Test+Logo'
            }
        });

        log(`✓ Purchase notification email sent successfully`, colors.green);
        log(`Response: ${JSON.stringify(response.data, null, 2)}`);
        return true;
    } catch (error) {
        log(`✗ Purchase notification email failed: ${error.response?.data?.message || error.message}`, colors.red);
        if (error.response?.data) {
            log(`Error details: ${JSON.stringify(error.response.data, null, 2)}`, colors.yellow);
        }
        return false;
    }
}

// Test 6: Rate Limiting Test
async function testRateLimiting() {
    log('\n=== Test 6: Rate Limiting (Multiple Rapid Requests) ===', colors.cyan);
    let successCount = 0;
    let rateLimitedCount = 0;

    for (let i = 1; i <= 3; i++) {
        try {
            const response = await axios.post(`${SERVER_URL}/send-email`, {
                name: `Test User ${i}`,
                email: 'testuser@example.com',
                subject: `Rate Limit Test ${i}`,
                message: `This is test message number ${i}`
            });

            successCount++;
            log(`  Request ${i}: ✓ Sent successfully`, colors.green);
        } catch (error) {
            if (error.response?.status === 429) {
                rateLimitedCount++;
                log(`  Request ${i}: ✓ Rate limited (expected)`, colors.yellow);
            } else {
                log(`  Request ${i}: ✗ Unexpected error: ${error.message}`, colors.red);
            }
        }

        // Small delay between requests
        await new Promise(resolve => setTimeout(resolve, 500));
    }

    log(`\nResults: ${successCount} successful, ${rateLimitedCount} rate limited`, colors.blue);
    return true;
}

// Main test runner
async function runAllTests() {
    log('╔════════════════════════════════════════════════════╗', colors.blue);
    log('║   Email Server Test Suite                         ║', colors.blue);
    log('╚════════════════════════════════════════════════════╝', colors.blue);

    const results = {
        passed: 0,
        failed: 0,
        total: 0
    };

    // Run tests
    const tests = [
        { name: 'Health Check', fn: testHealthCheck },
        { name: 'Contact Form Email', fn: testContactFormEmail },
        { name: 'Missing Fields Validation', fn: testMissingFields },
        { name: 'Invalid Email Validation', fn: testInvalidEmail },
        { name: 'Purchase Notification', fn: testPurchaseNotification },
        { name: 'Rate Limiting', fn: testRateLimiting }
    ];

    for (const test of tests) {
        results.total++;
        const passed = await test.fn();
        if (passed) {
            results.passed++;
        } else {
            results.failed++;
        }

        // Wait between tests to avoid rate limiting
        await new Promise(resolve => setTimeout(resolve, 2000));
    }

    // Summary
    log('\n╔════════════════════════════════════════════════════╗', colors.blue);
    log('║   Test Summary                                     ║', colors.blue);
    log('╚════════════════════════════════════════════════════╝', colors.blue);
    log(`Total Tests: ${results.total}`, colors.blue);
    log(`Passed: ${results.passed}`, colors.green);
    log(`Failed: ${results.failed}`, results.failed > 0 ? colors.red : colors.green);
    log(`Success Rate: ${((results.passed / results.total) * 100).toFixed(1)}%`, colors.cyan);

    if (results.failed === 0) {
        log('\n🎉 All tests passed!', colors.green);
    } else {
        log('\n⚠️  Some tests failed. Please review the output above.', colors.yellow);
    }
}

// Run tests
runAllTests().catch(error => {
    log(`\n✗ Test suite failed with error: ${error.message}`, colors.red);
    console.error(error);
    process.exit(1);
});
