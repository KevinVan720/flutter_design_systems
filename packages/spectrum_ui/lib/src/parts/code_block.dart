import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/scale.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'action_button.dart';
import 'common.dart';
import 'divider.dart';
import 'edge_fade.dart';
import 'swap.dart';

/// A line of a [SpectrumCodeBlock], with its number and whether a change added
/// or removed it.
///
/// {@category Display}
typedef SpectrumCodeLine = RawCodeLine;

/// Whether a change added or removed a [SpectrumCodeLine].
///
/// {@category Display}
typedef SpectrumLineChange = RawLineChange;

/// Code to read and copy.
///
/// To show what was added and removed, or to colour the code, use
/// [SpectrumCodeBlock.lines].
///
/// ```dart
/// SpectrumCodeBlock('flutter pub add spectrum_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class SpectrumCodeBlock extends StatelessWidget {
  /// A block with [code].
  SpectrumCodeBlock(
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
  const SpectrumCodeBlock.lines(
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
  final List<SpectrumCodeLine> lines;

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

  /// Its style, over [SpectrumThemeData.codeBlockStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize` and `minimumSize`.
  final SpectrumStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = SpectrumPart(context, [
      style,
      SpectrumTheme.of(context).codeBlockStyle,
    ], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final face = part.face(
      SpectrumFace(fill: c.layer1, radius: part.corners.card, focusGap: 2),
    );
    final padding = part.padding(const EdgeInsets.all(16));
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
        textStyle: part.text(part.type.code.s, part.ink(c.body)),
        numberStyle: TextStyle(color: c.subdued),
        padding: padding,
        rowColor: (change) => _toneOf(c, change).withValues(alpha: 0.1),
        signColor: (change) => _toneOf(c, change),
        builder: (context, details, child) => part.surface(
          face.copyWith(focus: details.isFocused),
          child: Padding(
            padding: EdgeInsets.zero,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(face.radius),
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
                        end: 4,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: part.px(40)),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                label ?? '',
                                style: part.type.ui.s.copyWith(
                                  color: c.subdued,
                                ),
                              ),
                            ),
                            if (copyable)
                              _copy(part, details, copyWord, copiedWord),
                          ],
                        ),
                      ),
                    ),
                    const SpectrumDivider(size: SpectrumDividerSize.s),
                  ],
                  SpectrumEdgeFade(enabled: !wrap, child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _copy(
    SpectrumPart part,
    RawCodeBlockDetails details,
    String copyWord,
    String copiedWord,
  ) => SpectrumActionButton(
    onPressed: details.copy,
    quiet: true,
    size: SpectrumSize.s,
    icon: SpectrumSwap<bool>(
      value: details.copied,
      builder: (context, copied) =>
          SpectrumIcon(copied ? SpectrumIcons.checkmark : SpectrumIcons.copy),
    ),
    child: SpectrumSwap<bool>(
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
      ..add(
        DiagnosticsProperty<SpectrumStyle>('style', style, defaultValue: null),
      );
  }
}

Color _toneOf(SpectrumColors colors, RawLineChange change) =>
    change == RawLineChange.added
    ? colors.positive[1000]
    : colors.negative[1000];
