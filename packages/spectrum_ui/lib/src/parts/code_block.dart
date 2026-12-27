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

/// One line of a [SpectrumCodeBlock]: its words, its number, and whether a change
/// added it or took it away.
///
/// {@category Display}
typedef SpectrumCodeLine = RawCodeLine;

/// What a change did to a [SpectrumCodeLine].
///
/// {@category Display}
typedef SpectrumLineChange = RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([SpectrumCodeBlock.lines]). It stands on a grey piece, with its name and a
/// button to copy it over a line.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap]. A
/// line a change adds or takes away stands on a faint band behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [SpectrumCodeLine.span].
///
/// The code is set in Frame Code, which comes with the package; a family
/// named in [style] takes its place.
///
/// ```dart
/// SpectrumCodeBlock('flutter pub add spectrum_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class SpectrumCodeBlock extends StatelessWidget {
  /// [code] as it stands.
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

  /// [lines] one by one: a change, or lines in their colours.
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

  /// The copy button's word; null:
  /// [RawWidgetsLocalizations.copyButtonLabel], in the reader's language.
  final String? copyLabel;

  /// The copy button's word for a moment after a copy; null:
  /// [RawWidgetsLocalizations.copiedLabel].
  final String? copiedLabel;

  /// Its look over [SpectrumThemeData.codeBlockStyle]:
  /// [RawStyle.backgroundColor] and [RawStyle.borderRadius] the
  /// piece, [RawStyle.textStyle] and [RawStyle.foregroundColor] the code,
  /// [RawStyle.padding] the room round it.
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
