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

/// One line of a [WeCodeBlock]: its words, its number, and whether a change
/// added it or took it away.
///
/// {@category Display}
typedef WeCodeLine = RawCodeLine;

/// What a change did to a [WeCodeLine].
///
/// {@category Display}
typedef WeLineChange = RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([WeCodeBlock.lines]). It stands on grey, its name and a copy button over
/// it.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap]. A
/// line a change adds or takes away stands on a faint band behind a `+` or a
/// `−`, and a screen reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [WeCodeLine.span].
///
/// The code is set in the theme's [WeTextTheme.code]; a family named in [style]
/// takes its place.
///
/// ```dart
/// WeCodeBlock('flutter pub add we_design_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class WeCodeBlock extends StatelessWidget {
  /// [code] as it stands.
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

  /// [lines] one by one: a change, or lines in their colours.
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

  /// Its look over [WeThemeData.codeBlockStyle]:
  /// [RawStyle.backgroundColor] and [RawStyle.borderRadius] the
  /// block, [RawStyle.textStyle] and [RawStyle.foregroundColor] the code,
  /// [RawStyle.padding] the room round it.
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
          child: ClipRRect(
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
