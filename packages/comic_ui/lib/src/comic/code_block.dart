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

/// Code to read and to copy: a command, a file, or a change to one, with an
/// optional [label] and a copy button.
///
/// An added line is marked with a `+`, a removed one with a `−`. To colour
/// keywords, give a line a [RawCodeLine.span].
///
/// ```dart
/// ComicCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class ComicCodeBlock extends StatelessWidget {
  /// A block with [code].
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

  /// A block with [lines], such as the changes to a file or lines with colours.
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

  /// A title, such as the language or the name of the file.
  final String? label;

  /// Whether the lines have numbers. They aren't copied.
  final bool lineNumbers;

  /// Whether long lines wrap; when false, they scroll sideways.
  final bool wrap;

  /// The reading direction; left to right when null. Set the app's direction
  /// for a text that isn't code.
  final TextDirection? textDirection;

  /// Whether it has a button that copies the code. Removed lines aren't copied.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the button; "Copy" in the app's language when null.
  final String? copyLabel;

  /// The label for a moment after copying; "Copied" in the app's language when
  /// null.
  final String? copiedLabel;

  /// Its style, over [ComicComponentThemes.codeBlockStyle].
  ///
  /// Doesn't use `padding`.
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
