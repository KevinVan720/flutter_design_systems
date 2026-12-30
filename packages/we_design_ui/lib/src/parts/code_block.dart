import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icon_data.dart';
import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'edge_fade.dart';
import 'swap.dart';

/// A line of a [WeCodeBlock], with its number and whether a change added or
/// removed it.
///
/// {@category Display}
typedef WeCodeLine = RawCodeLine;

/// Whether a change added or removed a [WeCodeLine].
///
/// {@category Display}
typedef WeLineChange = RawLineChange;

/// Code to read and copy.
///
/// To show what was added and removed, or to colour the code, use
/// [WeCodeBlock.lines].
///
/// ```dart
/// WeCodeBlock('flutter pub add we_design_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class WeCodeBlock extends StatelessWidget {
  /// A block with [code].
  WeCodeBlock(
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
  const WeCodeBlock.lines(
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
  final List<WeCodeLine> lines;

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

  /// Its style, over [WeThemeData.codeBlockStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).codeBlockStyle,
    ], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final face = part.face(WeFace(fill: c.block));
    final padding = part.padding(const EdgeInsets.all(weSide));
    final label = this.label;
    // A node of its own, so that what is copied changes nothing round it.
    return Semantics(
      container: true,
      child: RawCodeBlock(
        lines: lines,
        lineNumbers: lineNumbers,
        wrap: wrap,
        textDirection: textDirection,
        onCopy: onCopy,
        copiedLabel: copiedWord,
        textStyle: part.text(part.type.code, part.ink(c.ink)),
        numberStyle: TextStyle(color: c.inkFaint),
        padding: padding,
        rowColor: (change) => _toneOf(c, change).withValues(alpha: 0.1),
        signColor: (change) => _toneOf(c, change),
        builder: (context, details, child) => part.surface(
          face.copyWith(focus: details.isFocused),
          child: RawClipRRect(
            borderRadius: face.corners ?? BorderRadius.circular(face.radius),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label != null || copyable) ...[
                  Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: part.direction == TextDirection.ltr
                          ? padding.left
                          : padding.right,
                      end: 8,
                    ),
                    child: ConstrainedBox(
                      // Room round the button for its line of focus.
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label ?? '',
                              style: part.type.secondary,
                            ),
                          ),
                          if (copyable)
                            _copy(part, details, copyWord, copiedWord),
                        ],
                      ),
                    ),
                  ),
                ],
                WeEdgeFade(enabled: !wrap, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _copy(
    WePart part,
    RawCodeBlockDetails details,
    String copyWord,
    String copiedWord,
  ) => WeButton.text(
    onPressed: details.copy,
    style: WeStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      ),
      textStyle: WidgetStatePropertyAll(part.type.smallLabel),
    ),
    icon: WeSwap<bool>(
      value: details.copied,
      builder: (context, copied) =>
          WeIcon(copied ? WeIcons.done : WeIcons.copy),
    ),
    child: WeSwap<bool>(
      value: details.copied,
      builder: (context, copied) => Text(copied ? copiedWord : copyWord),
    ),
  );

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
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

Color _toneOf(WeColors colors, RawLineChange change) =>
    change == RawLineChange.added ? colors.accent : colors.danger;
