import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/light.dart';
import '../material/surface.dart';
import '../theme/effects.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'light_paint.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one. It
/// is a pane of light with its corners lit, its name and a copy button over it.
/// A line that a change adds is tinted behind a `+`, one it takes away behind a
/// `−`.
///
/// It is set in Azeret Mono, a typeface with letters all as wide, that Hologram
/// brings along: the web has none. [style] and the theme's slot set another.
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap]. A
/// screen reader hears which lines a change adds and takes away. The copy
/// leaves out the numbers, the signs and the lines taken away. Colouring the
/// language is the app's, through [RawCodeLine.span].
///
/// ```dart
/// HologramCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class HologramCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  HologramCodeBlock(
    String code, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.copyLabel,
    this.copiedLabel,
    this.style,
  }) : lines = RawCodeLine.of(code);

  /// [lines] one by one: a change, or lines in their colours.
  const HologramCodeBlock.lines(
    this.lines, {
    super.key,
    this.label,
    this.lineNumbers = false,
    this.wrap = false,
    this.textDirection,
    this.copyable = true,
    this.onCopy,
    this.copyLabel,
    this.copiedLabel,
    this.style,
  });

  /// The lines, in order.
  final List<RawCodeLine> lines;

  /// What the code is: its language, a file's name.
  final String? label;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether a long line goes on under itself instead of scrolling.
  final bool wrap;

  /// Which way the lines run; null: from left to right, as code does. A changed
  /// text that is no code takes its own.
  final TextDirection? textDirection;

  /// Whether it offers a copy.
  final bool copyable;

  /// Told after the code was copied.
  final VoidCallback? onCopy;

  /// The copy button's word; null: `RawWidgetsLocalizations.copyButtonLabel`,
  /// in the reader's language.
  final String? copyLabel;

  /// The copy button's word for a moment after a copy; null:
  /// `RawWidgetsLocalizations.copiedLabel`.
  final String? copiedLabel;

  /// This part's style, over [HologramThemeData.codeBlockStyle]: the pane's,
  /// `edge` its corners' too, `textStyle` and `foreground` the code's.
  ///
  /// Reads only `edge`, `borderRadius`, `foreground`, `textStyle` and
  /// [HologramEffects.asStyle].
  final RawStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = HologramTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final own = hologramOwnEffects(theme, [style, theme.codeBlockStyle], build);
    if (own != null) return own;
    final pane = RawStyleOf([
      style,
      theme.codeBlockStyle,
      theme.cardStyle,
    ], const {});
    final corner = hologramRadiusOf(pane, theme.panelRadius);
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.success : c.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        // By its registered name: with `package:` an app's own family would be
        // looked for in this package too.
        fontFamily: 'packages/$hologramFontPackage/$hologramCodeFontFamily',
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 13.5,
        height: 22 / 13.5,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: layered.foregroundColor ?? c.ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.inkMuted),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      rowColor: (change) => toneOf(change).withValues(alpha: .18),
      signColor: (change) => c.ink,
      builder: (context, details, child) {
        final head = label == null && !copyable
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 10, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label ?? '',
                        style: theme.textTheme.label.copyWith(color: c.ink),
                      ),
                    ),
                    if (copyable)
                      HologramButton(
                        onPressed: details.copy,
                        child: HologramSwap<bool>(
                          value: details.copied,
                          builder: (context, copied) =>
                              Text(copied ? copiedWord : copyWord),
                        ),
                      ),
                  ],
                ),
              );
        return Stack(
          children: [
            HologramSurface(
              kind: HologramSurfaceKind.plane,
              states: {if (details.isFocused) WidgetState.focused},
              color: pane.sideColor,
              effects: pane.effects,
              radius: corner,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ?head,
                  // A long line ends inside the frame's.
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: child,
                  ),
                ],
              ),
            ),
            Positioned.fill(
              child: IgnorePointer(
                child: HologramLightPaint(
                  painter: (canvas, rect, pen) => _lightCorners(
                    canvas,
                    rect,
                    pen,
                    layered.sideColor ?? c.light,
                    corner,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('lines', lines.length))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(FlagProperty('lineNumbers', value: lineNumbers, ifTrue: 'numbered'))
      ..add(FlagProperty('wrap', value: wrap, ifTrue: 'wraps'))
      ..add(
        EnumProperty<TextDirection>(
          'textDirection',
          textDirection,
          defaultValue: null,
        ),
      )
      ..add(FlagProperty('copyable', value: copyable, ifFalse: 'no copy'))
      ..add(ObjectFlagProperty<VoidCallback?>.has('onCopy', onCopy))
      ..add(StringProperty('copyLabel', copyLabel, defaultValue: null))
      ..add(StringProperty('copiedLabel', copiedLabel, defaultValue: null))
      ..add(DiagnosticsProperty<RawStyle>('style', style, defaultValue: null));
  }
}

// The pane's four corners, lit.
void _lightCorners(
  Canvas canvas,
  Rect rect,
  HologramPen pen,
  Color light,
  double radius,
) {
  final r = math.min(radius, rect.shortestSide / 2);
  const arm = 9.0;
  final marks = Path();
  for (final (corner, dx, dy) in [
    (rect.topLeft, 1.0, 1.0),
    (rect.topRight, -1.0, 1.0),
    (rect.bottomRight, -1.0, -1.0),
    (rect.bottomLeft, 1.0, -1.0),
  ]) {
    marks
      ..moveTo(corner.dx, corner.dy + dy * (r + arm))
      ..lineTo(corner.dx, corner.dy + dy * r)
      ..arcToPoint(
        Offset(corner.dx + dx * r, corner.dy),
        radius: Radius.circular(r),
        clockwise: dx == dy,
      )
      ..lineTo(corner.dx + dx * (r + arm), corner.dy);
  }
  pen.line(canvas, marks, light, width: 2);
}
