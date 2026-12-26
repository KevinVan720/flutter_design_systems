import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([CyberdeckCodeBlock.lines]). It stands in a cut panel with the frame's
/// clamps, its name and a copy button over it, a line that a change adds or
/// takes away on a tint of its tone behind a `+` or a `−`. Long lines scroll
/// sideways together, by the arrow keys as well, or [wrap]. A screen reader
/// hears which lines a change adds and takes away. The copy leaves out the
/// numbers, the signs and the lines taken away. Colouring the language is the
/// app's, through [RawCodeLine.span].
///
/// ```dart
/// CyberdeckCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class CyberdeckCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  CyberdeckCodeBlock(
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
  const CyberdeckCodeBlock.lines(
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

  /// Which way the lines run; null: from left to right, as code does. Give the
  /// reader's direction to words that are no code, such as a changed text.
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

  /// This part's style, over [CyberdeckThemeData.codeBlockStyle]: `fill` the
  /// panel, `edge` its line, `textStyle` the code.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final CyberdeckStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CyberdeckTheme.of(context);
    final c = theme.colors;
    final direction = Directionality.of(context);
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final fill = layered.backgroundColor ?? c.surface;
    final ink = layered.foregroundColor ?? c.text;
    final border = cyberdeckBorder(
      theme,
      RawCorner.medium,
      corners: layered.corners,
      shape: layered.shape,
      borderRadius: layered.borderRadius,
    );
    final mono = theme.textTheme.mono;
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
        inherit: false,
        fontFamily: mono.fontFamily,
        fontFamilyFallback: mono.fontFamilyFallback,
        fontFeatures: mono.fontFeatures,
        leadingDistribution: mono.leadingDistribution,
        textBaseline: mono.textBaseline,
        fontSize: mono.fontSize,
        height: 22 / 13.5,
        color: ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.textMuted),
      padding: const EdgeInsets.symmetric(
        horizontal: CyberdeckSpacing.regular,
        vertical: CyberdeckSpacing.medium,
      ),
      rowColor: (change) => Color.lerp(fill, toneOf(change), .16),
      signColor: toneOf,
      builder: (context, details, child) => CyberdeckPips(
        shown: details.isFocused,
        color: c.focus,
        border: border,
        spec: const CyberdeckPipSpec.cut(4),
        child: cyberdeckSized(
          layered,
          CustomPaint(
            foregroundPainter: theme.effects.frameBrackets
                ? CyberdeckCornerClampsPainter(
                    border: border,
                    color: cyberdeckRailColor(c),
                    direction: direction,
                    strokeWidth: 2.5,
                    wing: 10,
                    inset: 1,
                  )
                : null,
            child: ClipPath(
              clipper: ShapeBorderClipper(
                shape: border,
                textDirection: direction,
              ),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  color: fill,
                  shape: cyberdeckEdged(
                    border,
                    layered.side,
                    color: layered.sideColor ?? c.edge.withValues(alpha: .7),
                    width: theme.stroke,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (label != null || copyable)
                      DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: c.rule,
                              width: theme.stroke,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: CyberdeckSpacing.regular,
                            end: CyberdeckSpacing.small,
                          ),
                          child: Row(
                            spacing: CyberdeckSpacing.small,
                            children: [
                              if (label != null)
                                CustomPaint(
                                  size: const Size.square(
                                    CyberdeckSpacing.small,
                                  ),
                                  painter: _Diamond(cyberdeckRailColor(c)),
                                ),
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: CyberdeckSpacing.small,
                                  ),
                                  child: Text(
                                    label ?? '',
                                    style: mono.copyWith(color: c.textMuted),
                                  ),
                                ),
                              ),
                              if (copyable)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: CyberdeckSpacing.tight,
                                  ),
                                  child: CyberdeckButton.text(
                                    onPressed: details.copy,
                                    style: CyberdeckStyle(
                                      // As wide as its word, which so ends where
                                      // the name begins on the other side.
                                      minimumSize: WidgetStatePropertyAll(
                                        Size(0, theme.controlHeight),
                                      ),
                                      padding: const WidgetStatePropertyAll(
                                        EdgeInsets.symmetric(
                                          horizontal: CyberdeckSpacing.small,
                                        ),
                                      ),
                                    ),
                                    child: CyberdeckSwap<bool>(
                                      value: details.copied,
                                      builder: (context, copied) =>
                                          Text(copied ? copiedWord : copyWord),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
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
        DiagnosticsProperty<CyberdeckStyle>('style', style, defaultValue: null),
      );
  }
}

class _Diamond extends CustomPainter {
  const _Diamond(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => paintCyberdeckDiamond(
    canvas,
    size.center(Offset.zero),
    size.shortestSide * .4,
    Paint()..color = color,
  );

  @override
  bool shouldRepaint(_Diamond old) => old.color != color;
}
