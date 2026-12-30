import 'package:flutter/widgets.dart';

/// Gives what is below it the layout of a phone, as in a narrow column of a
/// desktop.
///
/// [LedgerLayout.isWide] is false in it.
class LedgerNarrowScope extends InheritedWidget {
  /// Gives [child] the layout of a phone.
  const LedgerNarrowScope({required super.child, super.key});

  /// Whether [context] is in one.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LedgerNarrowScope>() != null;

  @override
  bool updateShouldNotify(LedgerNarrowScope oldWidget) => false;
}

/// Lets buttons take the whole width of a dialog or a sheet.
///
/// [LedgerLayout.keepsMeasure] is false in it.
class LedgerCardActsScope extends InheritedWidget {
  /// Lets the buttons in [child] take the whole width.
  const LedgerCardActsScope({required super.child, super.key});

  /// Whether [context] is in one.
  static bool isIn(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LedgerCardActsScope>() != null;

  @override
  bool updateShouldNotify(LedgerCardActsScope oldWidget) => false;
}
