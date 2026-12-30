import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Two panes with a line between them that can be dragged.
///
/// The arrow keys move the line too while it has the focus.
///
/// ```dart
/// WeSplitView(
///   initialFraction: 0.3,
///   minFirst: 160,
///   minSecond: 240,
///   semanticLabel: 'Width of the list',
///   first: const Folders(),
///   second: const Files(),
/// )
/// ```
///
/// {@category Containers}
class WeSplitView extends StatelessWidget {
  /// Two panes, side by side or below each other.
  const WeSplitView({
    super.key,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.fraction,
    this.initialFraction = 0.5,
    this.onChanged,
    this.minFirst = 0,
    this.minSecond = 0,
    this.semanticLabel,
    this.style,
  });

  /// The pane at the start or at the top.
  final Widget first;

  /// The other pane.
  final Widget second;

  /// Whether the panes are side by side or below each other.
  final Axis axis;

  /// The share of the first pane, from 0 to 1; when null, the widget keeps it
  /// itself.
  final double? fraction;

  /// The share of the first pane at the beginning, when [fraction] is null.
  final double initialFraction;

  /// Called with the new share while the line is moved.
  final ValueChanged<double>? onChanged;

  /// The least width or height of the first pane.
  final double minFirst;

  /// The least width or height of the second pane.
  final double minSecond;

  /// The name of the line for a screen reader.
  final String? semanticLabel;

  /// The style of the handle on the line, over [WeThemeData.splitViewStyle].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `borderRadius`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, WeTheme.of(context).splitViewStyle];
    return RawSplitView(
      first: first,
      second: second,
      axis: axis,
      fraction: fraction,
      initialFraction: initialFraction,
      onChanged: onChanged,
      minFirst: minFirst,
      minSecond: minSecond,
      semanticLabel: semanticLabel,
      dividerThickness: 9,
      hitExtent: 24,
      dividerBuilder: (context, states, axis) {
        final part = WePart(context, layers, states);
        final c = part.colors;
        final held = part.isPressed || states.contains(WidgetState.dragged);
        final across = axis == Axis.horizontal;
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: across ? weLine : null,
              height: across ? null : weLine,
              child: ColoredBox(color: c.line, child: const SizedBox.expand()),
            ),
            part.surface(
              WeFace(
                fill: held
                    ? c.inkMuted
                    : part.isHovered
                    ? c.inkFaint
                    : c.inkOff,
                radius: 2,
              ),
              rim: false,
              child: SizedBox(width: across ? 4 : 36, height: across ? 36 : 4),
            ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.horizontal))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
