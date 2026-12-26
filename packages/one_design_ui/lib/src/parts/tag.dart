import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A word or two about something: its kind, how it stands. It is not pressed;
/// a choice is an `OneChip`.
///
/// A tag is grey, and says what it means in words. [active] it is in the
/// accent, for what goes on now; a [tone] colours it.
///
/// ```dart
/// const OneTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class OneTag extends StatelessWidget {
  /// A tag that says [label].
  const OneTag({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.tone = OneTone.neutral,
    this.style,
  }) : assert(!active || tone == OneTone.neutral, 'a tone has its own colour');

  /// Its words.
  final Widget label;

  /// What stands before them.
  final Widget? icon;

  /// Whether what it says goes on now.
  final bool active;

  /// What it says about its words, in the colour of them and of the piece
  /// under them.
  final OneTone tone;

  /// Its look over [OneThemeData.tagStyle]: the levers, the face, the words,
  /// the icon, the corner and the padding.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(
      context,
      [style, OneTheme.of(context).tagStyle],
      {
        if (active) WidgetState.selected,
        if (tone == OneTone.danger) WidgetState.error,
      },
    );
    final c = part.colors;
    final own = active
        ? part.accent
        : tone == OneTone.neutral
        ? null
        : tone.of(c);
    final ink = part.ink(own ?? c.inkMuted);
    final glyph = icon;
    return part.surface(
      OneFace(
        fill: own == null
            ? part.ground.fillColor(c)
            : own.withValues(alpha: c.isDark ? 0.2 : 0.12),
        radius: 6,
        smooth: OneFace.running,
      ),
      washes: false,
      child: Padding(
        padding: part.padding(
          EdgeInsetsDirectional.fromSTEB(glyph == null ? 7 : 5, 2, 7, 2),
        ),
        child: oneWords(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[glyph, const SizedBox(width: 4)],
              Flexible(child: label),
            ],
          ),
          style: part.text(
            part.theme.textTheme.caption.copyWith(
              fontVariations: const [FontVariation.weight(560)],
            ),
            ink,
          ),
          icon: part.iconInk(ink),
          iconSize: part.look.iconSize ?? 13,
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(EnumProperty<OneTone>('tone', tone))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
