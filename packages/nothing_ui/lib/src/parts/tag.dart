import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A word or two about something: its kind, how it stands. It is not pressed;
/// a choice is a `NothingChip`.
///
/// A tag is grey, and says what it means in words. [active] it is filled,
/// for what goes on now; a [tone] colours its words.
///
/// ```dart
/// const NothingTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class NothingTag extends StatelessWidget {
  /// A tag that says [label].
  const NothingTag({
    super.key,
    required this.label,
    this.icon,
    this.active = false,
    this.tone = NothingTone.neutral,
    this.style,
  }) : assert(
         !active || tone == NothingTone.neutral,
         'a tone has a colour of its own',
       );

  /// Its words.
  final Widget label;

  /// What stands before them.
  final Widget? icon;

  /// Whether what it says goes on now.
  final bool active;

  /// What it says about its words: their colour, and a red line round what is
  /// wrong.
  final NothingTone tone;

  /// Its look over [NothingThemeData.tagStyle]: the face, the words, the
  /// icon, the corner and the padding.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(
      context,
      [style, NothingTheme.of(context).tagStyle],
      {
        if (active) WidgetState.selected,
        if (tone == NothingTone.danger) WidgetState.error,
      },
    );
    final glyph = icon;
    return part.surface(
      _face(part),
      child: Padding(
        padding: part.padding(
          EdgeInsetsDirectional.fromSTEB(glyph == null ? 10 : 8, 3, 10, 3),
        ),
        child: NothingTurn(
          part: part,
          on: active,
          builder: (context, part, on) {
            final c = part.colors;
            final ink = part.ink(
              tone != NothingTone.neutral
                  ? tone.of(c)
                  : on
                  ? c.onMain
                  : c.ink,
              solid: on,
            );
            return nothingWords(
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (glyph != null) ...[glyph, const SizedBox(width: 5)],
                  Flexible(child: label),
                ],
              ),
              style: part.text(
                part.type.caption.copyWith(
                  fontVariations: const [FontVariation.weight(500)],
                ),
                ink,
              ),
              icon: part.iconInk(ink),
              iconSize: part.look.iconSize ?? 16,
            );
          },
        ),
      ),
    );
  }

  NothingFace _face(NothingPart part) {
    final c = part.colors;
    return NothingFace(
      fill: active ? c.main : c.main.withValues(alpha: 0),
      line: active ? null : c.rim,
      radius: part.corners.control,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(EnumProperty<NothingTone>('tone', tone))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}
