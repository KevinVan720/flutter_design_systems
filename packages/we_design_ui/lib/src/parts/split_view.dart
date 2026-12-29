import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Two panes with a line between them that is dragged to give one more room.
/// The grip on it is darker while it is held; the arrow keys move it too.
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
  /// [first] and [second] side by side, or one over the other with a vertical
  /// [axis].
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

  /// The pane at the reading start, or at the top.
  final Widget first;

  /// The other pane.
  final Widget second;

  /// Which way the panes lie.
  final Axis axis;

  /// The first pane's share, from 0 to 1; its own state when null.
  final double? fraction;

  /// The first pane's share at first, while it keeps its own state.
  final double initialFraction;

  /// Called with each new share.
  final ValueChanged<double>? onChanged;

  /// The least room of the first pane.
  final double minFirst;

  /// The least room of the second.
  final double minSecond;

  /// What a screen reader calls the line between them.
  final String? semanticLabel;

  /// Its look over [WeThemeData.splitViewStyle]: the grip.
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
