# Alternative Keepalive Methods for Supabase

Since GitHub Actions may have DNS resolution issues with your Supabase project, here are proven alternatives:

---

## ✅ Option 1: Supabase Edge Function + Cron (RECOMMENDED)

**Location:** `supabase/functions/keep-alive/`

**How it works:**
- Supabase's built-in cron triggers the Edge Function daily
- Function queries your database tables directly
- No external dependencies, runs within Supabase infrastructure
- Most reliable since it never leaves Supabase's network

**Setup:**
```bash
# Install Supabase CLI if not already installed
npm install -g supabase

# Link to your project
supabase link --project-ref ugalvkgvvczccdgvxbgp

# Deploy the function
supabase functions deploy keep-alive

# The cron.yaml is automatically deployed with the function
```

**Test manually:**
```bash
curl -X POST https://ugalvkgvvczccdgvxbgp.supabase.co/functions/v1/keep-alive \
  -H "Authorization: Bearer YOUR_ANON_KEY"
```

---

## ✅ Option 2: UptimeRobot (Free External Service)

**Website:** https://uptimerobot.com

**How it works:**
- Free external monitoring service
- Can ping your Supabase API every 5 minutes (free tier)
- Sends alerts if your API goes down
- Zero setup on your end

**Setup:**
1. Sign up at https://uptimerobot.com (free account)
2. Add New Monitor:
   - **Monitor Type:** HTTP(s)
   - **Friendly Name:** Supabase Keepalive
   - **URL:** `https://ugalvkgvvczccdgvxbgp.supabase.co/rest/v1/products?select=id&limit=1`
   - **Monitoring Interval:** 5 minutes (or daily)
   - **Monitor Timeout:** 30 seconds
3. Add custom headers (under "Advanced Settings"):
   - `apikey: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4`
   - `Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4`

**Pros:**
- Completely external to GitHub
- Free forever
- Bonus: monitors uptime and sends alerts
- Can monitor multiple endpoints

---

## ✅ Option 3: Cron-job.org (Free Cron Service)

**Website:** https://cron-job.org

**How it works:**
- Free cron job service
- Pings any URL on a schedule
- Simple setup, no code needed

**Setup:**
1. Sign up at https://cron-job.org
2. Create new cron job:
   - **Title:** Supabase Keepalive
   - **URL:** `https://ugalvkgvvczccdgvxbgp.supabase.co/rest/v1/products?select=id&limit=1`
   - **Schedule:** Every day at 04:00 UTC
   - **Request method:** GET
   - **Custom headers:**
     ```
     apikey: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4
     Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4
     ```

---

## ✅ Option 4: EasyCron (Another Free Service)

**Website:** https://www.easycron.com

- Free tier: 1 cron job
- Similar to cron-job.org
- Reliable and established service

---

## ✅ Option 5: Windows Task Scheduler (Local Machine)

If you have a Windows machine that's always on:

**Create a PowerShell script:** `supabase-keepalive.ps1`
```powershell
$url = "https://ugalvkgvvczccdgvxbgp.supabase.co/rest/v1/products?select=id&limit=1"
$headers = @{
    "apikey" = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4"
    "Authorization" = "Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InVnYWx2a2d2dmN6Y2NkZ3Z4YmdwIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDM0ODE4OTQsImV4cCI6MjA1OTA1Nzg5NH0.0hcJEgHUdf3y3QHUcLfpPzAYwQSQzmDDlhKW2P6RZY4"
}

try {
    $response = Invoke-WebRequest -Uri $url -Headers $headers -UseBasicParsing
    Write-Host "✓ Supabase keepalive successful - Status: $($response.StatusCode)"
} catch {
    Write-Host "✗ Failed: $($_.Exception.Message)"
}
```

**Setup Task Scheduler:**
1. Open Task Scheduler
2. Create Basic Task → Daily at 4:00 AM
3. Action: Start a program
4. Program: `powershell.exe`
5. Arguments: `-File "C:\path\to\supabase-keepalive.ps1"`

---

## 🎯 Recommendation

**Best choice: Option 1 (Supabase Edge Function)**
- Most reliable (stays within Supabase)
- Free
- No external dependencies
- Official Supabase feature

**Easiest to set up: Option 2 (UptimeRobot)**
- 2-minute setup
- Bonus monitoring/alerts
- Completely free
- Web interface, no coding

**Backup: Keep GitHub Actions**
- It may work intermittently
- Having multiple methods is fine
- One will always succeed

---

## Verifying It Works

Check your Supabase dashboard:
- **Settings → General → Status** should stay "AVAILABLE"
- You should never see a pause warning email
- The 7-day inactivity countdown resets with each query

You can run multiple methods simultaneously for redundancy!
