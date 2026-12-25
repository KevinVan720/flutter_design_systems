import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'fonts.dart';
import 'frames.dart';
import 'knobs.dart';
import 'parts/corners.dart';
import 'parts/style_guard.dart';
import 'press.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([ComicCodeBlock.lines]). It stands in a panel with its name in the caption
/// and a copy button beside it, a line that a change adds or takes away on a
/// tint of its tone behind a `+` or a `−`. Long lines scroll sideways together,
/// by the arrow keys as well, or [wrap]. A screen reader hears which lines a
/// change adds and takes away. The copy leaves out the numbers, the signs and
/// the lines taken away. Colouring the language is the app's, through
/// [RawCodeLine.span].
///
/// ```dart
/// ComicCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class ComicCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  ComicCodeBlock(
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
  const ComicCodeBlock.lines(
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

  /// This part's style, over [ComicComponentThemes.codeBlockStyle]: `fill` the
  /// panel, `edge` its line, `textStyle` the code.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final ComicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = ComicTheme.of(context);
    final c = t.colors;
    final look = comicStyleOf([style, t.components.codeBlockStyle], const {});
    final fill = look.backgroundColor ?? c.card;
    final ink = look.foregroundColor ?? c.text;
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.tones.success : c.tones.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        inherit: false,
        fontFamily: comicFontFamily(comicCodeFontFamily),
        fontFamilyFallback: t.type.body.fontFamilyFallback,
        leadingDistribution: TextLeadingDistribution.even,
        textBaseline: TextBaseline.alphabetic,
        fontSize: 14,
        height: 24 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: ink,
      ).merge(look.textStyle),
      numberStyle: TextStyle(color: c.textSecondary),
      padding: const EdgeInsets.symmetric(
        horizontal: ComicSpace.gap,
        vertical: ComicSpace.near,
      ),
      rowColor: (change) => Color.lerp(fill, toneOf(change), .22),
      signColor: (change) => ink,
      builder: (context, details, child) => ComicHighlight(
        states: {if (details.isFocused) WidgetState.focused},
        shape: comicPartShape(t, look, RawCorner.medium),
        child: ComicPanel(
          bleed: true,
          style: ComicStyle.layered([style, t.components.codeBlockStyle]),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (label != null || copyable)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ComicSpace.close,
                    ComicSpace.close,
                    ComicSpace.close,
                    0,
                  ),
                  child: Row(
                    spacing: ComicSpace.near,
                    children: [
                      Expanded(
                        child: label == null
                            ? const SizedBox()
                            : Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: ComicCaption(Text(label), free: true),
                              ),
                      ),
                      if (copyable)
                        ComicButton.text(
                          size: ComicButtonSize.small,
                          onPressed: details.copy,
                          style: const ComicStyle(
                            padding: WidgetStatePropertyAll(
                              EdgeInsets.symmetric(
                                horizontal: ComicSpace.close,
                              ),
                            ),
                          ),
                          child: ComicSwap<bool>(
                            value: details.copied,
                            builder: (context, copied) =>
                                Text(copied ? copiedWord : copyWord),
                          ),
                        ),
                    ],
                  ),
                ),
              child,
            ],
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
        DiagnosticsProperty<ComicStyle>('style', style, defaultValue: null),
      );
  }
}
