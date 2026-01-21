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
            onSave: onSave,
            onCancel: onCancel,
            saveButtonText: saveButtonText,
            cancelButtonText: cancelButtonText,
            canSave: canSave,
            actions: actions,
            child: child,
          ),
        ),
      );
    } else {
      // Modal dialog for desktop/tablet
      final size = MediaQuery.of(context).size;
      return showDialog<T>(
        context: context,
        builder: (context) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: size.width * 0.8,
              maxHeight: size.height * 0.9,
            ),
            child: PopupEditor(
              title: title,
              onSave: onSave,
              onCancel: onCancel,
              saveButtonText: saveButtonText,
              cancelButtonText: cancelButtonText,
              canSave: canSave,
              actions: actions,
              child: child,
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
      floatingActionButton: onSave != null
          ? FloatingActionButton.extended(
              onPressed: canSave ? onSave : null,
              icon: const Icon(Icons.save),
              label: Text(saveButtonText ?? 'Save'),
              backgroundColor: canSave ? null : theme.disabledColor,
            )
          : null,
      bottomNavigationBar: onCancel != null
          ? _buildCancelBar(context, theme)
          : null,
    );
  }

  Widget _buildCancelBar(BuildContext context, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          TextButton(
            onPressed: onCancel,
            child: Text(cancelButtonText ?? 'Cancel'),
          ),
        ],
      ),
    );
  }
}
