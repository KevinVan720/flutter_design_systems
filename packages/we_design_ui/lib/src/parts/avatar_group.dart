import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';

/// People who belong together: their avatars, one a little over the next, and
/// how many more there are. A thin gap round each shows what lies behind them.
///
/// ```dart
/// WeAvatarGroup(
///   max: 3,
///   semanticLabel: 'Maya Reed, Sam Okafor and 3 more',
///   children: [
///     for (final person in people) WeAvatar(initials: person.initials),
///   ],
/// )
/// ```
///
/// {@category Containers}
class WeAvatarGroup extends StatelessWidget {
  /// [children] in a row.
  const WeAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.size = 36,
    this.overlap,
    this.semanticLabel,
    this.style,
  }) : assert(max == null || max > 0),
       assert(overlap == null || overlap >= 0 && overlap < size);

  /// The avatars, each [size] wide.
  final List<Widget> children;

  /// The most that are shown; the rest are counted in one more. All when
  /// null.
  final int? max;

  /// How wide each is.
  final double size;

  /// How much of each lies under the one before it. When null a seventh of
  /// [size], and less for all of them where that would cover the initials of a
  /// [WeAvatar].
  final double? overlap;

  /// Who they are, for a screen reader; each says its own when null.
  final String? semanticLabel;

  /// The look of the one that counts the rest, as a [WeAvatar]'s.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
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
        WeAvatar(
          initials: others,
          semanticLabel: others,
          size: size,
          style: style,
        ),
    ];
    final part = WePart(context, [
      style,
      WeTheme.of(context).avatarStyle,
    ], const {});
    // The letters keep one pixel to the gap before them.
    double under() {
      var most = size / 7;
      for (final avatar in all.skip(1).whereType<WeAvatar>()) {
        final letters = weInitialsWidth(context, avatar);
        most = math.min(most, (size - letters) / 2 - _gap - 1);
      }
      return math.max(-_gap, most);
    }

    final step = size - (overlap ?? under());
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: SizedBox(
        height: size,
        width: size + step * math.max(0, all.length - 1),
        child: Stack(
          children: [
            // The first lies over the second.
            for (var i = all.length - 1; i >= 0; i--)
              PositionedDirectional(
                start: step * i,
                top: 0,
                width: size,
                height: size,
                child: i == 0
                    ? all[i]
                    : ClipPath(
                        clipper: _Before(
                          step: part.direction == TextDirection.ltr
                              ? -step
                              : step,
                          corner:
                              part.look.borderRadius?.resolve(part.direction) ??
                              BorderRadius.circular(part.corners.tag),
                        ),
                        child: all[i],
                      ),
              ),
          ],
        ),
      ),
    );
  }

  // How wide what lies behind shows between two.
  static const double _gap = 2;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('max', max, defaultValue: null))
      ..add(DoubleProperty('size', size, defaultValue: 36.0))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

// Leaves out the avatar before, [step] to the side, and the gap round it.
class _Before extends CustomClipper<Path> {
  const _Before({required this.step, required this.corner});

  final double step;

  // The avatars' corners.
  final BorderRadius corner;

  @override
  Path getClip(Size size) {
    const gap = WeAvatarGroup._gap;
    final before = (Offset(step, 0) & size).inflate(gap);
    return Path()
      ..fillType = PathFillType.evenOdd
      // The dot of someone active stands a little out of the square.
      ..addRect((Offset.zero & size).inflate(size.longestSide))
      ..addRRect((corner + BorderRadius.circular(gap)).toRRect(before));
  }

  @override
  bool shouldReclip(_Before old) => old.step != step || old.corner != corner;
}
