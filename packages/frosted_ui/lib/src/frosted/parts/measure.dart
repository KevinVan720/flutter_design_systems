import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

/// The width of a window from which a control is no longer as wide as its
/// column.
const double frostedMeasureFrom = 600;

/// The greatest width of a select or a segmented control from
/// [frostedMeasureFrom] on.
const double frostedControlMeasure = 320;

/// Limits the width of a control in a wide window to [frostedControlMeasure].
/// On a phone it is as wide as its column.
class FrostedControlMeasure extends StatelessWidget {
  /// Limits the width of [child].
  const FrostedControlMeasure({required this.child, super.key});

  /// The control.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < frostedMeasureFrom) return child;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: frostedControlMeasure),
        child: child,
      ),
    );
  }
}

/// Makes a field as wide as its space, or as wide as its content where there is
/// no limit, as in a row. For Frosted's own components.
class FrostedFieldWidth extends SingleChildRenderObjectWidget {
  /// Gives [child] the width of a field.
  const FrostedFieldWidth({required Widget super.child, super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFieldWidth();
}

class _RenderFieldWidth extends RenderProxyBox implements RawPaintsNothing {
  @override
  void performLayout() {
    final child = this.child!;
    if (constraints.hasBoundedWidth) {
      child.layout(constraints, parentUsesSize: true);
    } else {
      final width = child.getMaxIntrinsicWidth(constraints.maxHeight);
      child.layout(constraints.tighten(width: width), parentUsesSize: true);
    }
    size = constraints.constrain(child.size);
  }

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final child = this.child!;
    if (constraints.hasBoundedWidth) return child.getDryLayout(constraints);
    final width = child.getMaxIntrinsicWidth(constraints.maxHeight);
    return constraints.constrain(
      child.getDryLayout(constraints.tighten(width: width)),
    );
  }
}
