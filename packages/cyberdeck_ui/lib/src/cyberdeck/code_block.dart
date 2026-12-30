import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cut.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code with a copy button, such as a command, a key or a file. For a change to
/// a file, use [CyberdeckCodeBlock.lines].
///
/// Long lines scroll sideways, or [wrap]. Copying leaves out line numbers and
/// removed lines. To colour the code, give [RawCodeLine.span].
///
/// ```dart
/// CyberdeckCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class CyberdeckCodeBlock extends StatelessWidget {
  /// A block with [code].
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

  /// A block with [lines], for a change to a file or for coloured code.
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

  /// The lines in their order.
  final List<RawCodeLine> lines;

  /// What the code is, such as its language or the name of a file.
  final String? label;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Whether a long line wraps, in place of scrolling.
  final bool wrap;

  /// The direction of the lines; null is from left to right. Set it for a text
  /// that isn't code.
  final TextDirection? textDirection;

  /// Whether it has a copy button.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null takes
  /// `RawWidgetsLocalizations.copyButtonLabel`, in the app's language.
  final String? copyLabel;

  /// The label of the copy button for a moment after copying; null takes
  /// `RawWidgetsLocalizations.copiedLabel`.
  final String? copiedLabel;

  /// Its style, over [CyberdeckThemeData.codeBlockStyle]. `textStyle` is for
  /// the code. Doesn't use `padding`.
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
            child: cyberdeckRowsPanel(
              context,
              color: fill,
              shape: cyberdeckEdged(
                border,
                layered.side,
                color: layered.sideColor ?? c.edge.withValues(alpha: .7),
                width: theme.stroke,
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
                                size: const Size.square(CyberdeckSpacing.small),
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
