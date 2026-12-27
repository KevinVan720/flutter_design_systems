import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import 'kit.dart';

/// People who belong together: their avatars, one a little over the next, and
/// how many more there are.
///
/// ```dart
/// OneAvatarGroup(
///   max: 3,
///   semanticLabel: 'Maya Reed, Sam Okafor and 3 more',
///   children: [
///     for (final person in people) OneAvatar(initials: person.initials),
///   ],
/// )
/// ```
///
/// {@category Containers}
class OneAvatarGroup extends StatelessWidget {
  /// [children] in a row.
  const OneAvatarGroup({
    super.key,
    required this.children,
    this.max,
    this.size = 36,
    this.overlap,
    this.semanticLabel,
    this.style,
  }) : assert(max == null || max > 0),
       assert(overlap == null || overlap >= 0 && overlap < size);

  /// The avatars; each is [size] wide, whatever its own size.
  final List<Widget> children;

  /// The most that are shown; the rest are counted in one more. All when
  /// null.
  final int? max;

  /// How wide each is.
  final double size;

  /// How much of each lies under the one before it. When null a seventh of
  /// [size], and less for all of them where that would cover the initials of an
  /// [OneAvatar].
  final double? overlap;

  /// Who they are, for a screen reader; each says its own when null.
  final String? semanticLabel;

  /// The look of the one that counts the rest, as an [OneAvatar]'s.
  final OneStyle? style;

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
        OneAvatar(initials: others, semanticLabel: others, style: style),
    ];
    final wide = OneAvatar.sizeAt(context, size);
    // The letters keep a point to the gap round the one before them.
    final step = avatarGroupStep(
      context,
      step: wide - (overlap ?? size / 7) * wide / size,
      size: wide,
      ring: wide * _gap,
      initials: [
        if (overlap == null)
          for (final avatar in all.skip(1).whereType<OneAvatar>())
            if (avatar.image == null)
              (avatar.initials, oneAvatarLetters(context, avatar, wide)),
      ],
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: oneAvatarsOf(
        size,
        child: SizedBox(
          height: wide,
          width: wide + step * math.max(0, all.length - 1),
          child: Stack(
            children: [
              // The first lies over the second, with a thin gap round it that
              // shows what they stand on.
              for (var i = all.length - 1; i >= 0; i--)
                PositionedDirectional(
                  start: step * i,
                  top: 0,
                  width: wide,
                  height: wide,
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
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}

// An avatar without the piece that the one [step] before it takes.
// How wide the gap round an avatar is, as a part of its width.
const double _gap = 1 / 18;

class _BesideClipper extends CustomClipper<Path> {
  const _BesideClipper(this.step, this.direction);

  final double step;
  final TextDirection direction;

  @override
  Path getClip(Size size) {
    final gap = size.width * _gap;
    final before = direction == TextDirection.ltr ? -step : step;
    return Path()
      ..fillType = PathFillType.evenOdd
      ..addRect((Offset.zero & size).inflate(size.width))
      ..addOval((Offset(before, 0) & size).inflate(gap));
  }

  @override
  bool shouldReclip(_BesideClipper old) =>
      step != old.step || direction != old.direction;
}
