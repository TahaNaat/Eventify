# Email Notifications Setup Guide

## Overview
The Eventify app now sends **email notifications** to users when they purchase tickets. The email includes ticket details, event information, QR code, and a beautifully formatted confirmation.

## Features Implemented

✅ **Automatic Email Sending** - Triggered after successful ticket purchase  
✅ **Beautiful HTML Email Template** - Professional design with event branding  
✅ **Mock Mode** - Test without sending real emails  
✅ **Multiple Email Providers** - Gmail, SendGrid, Mailgun, or custom SMTP  
✅ **Ticket Details Included** - Event name, date, location, QR code, amount  
✅ **Non-Blocking** - Email failures don't affect payment success  

## Quick Start (Mock Mode)

The email service works **out of the box** in mock mode:

1. **Run the app:**
   ```powershell
   flutter pub get
   flutter run
   ```

2. **Purchase a ticket:**
   - Browse events → Select an event → Buy ticket
   - Complete the payment (use test card `4242 4242 4242 4242`)
   - Check the console/logs for the mock email output

3. **Mock email output:**
   ```
   📧 [MOCK EMAIL] Ticket confirmation sent to: user@example.com
      Event: Summer Music Festival
      Date: June 15, 2024
      Ticket ID: ticket-1234567890
      QR Code: QR-event1-user1-1234567890
      Amount: $52.50
   ```

## Using Real Email Sending

To send actual emails to users:

### Option 1: Gmail SMTP (Easiest)

1. **Enable 2-Factor Authentication** on your Gmail account
2. **Generate an App Password:**
   - Go to [Google Account Settings](https://myaccount.google.com/)
   - Security → 2-Step Verification → App passwords
   - Generate a new app password for "Mail"
   - Copy the 16-character password

3. **Update `lib/main.dart`:**
   ```dart
   EmailService.instance.init(
     useMock: false,  // Set to false for real emails
     config: EmailConfig.gmail(
       email: 'your-email@gmail.com',
       password: 'your-16-char-app-password',
       fromName: 'Eventify',
     ),
   );
   ```

4. **Restart the app** and test with a real purchase

### Option 2: SendGrid (Recommended for Production)

1. **Create SendGrid account:** [https://sendgrid.com/](https://sendgrid.com/)
2. **Get API key:** Settings → API Keys → Create API Key
3. **Verify sender email:** Settings → Sender Authentication

4. **Update `lib/main.dart`:**
   ```dart
   EmailService.instance.init(
     useMock: false,
     config: EmailConfig.sendgrid(
       apiKey: 'SG.your_sendgrid_api_key_here',
       fromEmail: 'noreply@eventify.app',
       fromName: 'Eventify',
     ),
   );
   ```

### Option 3: Mailgun

1. **Create Mailgun account:** [https://www.mailgun.com/](https://www.mailgun.com/)
2. **Get SMTP credentials:** Sending → Domain Settings → SMTP
3. **Update `lib/main.dart`:**
   ```dart
   EmailService.instance.init(
     useMock: false,
     config: EmailConfig.mailgun(
       username: 'postmaster@your-domain.mailgun.org',
       password: 'your-mailgun-password',
       fromEmail: 'noreply@your-domain.com',
       fromName: 'Eventify',
     ),
   );
   ```

### Option 4: Custom SMTP Server

```dart
EmailService.instance.init(
  useMock: false,
  config: EmailConfig.custom(
    host: 'smtp.your-provider.com',
    port: 587,
    username: 'your-username',
    password: 'your-password',
    fromEmail: 'noreply@eventify.app',
    fromName: 'Eventify',
    ssl: true,
  ),
);
```

## Email Template

The confirmation email includes:

### Header
- Eventify branding with gradient purple/violet colors
- "Ticket Confirmation" title
- Welcome message

### Ticket Card
- Event title
- Event date and time
- Event location
- Ticket ID
- Total amount paid
- QR code placeholder (displayed in app)

### Footer
- Eventify contact information
- Support email
- Automated message disclaimer

### Responsive Design
- Mobile-friendly layout
- Professional styling
- Brand-consistent colors

## Code Structure

### Files Changed

1. **`pubspec.yaml`**
   - Added `mailer: ^6.0.1` dependency

2. **`lib/backend/services/email_service.dart`** (NEW)
   - EmailService class with mock/real modes
   - Multiple email provider configurations
   - HTML email template builder
   - sendTicketConfirmation() method

3. **`lib/main.dart`**
   - Initialized EmailService with mock config
   - Added import for email_service

4. **`lib/screens/payment_checkout_page.dart`**
   - Added email sending after successful payment
   - Added _sendTicketConfirmationEmail() helper method
   - Non-blocking email sending (errors logged but don't fail payment)

## Testing

### Test in Mock Mode

1. Run the app
2. Purchase a ticket
3. Check console output for email log:
   ```
   📧 [MOCK EMAIL] Ticket confirmation sent to: ...
   ```

### Test with Real Email

1. Configure email provider (Gmail recommended for testing)
2. Set `useMock: false` in `main.dart`
3. Purchase a ticket with your own email
4. Check your inbox for confirmation email

### Gmail Testing Checklist

- [ ] 2FA enabled on Gmail
- [ ] App password generated
- [ ] Email and password configured in `main.dart`
- [ ] `useMock: false` set
- [ ] App restarted
- [ ] Email received in inbox (check spam folder)

## Security Best Practices

⚠️ **Never commit email credentials to version control!**

### Recommended Approach

1. **Use environment variables:**
   ```dart
   const emailPassword = String.fromEnvironment('EMAIL_PASSWORD');
   ```

2. **Use a secrets file (ignored in git):**
   ```dart
   // lib/config/secrets.dart (add to .gitignore)
   class Secrets {
     static const gmailUser = 'your-email@gmail.com';
     static const gmailPassword = 'your-app-password';
   }
   ```

3. **Use a backend service (production):**
   - Create a server endpoint that sends emails
   - App calls your server (no exposed credentials)
   - Implement rate limiting and authentication

## Customization

### Change Email Template

Edit the HTML in `email_service.dart` → `_buildTicketEmailHtml()`:

```dart
String _buildTicketEmailHtml({...}) {
  return '''
  <!DOCTYPE html>
  <html>
  <!-- Customize HTML here -->
  </html>
  ''';
}
```

### Add Your Logo

Replace the emoji in the template:

```html
<!-- Change from: -->
<h1>🎟️ Ticket Confirmation</h1>

<!-- To: -->
<h1><img src="https://your-domain.com/logo.png" alt="Eventify"></h1>
```

### Change Email Subject

In `email_service.dart` → `sendTicketConfirmation()`:

```dart
..subject = 'Your Ticket is Ready! 🎉 $eventTitle'
```

### Add Attachments

```dart
final message = Message()
  ..from = ...
  ..recipients.add(recipientEmail)
  ..subject = '...'
  ..html = '...'
  ..attachments = [
    FileAttachment(File('path/to/ticket.pdf'))
  ];
```

## Troubleshooting

### Email not sending (real mode)

1. **Check credentials:**
   - Verify email/password are correct
   - For Gmail, ensure using app password (not account password)

2. **Check spam folder:**
   - Confirmation emails might be filtered

3. **Check console for errors:**
   - Look for "❌ Failed to send email:" messages

4. **Verify SMTP settings:**
   - Ensure correct host, port, and SSL settings

### Gmail "Less secure app" error

- Gmail requires app passwords (not regular password)
- Enable 2FA first, then generate app password

### SendGrid not working

- Verify sender email is authenticated
- Check API key permissions
- Ensure API key is not restricted

### Email delays

- SMTP can be slow (5-30 seconds)
- Email sending is async and doesn't block payment
- Check email provider's status page

## Cost Estimation

### Free Tiers

- **Gmail:** 500 emails/day (free)
- **SendGrid:** 100 emails/day (free tier)
- **Mailgun:** 5,000 emails/month (free tier)

### Paid Options

- **SendGrid:** ~$0.0001 per email (10,000 emails = $1)
- **Mailgun:** ~$0.0008 per email
- **Amazon SES:** ~$0.0001 per email

### Typical Usage

- 100 ticket purchases/day = ~3,000 emails/month
- Cost with SendGrid: ~$0.30/month
- Cost with free tier: $0

## Production Recommendations

1. **Use a professional email service** (SendGrid, Mailgun)
2. **Implement email templates** with dynamic content
3. **Add unsubscribe links** (required for bulk emails)
4. **Set up SPF/DKIM records** for better deliverability
5. **Monitor bounce rates** and failed deliveries
6. **Add email preferences** in user profile
7. **Queue emails** for better performance (use background jobs)

## Next Steps

Optional enhancements:
- [ ] Add PDF ticket attachment
- [ ] Send reminder emails before event
- [ ] Add email preferences in user settings
- [ ] Implement email templates with variables
- [ ] Add email analytics (open rates, clicks)
- [ ] Support multiple languages
- [ ] Send cancellation/refund emails

---

**Your users will now receive beautiful confirmation emails!** 📧✨
