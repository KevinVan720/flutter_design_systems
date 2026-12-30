import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'feedback.dart';
import 'fonts.dart';
import 'lists.dart';
import 'surface.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy, such as a command, a file or a change to one
/// ([BrutalCodeBlock.lines]).
///
/// Lines that a change adds or takes away have a colour and a `+` or a `−`,
/// which a screen reader reads too. Long lines scroll together, or go on below
/// with [wrap]. The copy has no numbers and signs, and none of the lines that
/// were taken away.
///
/// For coloured code, give each line a [RawCodeLine.span].
///
/// ```dart
/// BrutalCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class BrutalCodeBlock extends StatelessWidget {
  /// A block with [code].
  BrutalCodeBlock(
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

  /// A block with single [lines], for a change or for coloured code.
  const BrutalCodeBlock.lines(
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

  /// The lines.
  final List<RawCodeLine> lines;

  /// What the code is, such as its language or the name of the file.
  final String? label;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Whether a long line goes on below instead of scrolling.
  final bool wrap;

  /// The direction of the lines; null is from left to right, as for code. For
  /// other text, give the direction of the page.
  final TextDirection? textDirection;

  /// Whether there is a button to copy the code.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the button; null uses "Copy" in the user's language.
  final String? copyLabel;

  /// The label for a moment after a copy; null uses "Copied" in the user's
  /// language.
  final String? copiedLabel;

  /// Its style, over [BrutalThemeData.codeBlockStyle].
  ///
  /// Uses `backgroundColor`, `foregroundColor`, `sideColor` for the border and
  /// the line below the name, and `textStyle` for the code. Doesn't use
  /// `iconColor`, `padding`, `minimumSize`, `maximumSize`, `fixedSize` and
  /// `motion`.
  final BrutalStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = BrutalTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([style, theme.codeBlockStyle], const {});
    final panel = own.backgroundColor ?? c.surface;
    final ink = own.foregroundColor ?? c.onColor(panel);
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        inherit: false,
        fontFamily: brutalRegisteredFamily(brutalCodeFontFamily),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        leadingDistribution: TextLeadingDistribution.even,
        textBaseline: TextBaseline.alphabetic,
        fontSize: 14,
        height: 24 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: ink,
      ).merge(own.textStyle),
      numberStyle: TextStyle(color: c.textMuted),
      padding: const EdgeInsets.symmetric(
        horizontal: BrutalSpacing.regular,
        vertical: BrutalSpacing.medium,
      ),
      // Flat blocks the code still reads on.
      rowColor: (change) => change == RawLineChange.added
          ? Color.lerp(
              panel,
              BrutalNotice.fillOf(c, BrutalNoticeTone.success),
              .45,
            )
          : Color.lerp(panel, c.danger, .3),
      signColor: (change) => ink,
      builder: (context, details, child) => BrutalSurface(
        clipBehavior: Clip.antiAlias,
        decoration: own.form(
          BrutalSurfaceDecoration(
            fill: panel,
            border: own.side?.color ?? own.sideColor ?? theme.ruleColor,
            foreground: ink,
            focus: theme.focusColor.withValues(
              alpha: details.isFocused ? theme.focusColor.a : 0,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null || copyable) ...[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: BrutalSpacing.regular,
                ),
                child: Row(
                  spacing: BrutalSpacing.regular,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: BrutalSpacing.medium,
                        ),
                        child: Text(
                          theme.letters(
                            label ?? '',
                            locale: Localizations.maybeLocaleOf(context),
                          ),
                          semanticsLabel: label,
                          style: theme.textTheme.caption.copyWith(color: ink),
                        ),
                      ),
                    ),
                    if (copyable)
                      BrutalButton.text(
                        onPressed: details.copy,
                        child: BrutalSwap<bool>(
                          value: details.copied,
                          builder: (context, copied) =>
                              Text(copied ? copiedWord : copyWord),
                        ),
                      ),
                  ],
                ),
              ),
              BrutalRule(color: own.side?.color ?? own.sideColor),
            ],
            child,
          ],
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
        DiagnosticsProperty<BrutalStyle>('style', style, defaultValue: null),
      );
  }
}
