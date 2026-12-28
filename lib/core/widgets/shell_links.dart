import 'package:flutter/material.dart';

/// Tab indexes in [HomeShell]. Keep these aligned with that navigation list.
class HomeTab {
  static const dashboard = 0;
  static const reports = 1;
  static const inventory = 2;
  static const contacts = 3;
  static const workOrders = 4;
  static const sales = 6;
  static const purchases = 7;
}

/// Actions the dashboard can run against tabs that are already built.
class ShellLinks {
  VoidCallback? addProduct;
  VoidCallback? newSale;
  VoidCallback? newPurchase;
  VoidCallback? addContact;
  void Function(int index)? selectTab;
}

class ShellLinksScope extends InheritedWidget {
  final ShellLinks links;

  const ShellLinksScope({super.key, required this.links, required super.child});

  static ShellLinks of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<ShellLinksScope>();
    assert(scope != null, 'ShellLinksScope is missing');
    return scope!.links;
  }

  static ShellLinks read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<ShellLinksScope>();
    assert(scope != null, 'ShellLinksScope is missing');
    return scope!.links;
  }

  @override
  bool updateShouldNotify(ShellLinksScope oldWidget) =>
      links != oldWidget.links;
}

/// Publishes [action] on a [ShellLinks] field while this widget is mounted.
class ShellActionRegistration extends StatefulWidget {
  final void Function(ShellLinks links, VoidCallback? action) attach;
  final VoidCallback action;
  final Widget child;

  const ShellActionRegistration({
    super.key,
    required this.attach,
    required this.action,
    required this.child,
  });

  @override
  State<ShellActionRegistration> createState() =>
      _ShellActionRegistrationState();
}

class _ShellActionRegistrationState extends State<ShellActionRegistration> {
  // Kept because the shell can no longer be looked up in dispose.
  late final ShellLinks _links;

  @override
  void initState() {
    super.initState();
    _links = ShellLinksScope.read(context);
    widget.attach(_links, widget.action);
  }

  @override
  void didUpdateWidget(ShellActionRegistration oldWidget) {
    super.didUpdateWidget(oldWidget);
    widget.attach(_links, widget.action);
  }

  @override
  void dispose() {
    widget.attach(_links, null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
