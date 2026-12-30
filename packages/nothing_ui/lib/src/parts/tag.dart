import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A word or two about something, such as its state. It can't be pressed; for
/// that, use a `NothingChip`.
///
/// ```dart
/// const NothingTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class NothingTag extends StatelessWidget {
  /// A tag with [label].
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

  /// The label.
  final Widget label;

  /// What is before the label, such as an icon.
  final Widget? icon;

  /// Whether it is filled, for something that is going on now.
  final bool active;

  /// What it means. It decides the colour of the text, and an error has a red
  /// outline too.
  final NothingTone tone;

  /// Its style, over [NothingThemeData.tagStyle]: the background, the text, the
  /// icon, the corners and the space inside.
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
