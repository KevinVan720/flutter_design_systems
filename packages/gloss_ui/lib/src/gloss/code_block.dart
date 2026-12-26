import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'fonts.dart';
import 'surface.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([GlossCodeBlock.lines]). It stands in a well with its name and a copy
/// button along the top, a line that a change adds under a jade glaze behind a
/// `+`, one it takes away under a ruby one behind a `−`. Long lines scroll
/// sideways together, by the arrow keys as well, or [wrap]. A screen reader
/// hears which lines a change adds and takes away. The copy leaves out the
/// numbers, the signs and the lines taken away. Colouring the language is the
/// app's, through [RawCodeLine.span].
///
/// ```dart
/// GlossCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class GlossCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  GlossCodeBlock(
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
  const GlossCodeBlock.lines(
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

  /// This part's style, over [GlossThemeData.codeBlockStyle]: the well's,
  /// `textStyle` the code's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth`, `shadows` and `textStyle`.
  final GlossStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = GlossTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final direction = Directionality.of(context);
    final radius = theme.shapeScheme.corners.radius(RawCorner.medium);
    final well = glossStyledDecoration(
      GlossSurfaceDecoration.well(c, radius: radius),
      theme,
      layered,
      direction,
      step: RawCorner.medium,
    );
    final ink = layered.foregroundColor ?? c.text;
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.jadeText : c.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        inherit: false,
        fontFamily: glossRegisteredFamily(glossCodeFontFamily),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        leadingDistribution: TextLeadingDistribution.even,
        textBaseline: TextBaseline.alphabetic,
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.textSecondary),
      padding: const EdgeInsets.symmetric(
        horizontal: GlossSpacing.regular,
        vertical: GlossSpacing.medium,
      ),
      rowColor: (change) => toneOf(change).withValues(alpha: .14),
      signColor: toneOf,
      builder: (context, details, child) => GlossSurface(
        decoration: well.copyWith(
          focus: glossFocusOf(c, focused: details.isFocused),
        ),
        child: GlossGroundScope(
          ground: GlossGround.well,
          child: ClipRRect(
            borderRadius: well.corners ?? BorderRadius.circular(radius),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label != null || copyable)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.hairline)),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: GlossSpacing.regular,
                        end: GlossSpacing.small,
                      ),
                      child: Row(
                        spacing: GlossSpacing.small,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: GlossSpacing.small,
                              ),
                              child: Text(
                                label ?? '',
                                style: theme.textTheme.secondary,
                              ),
                            ),
                          ),
                          if (copyable)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: GlossSpacing.tight,
                              ),
                              child: GlossButton.text(
                                onPressed: details.copy,
                                style: const GlossStyle(
                                  padding: WidgetStatePropertyAll(
                                    EdgeInsets.symmetric(
                                      horizontal: GlossSpacing.small,
                                    ),
                                  ),
                                ),
                                child: GlossSwap<bool>(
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
        DiagnosticsProperty<GlossStyle>('style', style, defaultValue: null),
      );
  }
}
