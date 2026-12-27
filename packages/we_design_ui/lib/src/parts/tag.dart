import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A word or two about something: its kind, how it stands. It is not pressed;
/// a choice is a `WeChip`.
///
/// A tag is grey; a [tone] colours its words and, in a tenth of it, its ground.
///
/// ```dart
/// const WeTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class WeTag extends StatelessWidget {
  /// A tag that says [label].
  const WeTag({
    super.key,
    required this.label,
    this.icon,
    this.tone = WeTone.neutral,
    this.style,
  });

  /// Its words.
  final Widget label;

  /// What stands before them.
  final Widget? icon;

  /// What it says about its words, and its colour.
  final WeTone tone;

  /// Its look over [WeThemeData.tagStyle]: the ground, the words, the
  /// icon, the corner and the padding.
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
