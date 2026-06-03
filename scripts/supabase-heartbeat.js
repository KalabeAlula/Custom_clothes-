const https = require('https');

// This script pings your Supabase project's REST API to prevent it from being paused
// due to inactivity. Supabase pauses free-tier projects after 1 week of no API requests.

const SUPABASE_URL = "https://ugalvkgvvczccdgvxbgp.supabase.co/rest/v1/products?select=id&limit=1";
const SUPABASE_ANON_KEY = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4";

const options = {
  headers: {
    'apikey': SUPABASE_ANON_KEY,
    'Authorization': `Bearer ${SUPABASE_ANON_KEY}`
  }
};

console.log(`[${new Date().toISOString()}] Pinging Supabase...`);

https.get(SUPABASE_URL, options, (res) => {
  console.log(`Status Code: ${res.statusCode}`);
  
  if (res.statusCode === 200) {
    console.log("Success! Supabase project is active and responding. The inactivity timer has been reset.");
  } else {
    console.log("Unexpected status code. Please verify your Supabase URL and Anon Key.");
  }
}).on('error', (e) => {
  console.error(`Error pinging Supabase: ${e.message}`);
});
