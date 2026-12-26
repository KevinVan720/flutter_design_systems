import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A word or two about something: its kind, how it stands. It is not pressed;
/// a choice is an `HyperChip`.
///
/// A tag is grey, and says what it means in words. [active] it is in the
/// accent, for what goes on now; a [tone] colours it.
///
/// ```dart
/// const HyperTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class HyperTag extends StatelessWidget {
  /// A tag that says [label].
  const HyperTag({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.tone = HyperTone.neutral,
    this.style,
  }) : assert(
         !active || tone == HyperTone.neutral,
         'a tone has its own colour',
       );

  /// Its words.
  final Widget label;

  /// What stands before them.
  final Widget? icon;

  /// Whether what it says goes on now.
  final bool active;

  /// What it says about its words, in the colour of them and of the piece
  /// under them.
  final HyperTone tone;

  /// Its look over [HyperThemeData.tagStyle]: the levers, the face, the words,
  /// the icon, the corner and the padding.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(
      context,
      [style, HyperTheme.of(context).tagStyle],
      {
        if (active) WidgetState.selected,
        if (tone == HyperTone.danger) WidgetState.error,
      },
    );
    final c = part.colors;
    final own = active
        ? part.accent
        : tone == HyperTone.neutral
        ? null
        : tone.of(c);
    final ink = part.ink(own ?? c.inkMuted);
    final glyph = icon;
    return part.surface(
      HyperFace(
        fill: own == null
            ? part.ground.fillColor(c)
            : own.withValues(alpha: c.isDark ? 0.2 : 0.12),
        radius: 6,
        smooth: HyperFace.soft,
      ),
      washes: false,
      child: Padding(
        padding: part.padding(
          EdgeInsetsDirectional.fromSTEB(glyph == null ? 7 : 5, 2, 7, 2),
        ),
        child: hyperWords(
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
      ..add(EnumProperty<HyperTone>('tone', tone))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
