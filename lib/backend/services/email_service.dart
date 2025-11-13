import 'dart:async';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../../models/ticket.dart';

/// EmailService for sending ticket confirmation emails.
///
/// Supports multiple email providers (SMTP, SendGrid, Mailgun, Resend).
/// Can operate in mock mode for testing without actually sending emails.
class EmailService {
  EmailService._internal();

  static final EmailService instance = EmailService._internal();

  /// Mock mode - if true, emails are logged but not sent
  bool useMock = true;

  /// Email configuration
  EmailConfig? _config;

  /// Initialize the email service with configuration
  void init({
    required EmailConfig config,
    bool useMock = true,
  }) {
    _config = config;
    this.useMock = useMock;
  }

  /// Send a ticket confirmation email
  Future<bool> sendTicketConfirmation({
    required String recipientEmail,
    required String recipientName,
    required Ticket ticket,
    required String eventTitle,
    required String eventDate,
    required String eventLocation,
    required double totalAmount,
  }) async {
    if (useMock) {
      // Mock mode - simulate email sending
      await Future.delayed(const Duration(milliseconds: 500));
      print('📧 [MOCK EMAIL] Ticket confirmation sent to: $recipientEmail');
      print('   Event: $eventTitle');
      print('   Date: $eventDate');
      print('   Ticket ID: ${ticket.id}');
      print('   QR Code: ${ticket.qrCode}');
      print('   Amount: \$${totalAmount.toStringAsFixed(2)}');
      return true;
    }

    if (_config == null) {
      print('❌ EmailService not initialized. Call init() first.');
      return false;
    }

    try {
      final message = Message()
        ..from = Address(_config!.fromEmail, _config!.fromName)
        ..recipients.add(recipientEmail)
        ..subject = '🎟️ Your Ticket for $eventTitle'
        ..html = _buildTicketEmailHtml(
          recipientName: recipientName,
          eventTitle: eventTitle,
          eventDate: eventDate,
          eventLocation: eventLocation,
          ticketId: ticket.id,
          qrCode: ticket.qrCode ?? '',
          totalAmount: totalAmount,
        );

      final sendReport = await send(message, _config!.smtpServer);
      print('✅ Email sent: ${sendReport.toString()}');
      return true;
    } catch (e) {
      print('❌ Failed to send email: $e');
      return false;
    }
  }

  /// Build HTML email template for ticket confirmation
  String _buildTicketEmailHtml({
    required String recipientName,
    required String eventTitle,
    required String eventDate,
    required String eventLocation,
    required String ticketId,
    required String qrCode,
    required double totalAmount,
  }) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    body {
      font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, 'Helvetica Neue', Arial, sans-serif;
      line-height: 1.6;
      color: #333;
      background-color: #f5f5f5;
      margin: 0;
      padding: 0;
    }
    .container {
      max-width: 600px;
      margin: 0 auto;
      background-color: #ffffff;
      border-radius: 8px;
      overflow: hidden;
      box-shadow: 0 4px 6px rgba(0, 0, 0, 0.1);
    }
    .header {
      background: linear-gradient(135deg, #7C3AED 0%, #9333EA 100%);
      color: white;
      padding: 40px 20px;
      text-align: center;
    }
    .header h1 {
      margin: 0;
      font-size: 28px;
      font-weight: bold;
    }
    .content {
      padding: 40px 30px;
    }
    .ticket-card {
      background: linear-gradient(135deg, #F5F3FF 0%, #FAF5FF 100%);
      border-radius: 12px;
      padding: 30px;
      margin: 20px 0;
      border: 2px dashed #7C3AED;
    }
    .event-title {
      font-size: 24px;
      font-weight: bold;
      color: #7C3AED;
      margin: 0 0 20px 0;
    }
    .event-details {
      margin: 15px 0;
    }
    .detail-row {
      display: flex;
      margin: 10px 0;
      padding: 10px;
      background-color: white;
      border-radius: 6px;
    }
    .detail-label {
      font-weight: 600;
      color: #666;
      min-width: 120px;
    }
    .detail-value {
      color: #333;
    }
    .qr-code {
      text-align: center;
      margin: 30px 0;
      padding: 20px;
      background-color: white;
      border-radius: 8px;
    }
    .qr-code-text {
      font-family: monospace;
      font-size: 12px;
      color: #666;
      margin-top: 10px;
      word-break: break-all;
    }
    .footer {
      background-color: #f9fafb;
      padding: 30px;
      text-align: center;
      color: #666;
      font-size: 14px;
    }
    .button {
      display: inline-block;
      background: linear-gradient(135deg, #7C3AED 0%, #9333EA 100%);
      color: white;
      text-decoration: none;
      padding: 12px 30px;
      border-radius: 8px;
      font-weight: 600;
      margin: 20px 0;
    }
    .total-amount {
      font-size: 32px;
      font-weight: bold;
      color: #7C3AED;
      text-align: center;
      margin: 20px 0;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="header">
      <h1>🎟️ Ticket Confirmation</h1>
      <p style="margin: 10px 0 0 0; font-size: 16px;">Your ticket is ready!</p>
    </div>
    
    <div class="content">
      <p>Hi <strong>$recipientName</strong>,</p>
      <p>Thank you for your purchase! Your ticket for <strong>$eventTitle</strong> has been confirmed.</p>
      
      <div class="ticket-card">
        <h2 class="event-title">$eventTitle</h2>
        
        <div class="event-details">
          <div class="detail-row">
            <span class="detail-label">📅 Date:</span>
            <span class="detail-value">$eventDate</span>
          </div>
          <div class="detail-row">
            <span class="detail-label">📍 Location:</span>
            <span class="detail-value">$eventLocation</span>
          </div>
          <div class="detail-row">
            <span class="detail-label">🎫 Ticket ID:</span>
            <span class="detail-value">$ticketId</span>
          </div>
        </div>
        
        <div class="total-amount">
          \$${totalAmount.toStringAsFixed(2)}
        </div>
        
        <div class="qr-code">
          <p style="margin: 0 0 10px 0; font-weight: 600; color: #7C3AED;">Scan this code at the venue:</p>
          <div style="font-size: 48px;">📱</div>
          <p class="qr-code-text">$qrCode</p>
          <p style="margin: 10px 0 0 0; font-size: 12px; color: #999;">
            (QR code will be displayed in the app)
          </p>
        </div>
      </div>
      
      <p style="text-align: center;">
        <a href="#" class="button">View Ticket in App</a>
      </p>
      
      <p style="margin-top: 30px; padding-top: 20px; border-top: 1px solid #e5e7eb;">
        <strong>Important:</strong> Please bring this ticket (or show the QR code in the Eventify app) at the venue entrance.
      </p>
    </div>
    
    <div class="footer">
      <p><strong>Eventify</strong> - Your Event Management Platform</p>
      <p>Need help? Contact us at support@eventify.app</p>
      <p style="margin-top: 15px; font-size: 12px; color: #999;">
        This is an automated message. Please do not reply to this email.
      </p>
    </div>
  </div>
</body>
</html>
''';
  }
}

/// Email configuration for SMTP or API-based providers
class EmailConfig {
  final String fromEmail;
  final String fromName;
  final SmtpServer smtpServer;

  EmailConfig({
    required this.fromEmail,
    required this.fromName,
    required this.smtpServer,
  });

  /// Gmail SMTP configuration
  factory EmailConfig.gmail({
    required String email,
    required String password,
    String fromName = 'Eventify',
  }) {
    return EmailConfig(
      fromEmail: email,
      fromName: fromName,
      smtpServer: gmail(email, password),
    );
  }

  /// Custom SMTP configuration
  factory EmailConfig.custom({
    required String host,
    required int port,
    required String username,
    required String password,
    required String fromEmail,
    String fromName = 'Eventify',
    bool ssl = true,
  }) {
    return EmailConfig(
      fromEmail: fromEmail,
      fromName: fromName,
      smtpServer: SmtpServer(
        host,
        port: port,
        username: username,
        password: password,
        ssl: ssl,
      ),
    );
  }

  /// SendGrid SMTP configuration
  factory EmailConfig.sendgrid({
    required String apiKey,
    required String fromEmail,
    String fromName = 'Eventify',
  }) {
    return EmailConfig(
      fromEmail: fromEmail,
      fromName: fromName,
      smtpServer: SmtpServer(
        'smtp.sendgrid.net',
        port: 587,
        username: 'apikey',
        password: apiKey,
      ),
    );
  }

  /// Mailgun SMTP configuration
  factory EmailConfig.mailgun({
    required String username,
    required String password,
    required String fromEmail,
    String fromName = 'Eventify',
  }) {
    return EmailConfig(
      fromEmail: fromEmail,
      fromName: fromName,
      smtpServer: SmtpServer(
        'smtp.mailgun.org',
        port: 587,
        username: username,
        password: password,
      ),
    );
  }
}
