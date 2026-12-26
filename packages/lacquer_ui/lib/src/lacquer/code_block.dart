import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'corners.dart';
import 'fonts.dart';
import 'plate.dart';
import 'swap.dart';
import 'theme.dart';
import 'wide_focus.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one. It
/// stands in a sunk panel with a fine line inside its edge, its name and a copy
/// button over it. A line that a change adds is tinted behind a `+`, one it
/// takes away behind a `−`.
///
/// It is set in Courier Prime, a typeface with letters all as wide, that
/// Lacquer brings along: the web has none. [style] and the theme's slot set
/// another. Long lines scroll sideways together, by the arrow keys as well, or
/// [wrap]. A screen reader hears which lines a change adds and takes away. The
/// copy leaves out the numbers, the signs and the lines taken away. Colouring
/// the language is the app's, through [RawCodeLine.span].
///
/// ```dart
/// LacquerCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class LacquerCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  LacquerCodeBlock(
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
  const LacquerCodeBlock.lines(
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

  /// This part's style, over [LacquerThemeData.codeBlockStyle]: `fill` the
  /// panel, `edge` and `side` its line, `borderRadius`, `corners` or `shape`
  /// its outline, `textStyle` and `foreground` the code.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners` and `textStyle`.
  final LacquerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = LacquerTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final shape = lacquerOutline(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final fill = layered.backgroundColor ?? c.sunk;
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
        fontFamily: lacquerCodeFamily,
        package: lacquerFontPackage,
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 15,
        height: 22 / 15,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: layered.foregroundColor ?? c.text,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.textMuted),
      padding: const EdgeInsets.symmetric(
        horizontal: LacquerSpacing.regular,
        vertical: LacquerSpacing.medium,
      ),
      rowColor: (change) => toneOf(change).withValues(alpha: .16),
      signColor: toneOf,
      builder: (context, details, child) {
        final head = label == null && !copyable
            ? null
            : Padding(
                padding: const EdgeInsets.only(bottom: LacquerSpacing.tight),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label ?? '',
                        style: theme.textTheme.label.copyWith(color: c.text),
                      ),
                    ),
                    if (copyable)
                      LacquerButton.text(
                        onPressed: details.copy,
                        child: LacquerSwap<bool>(
                          value: details.copied,
                          builder: (context, copied) =>
                              Text(copied ? copiedWord : copyWord),
                        ),
                      ),
                  ],
                ),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?head,
            LacquerWideFocusLines(
              focused: details.isFocused,
              child: CustomPaint(
                painter: LacquerPlatePainter(
                  LacquerPlate(
                    shape: shape,
                    colors: c,
                    fill: fill,
                    edge: layered.sideColor ?? c.lineStrong,
                    side: layered.side,
                    stroke: theme.stroke,
                    inlay: c.line,
                    inlayInset: theme.metrics.inlayInset,
                  ),
                  Directionality.of(context),
                ),
                child: ClipPath(
                  clipper: ShapeBorderClipper(
                    shape: shape,
                    textDirection: Directionality.of(context),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(
                      theme.metrics.inlayInset + theme.stroke,
                    ),
                    child: child,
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
      ..add(
        DiagnosticsProperty<LacquerStyle>('style', style, defaultValue: null),
      );
  }
}
