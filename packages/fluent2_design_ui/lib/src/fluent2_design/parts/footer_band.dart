import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawToasterKeepClear;

/// Marks the footer of a page or a sheet, so that an action bar inside it
/// doesn't draw a second background.
class Fluent2FooterBand extends InheritedWidget {
  /// Marks [child] as the footer.
  const Fluent2FooterBand({required super.child, super.key});

  /// Whether [context] is in a footer.
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<Fluent2FooterBand>() != null;

  @override
  bool updateShouldNotify(Fluent2FooterBand oldWidget) => false;
}

/// Marks what stands at the bottom of a page, such as a footer, so that toasts
/// appear above it.
class Fluent2BottomStand extends StatelessWidget {
  /// Marks [child].
  const Fluent2BottomStand({required this.child, super.key});

  /// The footer or the bar.
  final Widget child;

  /// How far such footers reach up from the bottom of [overlay] on the route of
  /// [context]; 0 without one.
  static double reachOf(BuildContext context, RenderBox overlay) {
    var reach = 0.0;
    void visit(Element element) {
      if (element.widget is! Fluent2BottomStand) {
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
  Widget build(BuildContext context) => RawToasterKeepClear(child: child);
}
