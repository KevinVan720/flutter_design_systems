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
/// NothingAvatarGroup(
///   max: 3,
///   semanticLabel: 'Maya Reed, Sam Okafor and 3 more',
///   children: [
///     for (final person in people) NothingAvatar(initials: person.initials),
///   ],
/// )
/// ```
///
/// {@category Containers}
class NothingAvatarGroup extends StatelessWidget {
  /// [children] in a row.
  const NothingAvatarGroup({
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

  /// How much of each lies under the one before it; a seventh of [size] when
  /// null.
  final double? overlap;

  /// Who they are, for a screen reader; each says its own when null.
  final String? semanticLabel;

  /// The look of the one that counts the rest, as an [NothingAvatar]'s.
  final NothingStyle? style;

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
        NothingAvatar(
          initials: others,
          semanticLabel: others,
          size: size,
          style: style,
        ),
    ];
    final step = size - (overlap ?? size / 7);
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
