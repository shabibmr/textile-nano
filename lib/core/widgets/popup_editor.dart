import 'package:flutter/material.dart';

/// A flexible popup dialog wrapper for all editor forms.
/// Automatically adapts to screen size:
/// - Full-screen on mobile
/// - Centered modal dialog on desktop
class PopupEditor extends StatelessWidget {
  /// Title displayed in the header
  final String title;

  /// The form content to display
  final Widget child;

  /// Optional callback when save is pressed (if null, button is hidden)
  final VoidCallback? onSave;

  /// Optional callback when cancel is pressed
  final VoidCallback? onCancel;

  /// Save button text (default: "Save")
  final String? saveButtonText;

  /// Cancel button text (default: "Cancel")
  final String? cancelButtonText;

  /// Whether the save button should be enabled
  final bool canSave;

  /// Optional additional actions to show in the app bar
  final List<Widget>? actions;

  const PopupEditor({
    super.key,
    required this.title,
    required this.child,
    this.onSave,
    this.onCancel,
    this.saveButtonText,
    this.cancelButtonText,
    this.canSave = true,
    this.actions,
  });

  /// Show the popup editor as a dialog
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget child,
    VoidCallback? onSave,
    VoidCallback? onCancel,
    String? saveButtonText,
    String? cancelButtonText,
    bool canSave = true,
    List<Widget>? actions,
  }) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    if (isMobile) {
      // Full-screen dialog for mobile
      return Navigator.of(context).push<T>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (context) => PopupEditor(
            title: title,
            child: child,
            onSave: onSave,
            onCancel: onCancel,
            saveButtonText: saveButtonText,
            cancelButtonText: cancelButtonText,
            canSave: canSave,
            actions: actions,
          ),
        ),
      );
    } else {
      // Modal dialog for desktop/tablet
      return showDialog<T>(
        context: context,
        builder: (context) => Dialog(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
            child: PopupEditor(
              title: title,
              child: child,
              onSave: onSave,
              onCancel: onCancel,
              saveButtonText: saveButtonText,
              cancelButtonText: cancelButtonText,
              canSave: canSave,
              actions: actions,
            ),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: onCancel ?? () => Navigator.of(context).pop(),
        ),
        actions: actions,
      ),
      body: child,
      bottomNavigationBar: _buildActionBar(context, theme),
    );
  }

  Widget? _buildActionBar(BuildContext context, ThemeData theme) {
    // Only show action bar if we have save or cancel callbacks
    if (onSave == null && onCancel == null) {
      return null;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (onCancel != null)
            TextButton(
              onPressed: onCancel,
              child: Text(cancelButtonText ?? 'Cancel'),
            ),
          if (onCancel != null && onSave != null) const SizedBox(width: 12),
          if (onSave != null)
            FilledButton(
              onPressed: canSave ? onSave : null,
              child: Text(saveButtonText ?? 'Save'),
            ),
        ],
      ),
    );
  }
}
