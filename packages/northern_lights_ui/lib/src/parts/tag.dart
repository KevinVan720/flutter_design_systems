import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../light/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A word or two about something: its kind, how it stands. It is not pressed;
/// a choice is an `AuroraChip`.
///
/// A tag is grey, and says what it means in words. [active] it is lit from
/// below, for what goes on now; a [tone] colours its words.
///
/// ```dart
/// const AuroraTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class AuroraTag extends StatelessWidget {
  /// A tag that says [label].
  const AuroraTag({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.tone = AuroraTone.neutral,
    this.style,
  }) : assert(!active || tone == AuroraTone.neutral, 'a tone is not lit');

  /// Its words.
  final Widget label;

  /// What stands before them.
  final Widget? icon;

  /// Whether what it says goes on now.
  final bool active;

  /// What it says about its words: their colour, and a red line round what is
  /// wrong.
  final AuroraTone tone;

  /// Its look over [AuroraThemeData.tagStyle]: the light, the face, the words, the icon, the corner and the
  /// padding.
  final AuroraStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AuroraPart(
      context,
      [style, AuroraTheme.of(context).tagStyle],
      {
        if (active) WidgetState.selected,
        if (tone == AuroraTone.danger) WidgetState.error,
      },
    );
    final c = part.colors;
    final ink = part.ink(
      tone != AuroraTone.neutral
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
          EdgeInsetsDirectional.fromSTEB(glyph == null ? 9 : 7, 4, 9, 4),
        ),
        child: auroraWords(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (glyph != null) ...[glyph, const SizedBox(width: 5)],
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
          iconSize: part.look.iconSize ?? 13,
        ),
      ),
    );
  }

  AuroraFace _face(AuroraPart part) {
    final c = part.colors;
    final face = AuroraFace(
      fill: c.piece,
      hairline: 0.09,
      radius: 8,
      reach: 0,
      edge: tone == AuroraTone.danger ? c.danger : null,
    );
    if (!active) return face;
    if (part.isPlain) return face.copyWith(fill: c.chosen, hairline: 0.14);
    return face.copyWith(
      fill: c.lit,
      hairline: 0.14,
      flare: const AuroraFlare(strength: 0.8, width: 0.8, height: 13),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(EnumProperty<AuroraTone>('tone', tone))
      ..add(
        DiagnosticsProperty<AuroraStyle>('style', style, defaultValue: null),
      );
  }
}
