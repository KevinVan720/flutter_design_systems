import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/paint.dart';
import '../../theme.dart';

/// A key of the keyboard, for help texts and lists of shortcuts.
///
/// ```dart
/// Text.rich(TextSpan(children: [
///   const TextSpan(text: 'Press '),
///   WidgetSpan(child: CivicKbd('Enter')),
///   const TextSpan(text: ' to continue.'),
/// ]))
/// ```
class CivicKbd extends StatelessWidget {
  /// The key [label].
  const CivicKbd(this.label, {super.key, this.semanticLabel, this.style})
    : keys = null;

  /// Keys that are pressed together, with a plus between them, such as
  /// `CivicKbd.combination(['Ctrl', 'K'])`.
  const CivicKbd.combination(
    List<String> this.keys, {
    super.key,
    this.semanticLabel,
    this.style,
  }) : label = '';

  /// The name of the key.
  final String label;

  /// The keys that are pressed together, in order.
  final List<String>? keys;

  /// The name for a screen reader, such as "Command" for "⌘"; the names of the
  /// keys when null.
  final String? semanticLabel;

  /// Its style, over [CivicThemeData.kbdStyle].
  ///
  /// Doesn't use `minimumSize`, `maximumSize`, `fixedSize`, `iconSize` and
  /// `shadows`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final keys = this.keys;
    if (keys == null) {
      return Semantics(
        label: semanticLabel ?? label,
        child: ExcludeSemantics(child: _Cap(label, style: style)),
      );
    }
    final t = context.civicTheme;
    final words = context.civicText.bodySmall.copyWith(color: t.textSecondary);
    return Semantics(
      label: semanticLabel ?? keys.join(' + '),
      child: ExcludeSemantics(
        // A shortcut reads as the keyboard writes it, left to right, in
        // every language.
        child: Wrap(
          textDirection: TextDirection.ltr,
          spacing: CivicSpacing.s4,
          runSpacing: CivicSpacing.s4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (i, k) in keys.indexed) ...[
              if (i > 0) Text('+', style: words),
              _Cap(k, style: style),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: ''))
      ..add(IterableProperty<String>('keys', keys, defaultValue: null))
      ..add(StringProperty('semanticLabel', semanticLabel, defaultValue: null))
      ..add(
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}

class _Cap extends StatelessWidget {
  const _Cap(this.label, {this.style});

  final String label;
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final so = RawStyleOf([style, t.kbdStyle], const {});
    const edge = 2.0;
    final cap = Color.lerp(t.surface, t.rule, 0.25)!;
    return CustomPaint(
      painter: CivicSurfacePainter(
        fill: so.backgroundColor ?? cap,
        edgeColor: so.sideColor ?? t.rule,
        edgeHeight: edge,
        press: 0,
        focus: 0,
        focusColor: t.focus,
        barColor: t.focusBar,
        side: so.side,
        shape: civicShape(t, so, RawCorner.small),
        textDirection: Directionality.of(context),
      ),
      child: Padding(
        padding:
            (so.padding(Directionality.of(context)) ??
                    const EdgeInsets.symmetric(
                      horizontal: CivicSpacing.s8,
                      vertical: 2,
                    ))
                .add(const EdgeInsets.only(bottom: edge)),
        child: Text(
          label,
          style: context.civicText.code
              .copyWith(
                fontSize: context.civicText.bodySmall.fontSize,
                height: 1.3,
                color: t.textPrimary,
              )
              .merge(so.textStyle)
              .copyWith(color: so.foregroundColor ?? t.textPrimary),
        ),
      ),
    );
  }
}
