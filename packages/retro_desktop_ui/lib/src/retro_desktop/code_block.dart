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

/// Code that can be read and copied, such as a command, a file or, with
/// [RetroDesktopCodeBlock.lines], a change to one.
///
/// Long lines scroll sideways unless [wrap] is set. For coloured code, give the
/// colours with [RawCodeLine.span].
///
/// ```dart
/// RetroDesktopCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class RetroDesktopCodeBlock extends StatelessWidget {
  /// A block with [code].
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

  /// A block with [lines], for a change or for coloured code.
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

  /// The lines.
  final List<RawCodeLine> lines;

  /// The name above it, such as the language or a file.
  final String? label;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Whether a long line is wrapped and doesn't scroll.
  final bool wrap;

  /// The direction of the lines; null is from left to right. Set it for a text
  /// that isn't code.
  final TextDirection? textDirection;

  /// Whether it has a copy button.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null takes one in the app's language.
  final String? copyLabel;

  /// The label of the copy button after a press; null takes one in the app's
  /// language.
  final String? copiedLabel;

  /// Its style, over [RetroDesktopThemeData.codeBlockTheme]. `textStyle` is
  /// that of the code, the others are for the panel around it.
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
  /// `shape`, `borderRadius`, `corners`, `minimumSize`, `maximumSize`,
  /// `fixedSize` and `textStyle`.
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
