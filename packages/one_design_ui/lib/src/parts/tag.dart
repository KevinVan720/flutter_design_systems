import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A word or two about something, such as its state. It can't be pressed; for
/// that, use a `OneChip`.
///
/// ```dart
/// const OneTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class OneTag extends StatelessWidget {
  /// A tag with [label].
  const OneTag({
    super.key,
    required this.label,
    this.icon,
    this.tone = OneTone.neutral,
    this.style,
  });

  /// The label.
  final Widget label;

  /// What is before the label, such as an icon.
  final Widget? icon;

  /// What it means; it decides the colour.
  final OneTone tone;

  /// Its style, over [OneThemeData.tagStyle]: the background, the text, the
  /// icon, the corners and the space inside.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(
      context,
      [style, OneTheme.of(context).tagStyle],
      {if (tone == OneTone.danger) WidgetState.error},
    );
    final c = part.colors;
    final own = switch (tone) {
      OneTone.neutral => null,
      OneTone.accent => part.accent,
      _ => tone.of(c),
    };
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
              fontVariations: const [FontVariation.weight(600)],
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
      ..add(EnumProperty<OneTone>('tone', tone))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
  }
}
