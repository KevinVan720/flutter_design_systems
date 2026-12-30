import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/focus_frame.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../swap/swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and copy.
///
/// To show what was added and removed, or to colour the code, use
/// [CivicCodeBlock.lines].
///
/// ```dart
/// CivicCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class CivicCodeBlock extends StatelessWidget {
  /// A block with [code].
  CivicCodeBlock(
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
  const CivicCodeBlock.lines(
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

  /// Called when the code has been copied.
  final VoidCallback? onCopy;

  /// The label of the button; "Copy" in the app's language when null.
  final String? copyLabel;

  /// The label for a moment after copying; "Copied" in the app's language when
  /// null.
  final String? copiedLabel;

  /// Its style, over [CivicThemeData.codeBlockStyle].
  ///
  /// Uses only `fill`, `edge` and `textStyle`.
  final CivicStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.civicTheme;
    final own = RawStyleOf([
      style,
      context.civicTheme.codeBlockStyle,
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
      textStyle: context.civicText.code
          .copyWith(
            fontSize: 16,
            height: 1.5,
            fontWeight: FontWeight.w400,
            letterSpacing: 0,
          )
          .merge(own.textStyle),
      numberStyle: TextStyle(color: t.textSecondary),
      padding: const EdgeInsets.all(CivicSpacing.s16),
      rowColor: (change) =>
          (change == RawLineChange.added ? t.success : t.danger).withValues(
            alpha: 0.14,
          ),
      signColor: (change) =>
          change == RawLineChange.added ? t.success : t.danger,
      builder: (context, details, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null || copyable)
            Padding(
              padding: const EdgeInsets.only(bottom: CivicSpacing.s8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(label ?? '', style: context.civicText.label),
                  ),
                  if (copyable)
                    CivicButton.secondary(
                      expand: false,
                      onPressed: details.copy,
                      child: CivicSwap<bool>(
                        value: details.copied,
                        builder: (context, copied) =>
                            Text(copied ? copiedWord : copyWord),
                      ),
                    ),
                ],
              ),
            ),
          CivicFocusFrame(
            shown: details.isFocused,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: own.backgroundColor ?? t.secondaryFill,
                border: BorderDirectional(
                  start: BorderSide(
                    color: own.sideColor ?? t.border,
                    width: t.noticeRule,
                  ),
                ),
              ),
              child: Padding(
                padding: EdgeInsetsDirectional.only(start: t.noticeRule),
                child: child,
              ),
            ),
          ),
        ],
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
        DiagnosticsProperty<CivicStyle>('style', style, defaultValue: null),
      );
  }
}
