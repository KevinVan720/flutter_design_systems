import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A word or two about something, such as its state. It can't be pressed; for
/// that, use a `HyperChip`.
///
/// ```dart
/// const HyperTag(label: Text('Draft'))
/// ```
///
/// {@category Containers}
class HyperTag extends StatelessWidget {
  /// A tag with [label].
  const HyperTag({
    super.key,
    required this.label,
    this.icon,
    this.tone = HyperTone.neutral,
    this.style,
  });

  /// The label.
  final Widget label;

  /// What is before the label, such as an icon.
  final Widget? icon;

  /// What it means; it decides the colour.
  final HyperTone tone;

  /// Its style, over [HyperThemeData.tagStyle]: the background, the text, the
  /// icon, the corners and the space inside.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(
      context,
      [style, HyperTheme.of(context).tagStyle],
      {if (tone == HyperTone.danger) WidgetState.error},
    );
    final c = part.colors;
    final own = switch (tone) {
      HyperTone.neutral => null,
      HyperTone.accent => part.accent,
      _ => tone.of(c),
    };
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
      ..add(EnumProperty<HyperTone>('tone', tone))
      ..add(
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}
