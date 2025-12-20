import 'package:flutter/material.dart';
import '../../../../core/config/email_config.dart';
import '../../../../core/utils/helpers.dart';

class EmailSettingsPage extends StatefulWidget {
  const EmailSettingsPage({super.key});

  @override
  State<EmailSettingsPage> createState() => _EmailSettingsPageState();
}

class _EmailSettingsPageState extends State<EmailSettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final _config = EmailConfig();

  // Controllers
  final _serverController = TextEditingController();
  final _portController = TextEditingController();
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _senderEmailController = TextEditingController();
  final _senderNameController = TextEditingController();

  bool _useSsl = true;
  bool _mockMode = false;
  bool _isLoading = true;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  @override
  void dispose() {
    _serverController.dispose();
    _portController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _senderEmailController.dispose();
    _senderNameController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    await _config.load();
    setState(() {
      _serverController.text = _config.smtpServer ?? '';
      _portController.text = _config.smtpPort?.toString() ?? '587';
      _usernameController.text = _config.username ?? '';
      _passwordController.text = _config.password ?? '';
      _senderEmailController.text = _config.senderEmail ?? '';
      _senderNameController.text = _config.senderName ?? '';
      _useSsl = _config.useSsl;
      _mockMode = _config.mockMode;
      _isLoading = false;
    });
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _config.save(
        smtpServer: _serverController.text.trim(),
        smtpPort: int.parse(_portController.text.trim()),
        username: _usernameController.text.trim(),
        password: _passwordController.text,
        senderEmail: _senderEmailController.text.trim(),
        senderName: _senderNameController.text.trim(),
        useSsl: _useSsl,
        mockMode: _mockMode,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Email settings saved successfully'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save settings: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Email Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader('SMTP Configuration'),
              const SizedBox(height: 16),

              // Mock Mode Switch
              SwitchListTile(
                title: const Text('Connect to Real Server'),
                subtitle: const Text('Disable to use Mock Mode (testing only)'),
                value: !_mockMode,
                onChanged: (value) {
                  setState(() => _mockMode = !value);
                },
              ),
              const Divider(),
              const SizedBox(height: 16),

              // Server & Port Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _serverController,
                      enabled: !_mockMode,
                      decoration: const InputDecoration(
                        labelText: 'SMTP Server',
                        hintText: 'smtp.gmail.com',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.dns),
                      ),
                      validator: (value) {
                        if (!_mockMode && Helpers.isNullOrEmpty(value)) {
                          return 'Required';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    flex: 1,
                    child: TextFormField(
                      controller: _portController,
                      enabled: !_mockMode,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Port',
                        hintText: '587',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (!_mockMode) {
                          if (Helpers.isNullOrEmpty(value)) return 'Required';
                          if (!Helpers.isNumeric(value!)) return 'Invalid';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // SSL Switch
              CheckboxListTile(
                title: const Text('Use SSL/TLS'),
                value: _useSsl,
                onChanged: _mockMode
                    ? null
                    : (value) {
                        setState(() => _useSsl = value ?? true);
                      },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
              const SizedBox(height: 16),

              _buildSectionHeader('Credentials'),
              const SizedBox(height: 16),

              // Username
              TextFormField(
                controller: _usernameController,
                enabled: !_mockMode,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  hintText: 'email@example.com',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (value) {
                  if (!_mockMode && Helpers.isNullOrEmpty(value)) {
                    return 'Required';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Password
              TextFormField(
                controller: _passwordController,
                enabled: !_mockMode,
                obscureText: !_isPasswordVisible,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  hintText: 'App Password',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                validator: (value) {
                  if (!_mockMode && Helpers.isNullOrEmpty(value)) {
                    return 'Required';
                  }
                  return null;
                },
              ),
              CheckboxListTile(
                title: const Text('Show Password'),
                value: _isPasswordVisible,
                onChanged: (value) {
                  setState(() => _isPasswordVisible = value ?? false);
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),

              const SizedBox(height: 24),
              _buildSectionHeader('Sender Info'),
              const SizedBox(height: 16),

              // Sender Email
              TextFormField(
                controller: _senderEmailController,
                enabled: !_mockMode,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Sender Email',
                  hintText: 'no-reply@company.com',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                validator: (value) {
                  if (!_mockMode) {
                    if (Helpers.isNullOrEmpty(value)) return 'Required';
                    if (!Helpers.isValidEmail(value!)) return 'Invalid Email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Sender Name
              TextFormField(
                controller: _senderNameController,
                enabled: !_mockMode,
                decoration: const InputDecoration(
                  labelText: 'Sender Name',
                  hintText: 'My Company',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.badge),
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _saveSettings,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Save Settings',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: Theme.of(context).primaryColor,
      ),
    );
  }
}
