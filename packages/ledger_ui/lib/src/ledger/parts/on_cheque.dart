import 'package:flutter/widgets.dart';

/// Tells fields that they are on a cheque, where the line below them is lighter.
class LedgerOnCheque extends InheritedWidget {
  /// Tells the fields in [child] that they are on a cheque.
  const LedgerOnCheque({required super.child, super.key});

  /// Whether [context] is on a cheque.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerOnCheque>() != null;

  @override
  bool updateShouldNotify(LedgerOnCheque oldWidget) => false;
}
