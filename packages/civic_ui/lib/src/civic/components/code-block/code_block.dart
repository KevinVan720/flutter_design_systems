import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/focus_frame.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../swap/swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([CivicCodeBlock.lines]). It lies on the band's grey behind a rule at its
/// start, its name and a copy button over it.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap].
/// A line a change adds or
/// takes away stands on its colour behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [RawCodeLine.span].
///
/// ```dart
/// CivicCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class CivicCodeBlock extends StatelessWidget {
  /// [code] as it stands.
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

  /// [lines] one by one: a change, or lines in their colours.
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

  /// This part's style, over [CivicThemeData.codeBlockStyle]: the panel's
  /// `backgroundColor` and `sideColor`, the code's `textStyle`.
  ///
  /// Reads only `backgroundColor`, `sideColor` and `textStyle`.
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
