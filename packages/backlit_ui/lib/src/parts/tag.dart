import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A word or two about something: its kind, how it stands. It is not pressed;
/// a choice is an `BacklitChip`.
///
/// A tag is grey, and says what it means in words. [active] it is lit from
/// below, for what goes on now; a [tone] colours its words.
///
/// ```dart
/// const BacklitTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class BacklitTag extends StatelessWidget {
  /// A tag that says [label].
  const BacklitTag({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.tone = BacklitTone.neutral,
    this.style,
  }) : assert(!active || tone == BacklitTone.neutral, 'a tone is not lit');

  /// Its words.
  final Widget label;

  /// What stands before them.
  final Widget? icon;

  /// Whether what it says goes on now.
  final bool active;

  /// What it says about its words: their colour, and a red line round what is
  /// wrong.
  final BacklitTone tone;

  /// Its look over [BacklitThemeData.tagStyle]: the light, the face, the words, the icon, the corner and the
  /// padding.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(
      context,
      [style, BacklitTheme.of(context).tagStyle],
      {
        if (active) WidgetState.selected,
        if (tone == BacklitTone.danger) WidgetState.error,
      },
    );
    final c = part.colors;
    final ink = part.ink(
      tone != BacklitTone.neutral
          ? tone.of(c)
          : active
          ? c.ink
          : c.inkMuted,
    );
    final glyph = icon;
    return part.surface(
      _face(part),
      child: Padding(
        padding: part.padding(
          EdgeInsetsDirectional.fromSTEB(glyph == null ? 12 : 9, 5, 12, 5),
        ),
        child: backlitWords(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[glyph, const SizedBox(width: 6)],
              Flexible(child: label),
            ],
          ),
          style: part.text(
            part.theme.textTheme.caption.copyWith(
              fontVariations: const [FontVariation.weight(500)],
            ),
            ink,
          ),
          icon: part.iconInk(ink),
          iconSize: part.look.iconSize ?? 14,
        ),
      ),
    );
  }

  BacklitFace _face(BacklitPart part) {
    final c = part.colors;
    return BacklitFace(
      fill: c.raised,
      radius: 14,
      gap: 5,
      touch: 0,
      lamp: active && !part.isPlain
          ? const BacklitLamp(power: 0.2, gap: 5)
          : null,
      edge: tone == BacklitTone.danger
          ? c.danger
          : active && part.isPlain
          ? c.ink
          : null,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(EnumProperty<BacklitTone>('tone', tone))
      ..add(
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}
