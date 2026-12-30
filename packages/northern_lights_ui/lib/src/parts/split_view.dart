import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../light/face.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Two panes with a line between them that can be dragged, or moved with the
/// arrow keys.
///
/// ```dart
/// AuroraSplitView(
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
class AuroraSplitView extends StatelessWidget {
  /// The panes [first] and [second], beside each other or, with a vertical
  /// [axis], below each other.
  const AuroraSplitView({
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

  /// The pane at the start, or at the top.
  final Widget first;

  /// The other pane.
  final Widget second;

  /// Whether the panes are beside each other or below each other.
  final Axis axis;

  /// The share of the first pane, from 0 to 1; null lets it keep its own state.
  final double? fraction;

  /// The share of the first pane at first, if you don't give [fraction].
  final double initialFraction;

  /// Called with the new share.
  final ValueChanged<double>? onChanged;

  /// The smallest size of the first pane.
  final double minFirst;

  /// The smallest size of the second pane.
  final double minSecond;

  /// The name of the line for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AuroraThemeData.splitViewStyle]: the background and the
  /// light of the handle.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AuroraTheme.of(context).splitViewStyle];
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
        final part = AuroraPart(context, layers, states);
        final c = part.colors;
        final held = part.isPressed || states.contains(WidgetState.dragged);
        final across = axis == Axis.horizontal;
        return Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: across ? 1 : null,
              height: across ? null : 1,
              child: ColoredBox(color: c.rule, child: const SizedBox.expand()),
            ),
            part.surface(
              AuroraFace(
                fill: held
                    ? (part.isPlain ? c.ink : c.lit)
                    : part.isHovered || part.isFocused
                    ? part.raisedOver
                    : c.raised,
                hairline: held ? 0.3 : 0.16,
                radius: 4.5,
                flare: held
                    ? AuroraFlare(width: 1, height: across ? 26 : 8, white: 0.6)
                    : null,
              ),
              rim: false,
              child: SizedBox(width: across ? 9 : 40, height: across ? 40 : 9),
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
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
