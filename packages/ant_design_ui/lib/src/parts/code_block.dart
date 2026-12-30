import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/metrics.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'swap.dart';

/// A line of an [AntCodeBlock], with its number and whether a change added or
/// removed it.
///
/// {@category Display}
typedef AntCodeLine = RawCodeLine;

/// Whether a change added or removed an [AntCodeLine].
///
/// {@category Display}
typedef AntLineChange = RawLineChange;

/// Code to read and copy.
///
/// To show what was added and removed, or to colour the code, use
/// [AntCodeBlock.lines].
///
/// ```dart
/// AntCodeBlock('flutter pub add ant_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class AntCodeBlock extends StatelessWidget {
  /// A block with [code].
  AntCodeBlock(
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
  const AntCodeBlock.lines(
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
  final List<AntCodeLine> lines;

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

  /// Its style, over [AntThemeData.codeBlockStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final AntStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = AntPart(context, [
      style,
      AntTheme.of(context).codeBlockStyle,
    ], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final corners =
        part.look.borderRadius?.resolve(part.direction) ??
        BorderRadius.circular(part.corners.base);
    final label = this.label;
    final hasBar = label != null || copyable;
    final em = part.type.base.fontSize!;
    final padding = part.padding(
      EdgeInsets.fromLTRB(em + 1, hasBar ? em : em + 1, em + 1, em + 1),
    );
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
        textStyle: part.text(
          part.type.code.copyWith(height: 2),
          part.ink(c.text),
        ),
        numberStyle: TextStyle(color: c.textQuaternary),
        padding: padding,
        rowColor: (change) => _toneOf(c, change).bg,
        signColor: (change) => _toneOf(c, change).base,
        builder: (context, details, child) => part.surface(
          AntFace(
            fill: Color.alphaBlend(c.fillQuaternary, c.container),
            line: c.borderSecondary,
            corners: corners,
            focus: details.isFocused,
          ),
          child: RawClipRRect(
            borderRadius: corners,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasBar)
                  ColoredBox(
                    color: Color.alphaBlend(c.fillSecondary, c.container),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: part.metrics.sm,
                        vertical: part.metrics.sm,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label ?? '',
                              style: part.type.base.copyWith(
                                fontWeight: FontWeight.w600,
                                color: c.text,
                              ),
                            ),
                          ),
                          if (copyable) _copy(details, copyWord, copiedWord),
                        ],
                      ),
                    ),
                  ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _copy(
    RawCodeBlockDetails details,
    String copyWord,
    String copiedWord,
  ) => AntButton.icon(
    onPressed: details.copy,
    type: AntButtonType.text,
    size: AntSize.small,
    semanticLabel: details.copied ? copiedWord : copyWord,
    icon: AntSwap<bool>(
      value: details.copied,
      builder: (context, copied) => AntIcon(
        copied ? AntIcons.checkOutlined : AntIcons.copyOutlined,
        color: copied ? AntTheme.of(context).colors.success.base : null,
      ),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('lines', lines.length))
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(DiagnosticsProperty<AntStyle>('style', style, defaultValue: null));
  }
}

AntTone _toneOf(AntColors colors, RawLineChange change) =>
    change == RawLineChange.added ? colors.success : colors.error;
