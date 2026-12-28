import 'dart:async';

import 'package:flutter/material.dart';

import '../domain/work_order.dart';

/// `yyyy-MM-dd`, the form the server reads and writes.
String isoDay(DateTime date) => date.toIso8601String().substring(0, 10);

String money(double amount) => amount.toStringAsFixed(2);

String workOrderError(Object error) {
  // Two lists loaded together report their failures wrapped.
  if (error is ParallelWaitError<Object?, Object?>) {
    final errors = error.errors;
    if (errors is (AsyncError?, AsyncError?)) {
      final cause = (errors.$1 ?? errors.$2)?.error;
      if (cause != null) return workOrderError(cause);
    }
  }
  return error is WorkOrderException ? error.message : 'Something went wrong.';
}

class ErrorLine extends StatelessWidget {
  const ErrorLine(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Text(
      message,
      style: TextStyle(color: Theme.of(context).colorScheme.error),
    ),
  );
}
