import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// How much of a page is behind the side bar; a [LedgerAppShell] sets it.
class LedgerSideInset extends InheritedWidget {
  /// Tells [child] that the side bar covers [inset] of it.
  const LedgerSideInset({
    required this.inset,
    required super.child,
    this.beside = false,
    super.key,
  });

  /// The width that the side bar covers.
  final double inset;

  /// Whether the page is beside the side bar and not behind it.
  final bool beside;

  /// The width the side bar covers at [context]; 0 for none.
  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LedgerSideInset>()?.inset ?? 0;

  /// Whether [context] has a side bar beside it.
  static bool besideOf(BuildContext context) {
    final side = context.dependOnInheritedWidgetOfExactType<LedgerSideInset>();
    return side != null && (side.beside || side.inset > 0);
  }

  @override
  bool updateShouldNotify(LedgerSideInset oldWidget) =>
      inset != oldWidget.inset || beside != oldWidget.beside;
}

/// As [LedgerSideInset], and keeps menus and popovers off the side bar too.
Widget ledgerBesideSide({required double inset, required Widget child}) =>
    LedgerSideInset(
      inset: inset,
      child: inset == 0
          ? child
          : RawPopoverPadding(
              padding: EdgeInsetsDirectional.only(start: inset),
              child: child,
            ),
    );
