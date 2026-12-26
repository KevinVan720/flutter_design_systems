import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'component_themes.dart';
import 'controls.dart';
import 'frames.dart';
import 'helpers/fonts.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one. It
/// stands in a well, its name and a copy button over it. A line that a change
/// adds is tinted with the accent behind a `+`, one it takes away with the
/// danger colour behind a `−`.
///
/// It is set in Red Hat Mono, a typeface with letters all as wide, that
/// Neumorphism brings along: the web has none. [style] and the theme's slot set
/// another. Long lines scroll sideways together, by the arrow keys as well, or
/// [wrap]. A screen reader hears which lines a change adds and takes away. The
/// copy leaves out the numbers, the signs and the lines taken away. Colouring
/// the language is the app's, through [RawCodeLine.span].
///
/// ```dart
/// NeumorphicCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class NeumorphicCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  NeumorphicCodeBlock(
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
  const NeumorphicCodeBlock.lines(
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

  /// This part's style, over [NeumorphicThemeData.codeBlockStyle]: the well's,
  /// `textStyle` and `foreground` the code's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize`, `textStyle`, `depth`
  /// and `shadows`.
  final NeumorphicStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = NeumorphicTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.pigment : c.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        fontFamily: neumorphicFontFamily('Red Hat Mono'),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: layered.foregroundColor ?? c.text,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.textTertiary),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      rowColor: (change) => toneOf(change).withValues(alpha: .14),
      signColor: (change) =>
          change == RawLineChange.added ? c.pigmentText : c.danger,
      builder: (context, details, child) {
        final head = label == null && !copyable
            ? null
            : Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(label ?? '', style: theme.textTheme.title),
                    ),
                    if (copyable)
                      NeumorphicButton(
                        size: NeumorphicButtonSize.small,
                        onPressed: details.copy,
                        child: NeumorphicSwap<bool>(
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
            NeumorphicSurface(
              cast: NeumorphicSurfaceLevel.well,
              states: {if (details.isFocused) WidgetState.focused},
              style: style,
              themeStyle: theme.codeBlockStyle,
              child: child,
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
        DiagnosticsProperty<NeumorphicStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
