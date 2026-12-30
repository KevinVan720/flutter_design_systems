import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../primitives/words.dart';
import '../style.dart';
import '../theme.dart';
import 'button.dart';
import 'pane.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy.
///
/// [TermCodeBlock.lines] shows a change. The colours of the code are yours to
/// set, in [RawCodeLine.span].
///
/// ```dart
/// TermCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class TermCodeBlock extends StatelessWidget {
  /// A block of [code].
  TermCodeBlock(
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

  /// A block of lines, such as a change or code in colours.
  const TermCodeBlock.lines(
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

  /// The title, such as the name of the file.
  final String? label;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Whether long lines wrap, instead of scrolling.
  final bool wrap;

  /// The direction of the lines; null is from left to right. Set it for text
  /// that isn't code.
  final TextDirection? textDirection;

  /// Whether there is a button to copy it. A copy leaves out numbers, signs and
  /// removed lines.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null takes one in the app's language.
  final String? copyLabel;

  /// The label of the copy button right after it was pressed; null takes one in
  /// the app's language.
  final String? copiedLabel;

  /// Its style, over [TermComponentThemes.codeBlock].
  ///
  /// Uses only `backgroundColor` and `textStyle`.
  final TermStyle? style;

  @override
  Widget build(BuildContext context) {
    final grid = context.termGrid;
    final own = RawStyleOf([
      style,
      TermTheme.of(context).components.codeBlock,
    ], const {});
    if (!wrap) {
      return LayoutBuilder(
        builder: (context, room) => _block(
          context,
          own,
          under: _scrollsIn(context, room.maxWidth) ? grid.lineHeight : 0,
        ),
      );
    }
    return _block(context, own);
  }

  // Whether a bar scrolls the lines in a pane [width] wide: it takes a line of
  // its own under them.
  bool _scrollsIn(BuildContext context, double width) {
    switch (ScrollConfiguration.of(context).getPlatform(context)) {
      case TargetPlatform.android ||
          TargetPlatform.fuchsia ||
          TargetPlatform.iOS:
        return false;
      case TargetPlatform.linux ||
          TargetPlatform.macOS ||
          TargetPlatform.windows:
        break;
    }
    final grid = context.termGrid;
    var (last, digits, longest) = (0, 1, 0.0);
    for (final line in lines) {
      longest = math.max(longest, grid.widthOf(line.text));
      final removed = line.change == RawLineChange.removed;
      if (removed && line.number == null) continue;
      final number = line.number ?? last + 1;
      if (!removed) last = number;
      digits = math.max(digits, '$number'.length);
    }
    // The pane's sides, the room beside the lines, the numbers and the signs.
    final cells =
        4 +
        (lineNumbers ? digits + 2 : 0) +
        (lines.any((line) => line.change != null) ? 2 : 0);
    return grid.cols(cells) + longest > width + .5;
  }

  Widget _block(BuildContext context, RawStyleOf own, {double under = 0}) {
    final theme = TermTheme.of(context);
    final grid = context.termGrid;
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? termSmall(context, words.copyButtonLabel);
    final copiedWord = copiedLabel ?? termSmall(context, words.copiedLabel);
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: theme.textStyle.merge(own.textStyle),
      numberStyle: TextStyle(color: theme.dim),
      padding: EdgeInsets.fromLTRB(grid.cols(1), 0, grid.cols(1), under),
      rowColor: (change) =>
          (change == RawLineChange.added ? theme.success : theme.danger)
              .withValues(alpha: .16),
      signColor: (change) =>
          change == RawLineChange.added ? theme.success : theme.danger,
      builder: (context, details, child) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TermPane(
            title: label == null ? null : Text(label),
            focused: details.isFocused,
            padding: EdgeInsets.zero,
            style: own.backgroundColor == null
                ? null
                : RawStyle.from(backgroundColor: own.backgroundColor),
            child: child,
          ),
          if (copyable)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TermButton(
                onPressed: details.copy,
                label: TermSwap<bool>(
                  value: details.copied,
                  builder: (context, copied) =>
                      Text(copied ? copiedWord : copyWord),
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
      ..add(DiagnosticsProperty<TermStyle>('style', style, defaultValue: null));
  }
}
