import 'package:shared_preferences/shared_preferences.dart';

/// Email configuration with persistence
class EmailConfig {
  // Singleton pattern
  static final EmailConfig _instance = EmailConfig._internal();
  factory EmailConfig() => _instance;
  EmailConfig._internal();

  // Storage keys
  static const String _keySmtpServer = 'email_smtp_server';
  static const String _keySmtpPort = 'email_smtp_port';
  static const String _keyUsername = 'email_username';
  static const String _keyPassword = 'email_password';
  static const String _keySenderEmail = 'email_sender_email';
  static const String _keySenderName = 'email_sender_name';
  static const String _keyUseSsl = 'email_use_ssl';
  static const String _keyMockMode = 'email_mock_mode';

  String? _smtpServer;
  int? _smtpPort;
  String? _username;
  String? _password;
  String? _senderEmail;
  String? _senderName;
  bool _useSsl = true;
  bool _mockMode = true;

  /// Load settings from SharedPreferences
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _smtpServer = prefs.getString(_keySmtpServer);
    _smtpPort = prefs.getInt(_keySmtpPort);
    _username = prefs.getString(_keyUsername);
    _password = prefs.getString(_keyPassword);
    _senderEmail = prefs.getString(_keySenderEmail);
    _senderName = prefs.getString(_keySenderName);
    _useSsl = prefs.getBool(_keyUseSsl) ?? true;
    _mockMode = prefs.getBool(_keyMockMode) ?? true;
  }

  /// Save settings to SharedPreferences
  Future<void> save({
    required String smtpServer,
    required int smtpPort,
    required String username,
    required String password,
    required String senderEmail,
    String? senderName,
    bool useSsl = true,
    bool mockMode = false,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    // Update local state
    _smtpServer = smtpServer;
    _smtpPort = smtpPort;
    _username = username;
    _password = password;
    _senderEmail = senderEmail;
    _senderName = senderName;
    _useSsl = useSsl;
    _mockMode = mockMode;

    // Persist to storage
    await prefs.setString(_keySmtpServer, smtpServer);
    await prefs.setInt(_keySmtpPort, smtpPort);
    await prefs.setString(_keyUsername, username);
    await prefs.setString(_keyPassword, password);
    await prefs.setString(_keySenderEmail, senderEmail);
    if (senderName != null) {
      await prefs.setString(_keySenderName, senderName);
    } else {
      await prefs.remove(_keySenderName);
    }
    await prefs.setBool(_keyUseSsl, useSsl);
    await prefs.setBool(_keyMockMode, mockMode);
  }

  /// Check if email service is configured
  bool get isConfigured =>
      !_mockMode &&
      _smtpServer != null &&
      _smtpPort != null &&
      _username != null &&
      _password != null &&
      _senderEmail != null;

  /// Getters
  String? get smtpServer => _smtpServer;
  int? get smtpPort => _smtpPort;
  String? get username => _username;
  String? get password => _password;
  String? get senderEmail => _senderEmail;
  String? get senderName => _senderName;
  bool get useSsl => _useSsl;
  bool get mockMode => _mockMode;
}
