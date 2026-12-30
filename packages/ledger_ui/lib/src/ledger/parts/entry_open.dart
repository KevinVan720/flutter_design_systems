import 'package:flutter/widgets.dart';

/// Tells a text field whether the list it opens is open, for a screen reader.
class LedgerEntryOpen extends InheritedWidget {
  /// Tells the field in [child] that its list is [open].
  const LedgerEntryOpen({required this.open, required super.child, super.key});

  /// Whether the list is open.
  final bool open;

  /// Whether the list at [context] is open; null where there is none.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerEntryOpen>()?.open;

  @override
  bool updateShouldNotify(LedgerEntryOpen oldWidget) => open != oldWidget.open;
}
