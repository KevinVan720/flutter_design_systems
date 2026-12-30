import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/ground.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';

/// The pictures of several people, each a little over the next, and how many
/// more there are.
///
/// ```dart
/// HyperAvatarGroup(
///   max: 3,
///   semanticLabel: 'Maya Reed, Sam Okafor and 3 more',
///   children: [
///     for (final person in people) HyperAvatar(initials: person.initials),
///   ],
/// )
/// ```
///
/// {@category Containers}
class HyperAvatarGroup extends StatelessWidget {
  /// A row of [children].
  const HyperAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.size = 36,
    this.overlap,
    this.semanticLabel,
    this.style,
  }) : assert(max == null || max > 0),
       assert(overlap == null || overlap >= 0 && overlap < size);

  /// The pictures, each [size] wide.
  final List<Widget> children;

  /// How many are shown; a last one says how many more there are. Null shows
  /// all.
  final int? max;

  /// The width of each. It grows with the text size.
  final double size;

  /// How much of each is covered by the one before it; null is a seventh of
  /// [size].
  final double? overlap;

  /// The name for a screen reader; null reads each of them.
  final String? semanticLabel;

  /// The style of the one that says how many more there are, as that of a
  /// [HyperAvatar].
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final c = HyperTheme.of(context).colors;
    final most = max;
    final shown = most == null || children.length <= most
        ? children
        : children.sublist(0, most);
    final rest = children.length - shown.length;
    final others =
        '+${RawWidgetsLocalizations.of(context).formatDecimal(rest)}';
    final all = [
      ...shown,
      if (rest > 0)
        HyperAvatar(
          initials: others,
          semanticLabel: others,
          size: size,
          // Not a person: grey, unless the app gives them all a colour.
          style: (style ?? const HyperStyle()).merge(
            HyperStyle(
              backgroundColor: WidgetStatePropertyAll(
                HyperGround.of(context).fillColor(c),
              ),
              foregroundColor: WidgetStatePropertyAll(c.inkMuted),
            ),
          ),
        ),
    ];
    final side = hyperGrown(context, size);
    final step = side - hyperGrown(context, overlap ?? size / 7);
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: side,
        width: side + step * math.max(0, all.length - 1),
        child: Stack(
          children: [
            // The first lies over the second.
            for (var i = all.length - 1; i >= 0; i--)
              PositionedDirectional(
                start: step * i,
                top: 0,
                width: side,
                height: side,
                child: i == 0
                    ? all[i]
                    : ClipPath(
                        clipper: _BesideClipper(
                          step,
                          Directionality.of(context),
                        ),
                        child: all[i],
                      ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 36.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

// How wide the gap round an avatar is, as a part of its width.
const double _gap = 1 / 18;

// An avatar without the piece that the one [step] before it takes.
class _BesideClipper extends CustomClipper<Path> {
  const _BesideClipper(this.step, this.direction);

  final double step;
  final TextDirection direction;

  @override
  Path getClip(Size size) {
    final before = direction == TextDirection.ltr ? -step : step;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(size.width))
      ..addOval((Offset(before, 0) & size).inflate(size.width * _gap));
  }

  @override
  bool shouldReclip(_BesideClipper old) =>
      step != old.step || direction != old.direction;
}
