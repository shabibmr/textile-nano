# Email Service and Settings Usage Guide

This guide demonstrates how to use the Email Service, Settings Page, and Helpers utility class.

## Email Settings

### 1. Visualization & Configuration (UI)

A dedicated **Email Settings Page** is available to configure SMTP settings visually. It persists settings using `SharedPreferences`.

```dart
import 'package:algo_tailor/features/settings/presentation/pages/email_settings_page.dart';

// Navigate to settings page
Navigator.push(
  context,
  MaterialPageRoute(builder: (context) => const EmailSettingsPage()),
);
```

### 2. Initialization (Required)

To load saved settings at startup, call `load()` before using the service (e.g., in `main.dart`).

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Load saved email settings
  await EmailConfig().load();
  
  runApp(const MyApp());
}
```

## Email Service

The Email Service sends emails via SMTP using the configuration from `EmailConfig`.

**Note:** On Web (`kIsWeb`), the service automatically switches to `Mock Mode` (logging only) as direct SMTP connections are not supported by browsers.

### Manual Instantiation (No DI)

Since `EmailConfig` is a singleton, you can instantiate the service securely anywhere:

```dart
final emailService = EmailService(EmailConfig());
```

### Usage Examples

#### 1. Send Rich Text (HTML) Email

```dart
final emailService = EmailService(EmailConfig());

await emailService.sendEmail(
  recipientEmail: 'user@example.com',
  subject: 'Welcome!',
  body: '<h1>Welcome!</h1><p>Thanks for joining.</p>',
  isHtml: true,
);
```

#### 2. Send Attachments

```dart
import 'package:mailer/mailer.dart';

await emailService.sendEmail(
  recipientEmail: 'user@example.com',
  subject: 'Files',
  body: 'Please find attached.',
  attachments: [
    FileAttachment(File('invoice.pdf')),
  ],
);
```

#### 3. Embedded Images (CID)

```dart
await emailService.sendEmail(
  recipientEmail: 'user@example.com',
  subject: 'Logo',
  body: '<h1>Logo:</h1> <img src="cid:my-logo">',
  isHtml: true,
  attachments: [
    FileAttachment(File('logo.png'))
      ..location = Location.inline
      ..cid = '<my-logo>',
  ],
);
```

#### 4. Bulk Sending

```dart
await emailService.sendBulkEmail(
  recipientEmails: ['a@example.com', 'b@example.com'],
  subject: 'Update',
  body: 'News...',
);
```

---

## Helpers Utility Class

Static utility functions available globally.

### Date & Time
```dart
Helpers.formatDate(DateTime.now()); // "Dec 20, 2025"
Helpers.getTimeDifference(dateTime); // "2 hours ago"
```

### String & Validation
```dart
Helpers.capitalize('hello'); // "Hello"
Helpers.isValidEmail('test@test.com'); // true
```

### Formatting
```dart
Helpers.formatCurrency(1234); // "$1,234.00"
Helpers.formatFileSize(1024); // "1.0 KB"
```
