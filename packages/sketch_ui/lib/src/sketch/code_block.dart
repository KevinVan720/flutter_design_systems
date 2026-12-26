import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'parts/fonts.dart';
import 'parts/hand_clip.dart';
import 'pencil.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and copy: a command, a key, a file, or a change to one ([SketchCodeBlock.lines]). It is a sheet from a
/// squared pad in a drawn frame, its name in the hand over it beside the copy button.
///
/// It is set in Fantasque Sans Mono, a typeface with letters all as wide, that Sketch brings along: the web has none.
/// [style] and the theme's slot set another.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap]. A line a change adds or takes away is marked over in its colour behind
/// a `+` or a `−`, and a screen reader hears which. The copy leaves out the numbers, the signs and the lines taken away.
/// Colouring the language is the app's, through [RawCodeLine.span].
///
/// ```dart
/// SketchCodeBlock('flutter pub add sketch_ui', label: 'Terminal')
/// ```
///
/// {@category Lists and data}
class SketchCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  SketchCodeBlock(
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
  const SketchCodeBlock.lines(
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

  /// Which way the lines run; null: from left to right, as code does. A changed text that is no code takes its own.
  final TextDirection? textDirection;

  /// Whether it offers a copy.
  final bool copyable;

  /// Told after the code was copied.
  final VoidCallback? onCopy;

  /// The copy button's word; null: `RawWidgetsLocalizations.copyButtonLabel`, in the reader's language.
  final String? copyLabel;

  /// The copy button's word for a moment after a copy; null: `RawWidgetsLocalizations.copiedLabel`.
  final String? copiedLabel;

  /// This part's style, over [SketchThemeData.codeBlockStyle]: `backgroundColor` the sheet, `side` or `sideColor` its
  /// frame, `borderRadius` its corners, `textStyle` the code.
  ///
  /// Reads only `fill`, `edge`, `side`, `borderRadius` and `textStyle`.
  final SketchStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = SketchTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([style, theme.codeBlockStyle], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final radii =
        own.borderRadius ??
        theme.radiiFor(
          const RawCorners.all(RawCorner.medium),
          const Size(320, 160),
        );
    final code = TextStyle(
      fontFamily: sketchRegisteredFamily(sketchCodeFamily),
      fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
      fontSize: 15,
      height: 22 / 15,
      fontWeight: FontWeight.w400,
      color: c.text,
    ).merge(own.textStyle);
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: code,
      numberStyle: TextStyle(color: c.textMuted),
      padding: const EdgeInsets.symmetric(
        horizontal: SketchSpacing.medium,
        vertical: 11,
      ),
      rowColor: (change) =>
          (change == RawLineChange.added ? c.success : c.danger).withValues(
            alpha: 0.2,
          ),
      signColor: (change) => c.text,
      builder: (context, details, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || copyable)
            Padding(
              padding: const EdgeInsets.only(bottom: SketchSpacing.tight),
              child: Row(
                children: [
                  Expanded(
                    child: Text(label ?? '', style: theme.textTheme.label),
                  ),
                  if (copyable)
                    SketchButton.text(
                      onPressed: details.copy,
                      icon: SketchSwap<bool>(
                        value: details.copied,
                        builder: (context, copied) =>
                            Icon(copied ? SketchIcons.check : SketchIcons.copy),
                      ),
                      child: SketchSwap<bool>(
                        value: details.copied,
                        builder: (context, copied) =>
                            Text(copied ? copiedWord : copyWord),
                      ),
                    ),
                ],
              ),
            ),
          SketchFrame(
            seed: 0x636f,
            decoration: SketchDecoration(
              fill: own.backgroundColor ?? c.surface,
              edge: details.isFocused
                  ? c.accent
                  : own.side?.color ?? own.sideColor ?? c.pencil,
              emphasis: details.isFocused ? 1 : 0,
              stroke: own.side?.width ?? 1.5,
              radii: radii,
            ),
            child: SketchHandClip(
              seed: 0x636f,
              radii: radii,
              inset: 1,
              child: CustomPaint(
                painter: _SquaredPaper(
                  c.hairline.withValues(alpha: c.hairline.a * 0.45),
                  MediaQuery.textScalerOf(context).scale(11),
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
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
        DiagnosticsProperty<SketchStyle>('style', style, defaultValue: null),
      );
  }
}

// A pad's printed squares, two to a line of the code: printed, so ruled and not drawn.
class _SquaredPaper extends CustomPainter {
  const _SquaredPaper(this.color, this.square);

  final Color color;
  final double square;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = color
      ..strokeWidth = 1;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    for (var y = square; y < size.height; y += square) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    for (var x = square; x < size.width; x += square) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SquaredPaper old) =>
      old.color != color || old.square != square;
}
