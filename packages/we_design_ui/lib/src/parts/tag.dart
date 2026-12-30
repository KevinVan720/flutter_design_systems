import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A short text about something, such as its kind or its status.
///
/// For one that can be pressed or selected, use a [WeChip].
///
/// ```dart
/// const WeTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class WeTag extends StatelessWidget {
  /// A tag with [label].
  const WeTag({
    super.key,
    required this.label,
    this.icon,
    this.tone = WeTone.neutral,
    this.style,
  });

  /// The label.
  final Widget label;

  /// An icon before the label.
  final Widget? icon;

  /// The meaning, which sets the colour.
  final WeTone tone;

  /// Its style, over [WeThemeData.tagStyle].
  ///
  /// Doesn't use `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(
      context,
      [style, WeTheme.of(context).tagStyle],
      {if (tone == WeTone.danger) WidgetState.error},
    );
    final c = part.colors;
    final base = tone == WeTone.success ? const Color(0xFF06AE56) : tone.of(c);
    final ink = part.ink(
      tone == WeTone.neutral
          ? c.inkHalf
          : c.isDark || tone == WeTone.danger
          ? base.withValues(alpha: 0.6)
          : base,
    );
    final glyph = icon;
    return part.surface(
      WeFace(
        fill: tone == WeTone.neutral ? c.fill : base.withValues(alpha: 0.1),
        radius: part.corners.tag,
      ),
      child: Padding(
        padding: part.padding(
          const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        ),
        child: weWords(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[glyph, const SizedBox(width: 4)],
              Flexible(child: label),
            ],
          ),
          style: part.text(part.type.caption, ink),
          icon: part.iconInk(ink),
          iconSize: part.look.iconSize ?? 14,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(EnumProperty<WeTone>('tone', tone))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}
