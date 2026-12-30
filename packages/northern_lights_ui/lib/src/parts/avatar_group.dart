import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';
import 'kit.dart';

/// The pictures of several people, each a little over the next, and how many
/// more there are.
///
/// ```dart
/// AuroraAvatarGroup(
///   max: 3,
///   semanticLabel: 'Maya Reed, Sam Okafor and 3 more',
///   children: [
///     for (final person in people) AuroraAvatar(initials: person.initials),
///   ],
/// )
/// ```
///
/// {@category Containers}
class AuroraAvatarGroup extends StatelessWidget {
  /// A row of [children].
  const AuroraAvatarGroup({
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

  /// The width of each.
  final double size;

  /// How much of each is covered by the one before it; null is a seventh of
  /// [size].
  final double? overlap;

  /// The name for a screen reader; null reads each of them.
  final String? semanticLabel;

  /// The style of the one that says how many more there are, as that of an
  /// [AuroraAvatar].
  final AuroraStyle? style;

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
        AuroraAvatar(
          initials: others,
          semanticLabel: others,
          size: size,
          style: style,
        ),
    ];
    // The one on top ends short of the letters of the one under it.
    final step = avatarGroupStep(
      context,
      step: size - (overlap ?? size / 7),
      size: size,
      ring: 0,
      initials: [
        for (final avatar in all.skip(1))
          if (avatar is AuroraAvatar && avatar.image == null)
            (
              avatar.initials,
              auroraAvatarLetters(
                AuroraPart(context, [
                  avatar.style,
                  AuroraTheme.of(context).avatarStyle,
                ], const {}),
                avatar.size,
              ),
            ),
      ],
    );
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
                child: all[i],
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
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
