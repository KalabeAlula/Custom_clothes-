# Custom Email Templates for Supabase Auth

Modern, responsive email templates for Custom Ware Clothes authentication flows.

## How to Apply These Templates

### For Hosted Supabase Projects (Production)

1. Go to your [Supabase Dashboard](https://supabase.com/dashboard)
2. Select your project
3. Navigate to **Authentication** → **Email Templates**
4. For each template type, copy the HTML content from the corresponding file:

| Template Type  | File                      | Subject Line                                       |
| -------------- | ------------------------- | -------------------------------------------------- |
| Confirm signup | `email_verification.html` | Welcome to Custom Ware Clothes - Verify Your Email |
| Invite user    | `invite_user.html`        | You're Invited to Custom Ware Clothes!             |
| Magic Link     | `magic_link.html`         | Your Magic Link - Custom Ware Clothes              |
| Change Email   | `email_change.html`       | Confirm Your Email Change - Custom Ware Clothes    |
| Reset Password | `password_reset.html`     | Reset Your Password - Custom Ware Clothes          |

5. Paste the HTML into the "Message body" field
6. Update the "Subject" field with the suggested subject line
7. Click **Save**

### For Local Development

Add to your `supabase/config.toml`:

```toml
[auth.email.template.confirmation]
subject = "Welcome to Custom Ware Clothes - Verify Your Email"
content_path = "./supabase/templates/email_verification.html"

[auth.email.template.recovery]
subject = "Reset Your Password - Custom Ware Clothes"
content_path = "./supabase/templates/password_reset.html"

[auth.email.template.magic_link]
subject = "Your Magic Link - Custom Ware Clothes"
content_path = "./supabase/templates/magic_link.html"

[auth.email.template.email_change]
subject = "Confirm Your Email Change - Custom Ware Clothes"
content_path = "./supabase/templates/email_change.html"

[auth.email.template.invite]
subject = "You're Invited to Custom Ware Clothes!"
content_path = "./supabase/templates/invite_user.html"
```

Then restart Supabase:

```bash
supabase stop && supabase start
```

## Template Variables

These templates use Supabase's built-in template variables:

- `{{ .ConfirmationURL }}` - The verification/action link
- `{{ .Token }}` - 6-digit OTP code (alternative to URL)
- `{{ .TokenHash }}` - Hashed token for custom links
- `{{ .SiteURL }}` - Your application's site URL
- `{{ .Email }}` - User's email address
- `{{ .NewEmail }}` - New email (for email change only)

## Design Features

- ✅ Mobile-responsive design
- ✅ Modern gradient headers
- ✅ Clear call-to-action buttons
- ✅ Fallback plain-text links
- ✅ Security notices
- ✅ Consistent branding
- ✅ Email client compatible (table-based layout)

## Customization

To customize colors, update the gradient values in each template:

- Email Verification: Purple gradient (`#667eea` → `#764ba2`)
- Password Reset: Pink gradient (`#f093fb` → `#f5576c`)
- Magic Link: Blue gradient (`#4facfe` → `#00f2fe`)
- Email Change: Teal/Pink gradient (`#a8edea` → `#fed6e3`)
- Invite: Orange/Yellow gradient (`#fa709a` → `#fee140`)
