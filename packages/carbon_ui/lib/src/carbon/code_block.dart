import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'layer.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([CarbonCodeBlock.lines]). It is Carbon's code snippet: a flat
/// layer without corners, set in Plex Mono, the copy button in a square of
/// its own.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap].
/// A line a change adds or
/// takes away stands on its colour behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [RawCodeLine.span].
///
/// ```dart
/// CarbonCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
///
/// {@category Lists and data}
class CarbonCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  CarbonCodeBlock(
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
  const CarbonCodeBlock.lines(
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

  /// This part's style, over [CarbonThemeData.codeBlockStyle]: the panel's
  /// `backgroundColor` and `sideColor`, the code's `textStyle`.
  ///
  /// Reads only `backgroundColor`, `sideColor` and `textStyle`.
  final CarbonStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.carbonTheme;
    final c = t.colors;
    final own = RawStyleOf([
      style,
      context.carbonTheme.codeBlockStyle,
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
      textStyle: t.textTheme.code02
          .copyWith(color: c.textPrimary)
          .merge(own.textStyle),
      numberStyle: TextStyle(color: c.textHelper),
      padding: const EdgeInsets.all(CarbonSpacing.spacing05),
      rowColor: (change) =>
          (change == RawLineChange.added ? c.supportSuccess : c.supportError)
              .withValues(alpha: .16),
      signColor: (change) =>
          change == RawLineChange.added ? c.supportSuccess : c.supportError,
      builder: (context, details, child) => DecoratedBox(
        decoration: BoxDecoration(
          color: own.backgroundColor ?? c.layer01,
          border: own.sideColor == null
              ? null
              : Border.all(color: own.sideColor!),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null || copyable)
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: CarbonSpacing.spacing05,
                      ),
                      child: Text(
                        label ?? '',
                        style: t.textTheme.headingCompact01.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  if (copyable)
                    CarbonIconButton(
                      icon: CarbonSwap<bool>(
                        value: details.copied,
                        builder: (context, copied) => Icon(
                          copied ? CarbonIcons.checkmark : CarbonIcons.copy,
                        ),
                      ),
                      semanticLabel: details.copied ? copiedWord : copyWord,
                      onPressed: details.copy,
                    ),
                ],
              ),
            CarbonFocusBorder(shown: details.isFocused, child: child),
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
        DiagnosticsProperty<CarbonStyle>('style', style, defaultValue: null),
      );
  }
}
