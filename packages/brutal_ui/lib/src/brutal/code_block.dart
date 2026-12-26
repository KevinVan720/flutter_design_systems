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

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([BrutalCodeBlock.lines]). It stands in the rule, its name and a copy button
/// in a cell over it, a line that a change adds or takes away on a flat block
/// behind a `+` or a `−`. Long lines scroll sideways together, by the arrow
/// keys as well, or [wrap]. A screen reader hears which lines a change adds and
/// takes away. The copy leaves out the numbers, the signs and the lines taken
/// away. Colouring the language is the app's, through [RawCodeLine.span].
///
/// ```dart
/// BrutalCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class BrutalCodeBlock extends StatelessWidget {
  /// [code] as it stands.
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

  /// [lines] one by one: a change, or lines in their colours.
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

  /// This part's style, over [BrutalThemeData.codeBlockStyle]: `fill` the
  /// panel, `edge` its rules, `textStyle` the code.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `textStyle`, `depth`, `shadows`, `backgroundBuilder` and
  /// `foregroundBuilder`.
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
