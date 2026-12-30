import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

/// Calls [onHeight] when the height of its child changes. For Frosted's own
/// components.
class FrostedReportHeight extends SingleChildRenderObjectWidget {
  /// Calls [onHeight] with the height of its child.
  const FrostedReportHeight({
    required this.onHeight,
    required super.child,
    super.key,
  });

  /// Called with the height.
  final ValueChanged<double> onHeight;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportHeight(onHeight);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderReportHeight).onHeight = onHeight;
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      ObjectFlagProperty<ValueChanged<double>>.has('onHeight', onHeight),
    );
  }
}

class _RenderReportHeight extends RenderProxyBox implements RawPaintsNothing {
  _RenderReportHeight(this.onHeight);

  ValueChanged<double> onHeight;
  double? _reported;

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _reported) return;
    _reported = height;
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeight(height);
    });
  }
}
