import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// Two panes with a line between them that the user can drag.
///
/// ```dart
/// AntSplitter(
///   initialFraction: 0.3,
///   minFirst: 200,
///   first: const Folders(),
///   second: const Files(),
/// )
/// ```
///
/// {@category Layout}
class AntSplitter extends StatelessWidget {
  /// The panes [first] and [second].
  const AntSplitter({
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

  /// The pane before the line.
  final Widget first;

  /// The pane after the line.
  final Widget second;

  /// Whether the panes are beside each other or one above the other.
  final Axis axis;

  /// The share of the first pane, from 0 to 1. When null, it keeps the share
  /// itself.
  final double? fraction;

  /// The share of the first pane at the start, when [fraction] is null.
  final double initialFraction;

  /// Called with the new share of the first pane while the line is dragged.
  final ValueChanged<double>? onChanged;

  /// The smallest width or height of the first pane.
  final double minFirst;

  /// The smallest width or height of the second pane.
  final double minSecond;

  /// The name of the line for a screen reader.
  final String? semanticLabel;

  /// Its style, over [AntThemeData.splitterStyle].
  ///
  /// Uses only `backgroundColor`, the colour of the line, and `iconColor`, that
  /// of its handle.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final layers = [style, AntTheme.of(context).splitterStyle];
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
      dividerThickness: 2,
      hitExtent: 24,
      dividerBuilder: (context, states, axis) {
        final part = AntPart(context, layers, states);
        final c = part.colors;
        final held = part.isPressed || states.contains(WidgetState.dragged);
        final across = axis == Axis.horizontal;
        return Stack(
          alignment: Alignment.center,
          children: [
            AntSurface(
              face: AntFace(
                fill:
                    part.look.backgroundColor ??
                    (held
                        ? c.primary.bgHover
                        : part.isHovered || part.isFocused
                        ? c.primary.bg
                        : c.fillTertiary),
                radius: 0,
                focus: part.isFocused,
              ),
              child: const SizedBox.expand(),
            ),
            ColoredBox(
              color: part.look.iconColor ?? c.fill,
              child: SizedBox(width: across ? 2 : 20, height: across ? 20 : 2),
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
      ..add(EnumProperty<Axis>('axis', axis))
      ..add(DoubleProperty('fraction', fraction, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}
