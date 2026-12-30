import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'icons.dart';
import 'layer.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// A block of code, a command or a key, with a button that copies it; Carbon's
/// code snippet. For the changes to a file use [CarbonCodeBlock.lines].
///
/// Long lines scroll sideways, or continue on the next line with [wrap]. To
/// colour the code, give each line a [RawCodeLine.span].
///
/// ```dart
/// CarbonCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
///
/// {@category Lists and data}
class CarbonCodeBlock extends StatelessWidget {
  /// A block with `code`.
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

  /// A block with [lines] that can be marked as added or removed. The copy
  /// button leaves out the removed ones.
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

  /// The lines.
  final List<RawCodeLine> lines;

  /// A label above the code, such as the language or a file name.
  final String? label;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Whether a long line continues on the next one instead of scrolling.
  final bool wrap;

  /// The direction of the lines; null is from left to right. For a text that
  /// isn't code, give the reader's.
  final TextDirection? textDirection;

  /// Whether it has a copy button.
  final bool copyable;

  /// Called after the code is copied.
  final VoidCallback? onCopy;

  /// The copy button's name for a screen reader; null uses a standard one.
  final String? copyLabel;

  /// The copy button's name right after copying; null uses a standard one.
  final String? copiedLabel;

  /// Its style, over [CarbonThemeData.codeBlockStyle]. Without a `sideColor` it
  /// has no border.
  ///
  /// Uses only `backgroundColor`, `sideColor` and `textStyle`.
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
