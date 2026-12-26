import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'fonts.dart';
import 'shared/corners.dart';
import 'shared/glyph_slot.dart';
import 'surface.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([ClayCodeBlock.lines]). It lies in a tray pressed into the page, its name
/// and a copy button over it.
///
/// It is set in Sono, a typeface with letters all as wide, that Clay brings
/// along: the web has none. [style] and the theme's slot set another.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap].
/// A line a change adds or
/// takes away stands on its colour behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [RawCodeLine.span].
///
/// ```dart
/// ClayCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class ClayCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  ClayCodeBlock(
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
  const ClayCodeBlock.lines(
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

  /// This part's style, over [ClayThemeData.codeBlockStyle]: `backgroundColor`
  /// the panel, `textStyle` the code.
  ///
  /// Reads only `backgroundColor` and `textStyle`.
  final ClayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ClayTheme.of(context);
    final c = theme.colors;
    final own = RawStyleOf([
      style,
      ClayTheme.of(context).codeBlockStyle,
    ], const {});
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
        fontFamily: clayRegisteredFamily(clayCodeFontFamily),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        color: c.text,
      ).merge(own.textStyle),
      numberStyle: TextStyle(color: c.textSecondary),
      padding: const EdgeInsets.all(ClaySpacing.regular),
      rowColor: (change) =>
          (change == RawLineChange.added ? c.success : c.danger).withValues(
            alpha: 0.18,
          ),
      signColor: (change) =>
          change == RawLineChange.added ? c.text : c.dangerText,
      builder: (context, details, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || copyable)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                start: ClaySpacing.tight,
                bottom: ClaySpacing.tight,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(label ?? '', style: theme.textTheme.label),
                  ),
                  if (copyable)
                    ClayButton.text(
                      onPressed: details.copy,
                      icon: ClaySwap<bool>(
                        value: details.copied,
                        builder: (context, copied) => copied
                            ? clayGlyph(context, RawGlyph.check)
                            : const SizedBox.shrink(),
                      ),
                      child: ClaySwap<bool>(
                        value: details.copied,
                        builder: (context, copied) =>
                            Text(copied ? copiedWord : copyWord),
                      ),
                    ),
                ],
              ),
            ),
          ClaySurface(
            decoration: ClaySurfaceDecoration.well(
              c,
              color: own.backgroundColor,
              radius: clayCornerBetween(theme, 20),
            ).copyWith(focus: details.isFocused ? 1 : 0),
            clipBehavior: Clip.antiAlias,
            child: child,
          ),
        ],
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback?>.has('onCopy', onCopy))
      ..add(StringProperty('copyLabel', copyLabel, defaultValue: null))
      ..add(StringProperty('copiedLabel', copiedLabel, defaultValue: null))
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
      ..add(DiagnosticsProperty<ClayStyle>('style', style, defaultValue: null));
  }
}
