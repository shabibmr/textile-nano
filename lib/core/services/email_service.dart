import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import '../config/email_config.dart';

/// Email service for sending emails via SMTP
class EmailService {
  final EmailConfig _config;

  EmailService(this._config);

  /// Send a basic email
  ///
  /// [attachments] - List of file/data attachments
  /// Returns true if email was sent successfully, false otherwise
  Future<bool> sendEmail({
    required String recipientEmail,
    required String subject,
    required String body,
    List<Attachment>? attachments,
    bool isHtml = false,
    String? recipientName,
  }) async {
    try {
      // Check for Web platform (SMTP not supported directly)
      if (kIsWeb && !_config.mockMode) {
        developer.log(
          'SMTP not supported on Web. Switching to Mock Mode automatically.',
          name: 'EmailService',
        );
      }

      // Check if service is configured or in mock mode (or forced mock on web)
      if (_config.mockMode || !_config.isConfigured || kIsWeb) {
        developer.log(
          'MOCK EMAIL:\n'
          'To: $recipientEmail${recipientName != null ? ' ($recipientName)' : ''}\n'
          'Subject: $subject\n'
          'Body: $body\n'
          'Attachments: ${attachments?.length ?? 0}',
          name: 'EmailService',
        );
        return true;
      }

      // Create SMTP server configuration
      final smtpServer = SmtpServer(
        _config.smtpServer!,
        port: _config.smtpPort!,
        username: _config.username,
        password: _config.password,
        ssl: _config.useSsl,
      );

      // Create message
      final message = Message()
        ..from = Address(_config.senderEmail!, _config.senderName)
        ..recipients.add(recipientEmail)
        ..subject = subject;

      if (isHtml) {
        message.html = body;
      } else {
        message.text = body;
      }

      // Add attachments if provided
      if (attachments != null && attachments.isNotEmpty) {
        message.attachments.addAll(attachments);
      }

      // Send message
      final sendReport = await send(message, smtpServer);
      developer.log(
        'Email sent successfully: ${sendReport.toString()}',
        name: 'EmailService',
      );
      return true;
    } catch (e) {
      developer.log('Failed to send email: $e', name: 'EmailService', error: e);
      return false;
    }
  }

  /// Send email to multiple recipients
  Future<bool> sendBulkEmail({
    required List<String> recipientEmails,
    required String subject,
    required String body,
    List<Attachment>? attachments,
    bool isHtml = false,
  }) async {
    try {
      // Check for Web platform
      if (kIsWeb && !_config.mockMode) {
        developer.log(
          'SMTP not supported on Web. Switching to Mock Mode automatically.',
          name: 'EmailService',
        );
      }

      // Check if service is configured
      if (_config.mockMode || !_config.isConfigured || kIsWeb) {
        developer.log(
          'MOCK BULK EMAIL:\n'
          'To: ${recipientEmails.join(', ')}\n'
          'Subject: $subject\n'
          'Body: $body\n'
          'Attachments: ${attachments?.length ?? 0}',
          name: 'EmailService',
        );
        return true;
      }

      // Create SMTP server configuration
      final smtpServer = SmtpServer(
        _config.smtpServer!,
        port: _config.smtpPort!,
        username: _config.username,
        password: _config.password,
        ssl: _config.useSsl,
      );

      // Create message
      final message = Message()
        ..from = Address(_config.senderEmail!, _config.senderName)
        ..recipients.addAll(recipientEmails)
        ..subject = subject;

      if (isHtml) {
        message.html = body;
      } else {
        message.text = body;
      }

      // Add attachments if provided
      if (attachments != null && attachments.isNotEmpty) {
        message.attachments.addAll(attachments);
      }

      // Send message
      final sendReport = await send(message, smtpServer);
      developer.log(
        'Bulk email sent successfully: ${sendReport.toString()}',
        name: 'EmailService',
      );
      return true;
    } catch (e) {
      developer.log(
        'Failed to send bulk email: $e',
        name: 'EmailService',
        error: e,
      );
      return false;
    }
  }

  /// Send email with CC and BCC
  Future<bool> sendEmailWithCopies({
    required String recipientEmail,
    required String subject,
    required String body,
    List<String>? ccEmails,
    List<String>? bccEmails,
    List<Attachment>? attachments,
    bool isHtml = false,
  }) async {
    try {
      // Check for Web platform
      if (kIsWeb && !_config.mockMode) {
        developer.log(
          'SMTP not supported on Web. Switching to Mock Mode automatically.',
          name: 'EmailService',
        );
      }

      // Check if service is configured
      if (_config.mockMode || !_config.isConfigured || kIsWeb) {
        developer.log(
          'MOCK EMAIL WITH COPIES:\n'
          'To: $recipientEmail\n'
          'CC: ${ccEmails?.join(', ') ?? 'None'}\n'
          'BCC: ${bccEmails?.join(', ') ?? 'None'}\n'
          'Subject: $subject\n'
          'Body: $body\n'
          'Attachments: ${attachments?.length ?? 0}',
          name: 'EmailService',
        );
        return true;
      }

      // Create SMTP server configuration
      final smtpServer = SmtpServer(
        _config.smtpServer!,
        port: _config.smtpPort!,
        username: _config.username,
        password: _config.password,
        ssl: _config.useSsl,
      );

      // Create message
      final message = Message()
        ..from = Address(_config.senderEmail!, _config.senderName)
        ..recipients.add(recipientEmail)
        ..subject = subject;

      if (ccEmails != null && ccEmails.isNotEmpty) {
        message.ccRecipients.addAll(ccEmails);
      }

      if (bccEmails != null && bccEmails.isNotEmpty) {
        message.bccRecipients.addAll(bccEmails);
      }

      if (isHtml) {
        message.html = body;
      } else {
        message.text = body;
      }

      // Add attachments if provided
      if (attachments != null && attachments.isNotEmpty) {
        message.attachments.addAll(attachments);
      }

      // Send message
      final sendReport = await send(message, smtpServer);
      developer.log(
        'Email with copies sent successfully: ${sendReport.toString()}',
        name: 'EmailService',
      );
      return true;
    } catch (e) {
      developer.log(
        'Failed to send email with copies: $e',
        name: 'EmailService',
        error: e,
      );
      return false;
    }
  }

  /// Send templated email (simple template substitution)
  Future<bool> sendTemplatedEmail({
    required String recipientEmail,
    required String subject,
    required String template,
    required Map<String, String> variables,
    List<Attachment>? attachments,
    bool isHtml = true,
  }) async {
    String body = template;

    // Replace variables in template
    variables.forEach((key, value) {
      body = body.replaceAll('{{$key}}', value);
    });

    return sendEmail(
      recipientEmail: recipientEmail,
      subject: subject,
      body: body,
      attachments: attachments,
      isHtml: isHtml,
    );
  }

  /// Validate email address format
  bool validateEmailAddress(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  /// Check if email service is ready to send emails
  bool get isReady => _config.isConfigured;

  /// Check if in mock mode
  bool get isMockMode => _config.mockMode || kIsWeb;
}
