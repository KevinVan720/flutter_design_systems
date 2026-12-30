import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Marks the bar at the bottom of a page or a sheet, so that another one in it
/// is noticed.
class LedgerFooterBand extends InheritedWidget {
  /// Marks [child] as the bar at the bottom.
  const LedgerFooterBand({required super.child, super.key});

  /// Whether [context] is in such a bar.
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<LedgerFooterBand>() != null;

  @override
  bool updateShouldNotify(LedgerFooterBand oldWidget) => false;
}

/// Marks what covers the bottom of a page, so that a toast is shown above it.
class LedgerBottomStand extends StatelessWidget {
  /// Marks [child] as covering the bottom of the page.
  const LedgerBottomStand({required this.child, super.key});

  /// What covers the bottom.
  final Widget child;

  /// How far what covers the bottom of the page at [context] reaches up in
  /// [overlay]; 0 if there is nothing.
  static double reachOf(BuildContext context, RenderBox overlay) {
    var reach = 0.0;
    void visit(Element element) {
      if (element.widget is! LedgerBottomStand) {
        element.visitChildren(visit);
        return;
      }
      final box = element.findRenderObject();
      if (box is RenderBox && box.hasSize) {
        final top = box.localToGlobal(Offset.zero, ancestor: overlay).dy;
        reach = math.max(reach, overlay.size.height - top);
      }
    }

    ModalRoute.of(context)?.subtreeContext?.visitChildElements(visit);
    return reach;
  }

  @override
  Widget build(BuildContext context) => child;
}
