const axios = require('axios');

const SERVER_URL = 'http://localhost:3000';

async function testContactEmail() {
    console.log('\n📧 Testing Contact Form Email...\n');

    try {
        const response = await axios.post(`${SERVER_URL}/send-email`, {
            name: 'Test User',
            email: 'testuser@example.com',
            subject: 'Test Email - Manual Test',
            message: 'This is a test message to verify the email sending functionality is working correctly.'
        });

        console.log('✅ SUCCESS: Email sent!');
        console.log('Response:', JSON.stringify(response.data, null, 2));
        console.log('\n📬 Check your inbox at:', process.env.ADMIN_EMAIL || 'kaleab2.0alu@gmail.com');

    } catch (error) {
        console.log('❌ FAILED:', error.response?.data?.message || error.message);
        if (error.response?.data) {
            console.log('Details:', JSON.stringify(error.response.data, null, 2));
        }
    }
}

async function testPurchaseEmail() {
    console.log('\n📦 Testing Purchase Notification Email...\n');

    try {
        const response = await axios.post(`${SERVER_URL}/send-purchase-notification`, {
            customerInfo: {
                fullName: 'Jane Smith',
                email: 'jane.smith@example.com',
                phone: '+251911234567',
                address: '456 Bole Road',
                city: 'Addis Ababa',
                state: 'Addis Ababa',
                postalCode: '1000',
                country: 'Ethiopia',
                notes: 'Please call before delivery'
            },
            orderDetails: {
                orderId: `ORD-TEST-${Date.now()}`,
                orderDate: new Date().toISOString(),
                currency: 'ETB',
                subtotal: 1500.00,
                shippingCost: 100.00,
                tax: 0.00,
                totalAmount: 1600.00,
                shippingMethod: 'Express Delivery',
                items: [
                    {
                        name: 'Custom Polo Shirt',
                        quantity: 3,
                        size: 'M',
                        color: 'Navy Blue',
                        unitPrice: 500.00,
                        totalPrice: 1500.00
                    }
                ]
            },
            paymentInfo: {
                method: 'Chapa',
                transactionId: `TXN-${Date.now()}`,
                status: 'Completed',
                date: new Date().toISOString()
            },
            uploadedLogo: {
                fileName: 'company_logo.png',
                fileType: 'image/png',
                url: 'https://via.placeholder.com/300x200?text=Company+Logo'
            }
        });

        console.log('✅ SUCCESS: Purchase notification sent!');
        console.log('Response:', JSON.stringify(response.data, null, 2));
        console.log('\n📬 Check your inbox at:', process.env.ADMIN_EMAIL || 'kaleab2.0alu@gmail.com');

    } catch (error) {
        console.log('❌ FAILED:', error.response?.data?.message || error.message);
        if (error.response?.data) {
            console.log('Details:', JSON.stringify(error.response.data, null, 2));
        }
    }
}

async function runTests() {
    console.log('═══════════════════════════════════════════════');
    console.log('   Email Function Test - Simple Version');
    console.log('═══════════════════════════════════════════════');

    // Test 1: Contact Form
    await testContactEmail();

    // Wait 65 seconds to avoid rate limiting
    console.log('\n⏳ Waiting 65 seconds to avoid rate limiting...');
    await new Promise(resolve => setTimeout(resolve, 65000));

    // Test 2: Purchase Notification
    await testPurchaseEmail();

    console.log('\n═══════════════════════════════════════════════');
    console.log('   Tests Complete!');
    console.log('═══════════════════════════════════════════════\n');
}

runTests().catch(console.error);
