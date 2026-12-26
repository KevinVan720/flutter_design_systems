import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'acts.dart';
import 'component_themes.dart';
import 'frames.dart';
import 'press.dart';
import 'show.dart';
import 'theme.dart';
import 'tokens.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([RetroDesktopCodeBlock.lines]). A well of paper in a raised panel, its name
/// and a copy button on the panel, a line that a change adds or takes away on a
/// tint behind a `+` or a `−`. Long lines scroll sideways together, by the
/// arrow keys as well, or [wrap]. A screen reader hears which lines a change
/// adds and takes away. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [RawCodeLine.span].
///
/// ```dart
/// RetroDesktopCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class RetroDesktopCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  RetroDesktopCodeBlock(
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
  const RetroDesktopCodeBlock.lines(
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

  /// This part's style, over [RetroDesktopThemeData.codeBlockTheme]: `fill`,
  /// `edge` and the corners are the panel's, `textStyle` the code's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `minimumSize`, `maximumSize`, `fixedSize` and `textStyle`.
  final RetroDesktopStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = RetroDesktopTheme.of(context);
    final c = t.colors;
    final layers = [style, t.codeBlockTheme];
    final ink =
        RetroDesktopStyle.first(layers, (s) => s.foregroundColor, const {}) ??
        c.text;
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.highlight : c.illustration.stop;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: t.textTheme
          .mono(14, 20, color: ink)
          .merge(RetroDesktopStyle.first(layers, (s) => s.textStyle, const {})),
      numberStyle: TextStyle(color: c.textSecondary),
      padding: const EdgeInsets.symmetric(
        horizontal: RetroDesktopSpacing.s10,
        vertical: RetroDesktopSpacing.s8,
      ),
      rowColor: (change) => Color.lerp(c.paper, toneOf(change), .24),
      signColor: (change) => ink,
      builder: (context, details, child) => RetroDesktopSurface(
        style: RetroDesktopStyle.layered(layers),
        padding: const EdgeInsets.all(RetroDesktopSpacing.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: RetroDesktopSpacing.s8,
          children: [
            if (label != null || copyable)
              Row(
                spacing: RetroDesktopSpacing.s8,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: RetroDesktopSpacing.s4,
                      ),
                      child: Text(label ?? '', style: t.textTheme.small),
                    ),
                  ),
                  if (copyable)
                    RetroDesktopButton(
                      Text(details.copied ? copiedWord : copyWord),
                      size: RetroDesktopButtonSize.small,
                      onPressed: details.copy,
                    ),
                ],
              ),
            RetroDesktopHighlight(
              shape: t.shapes.medium,
              focused: details.isFocused,
              child: RetroDesktopWell(child: child),
            ),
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
        DiagnosticsProperty<RetroDesktopStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
