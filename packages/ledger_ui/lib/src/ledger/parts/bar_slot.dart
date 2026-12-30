import 'package:flutter/widgets.dart';

/// Where a [LedgerTopBar] is shown.
enum LedgerBarSlot {
  /// Above the page on a phone, where it stays.
  strip,

  /// At the top of the page, where it scrolls away.
  masthead,
}

/// Tells a [LedgerTopBar] where it is; [LedgerScreen] sets it.
class LedgerBarSlotScope extends InheritedWidget {
  /// Tells [child] that it is at [slot].
  const LedgerBarSlotScope({
    required this.slot,
    required super.child,
    super.key,
  });

  /// Where the bar is.
  final LedgerBarSlot slot;

  /// The place at [context]; null outside a [LedgerScreen].
  static LedgerBarSlot? of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LedgerBarSlotScope>()?.slot;

  @override
  bool updateShouldNotify(LedgerBarSlotScope oldWidget) =>
      slot != oldWidget.slot;
}
