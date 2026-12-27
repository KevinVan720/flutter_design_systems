import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../light/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'kit.dart';
import 'swap.dart';

/// One line of a [BacklitCodeBlock]: its words, its colours, and what a change
/// did to it.
///
/// {@category Display}
typedef BacklitCodeLine = RawCodeLine;

/// What a change did to a [BacklitCodeLine]: added it, took it away, or
/// neither.
///
/// {@category Display}
typedef BacklitLineChange = RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([BacklitCodeBlock.lines]). It stands in an opening, its name and a copy
/// button over a thin line.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap].
/// A line a change adds or takes away stands on a faint band behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [BacklitCodeLine.span].
///
/// The code is set in Overpass Mono, which the package brings; [style] names
/// another typeface.
///
/// ```dart
/// BacklitCodeBlock('flutter pub add backlit_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class BacklitCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  BacklitCodeBlock(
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
  const BacklitCodeBlock.lines(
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
  final List<BacklitCodeLine> lines;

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

  /// Its look over [BacklitThemeData.codeBlockStyle]:
  /// [RawStyle.backgroundColor] and [RawStyle.borderRadius] the
  /// piece, [RawStyle.textStyle] and [RawStyle.foregroundColor] the code,
  /// [RawStyle.padding] the room round it.
  final BacklitStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = BacklitPart(context, [
      style,
      BacklitTheme.of(context).codeBlockStyle,
    ], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final face = part.face(
      BacklitFace.opening(fill: c.open, radius: 18, touch: 0),
    );
    final padding = part.padding(const EdgeInsets.all(18));
    final label = this.label;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: part.text(
        const TextStyle(
          fontFamily: 'packages/backlit_ui/Overpass Mono',
          fontFamilyFallback: ['Menlo', 'Consolas', 'Roboto Mono', 'monospace'],
          fontSize: 13,
          height: 20 / 13,
          letterSpacing: 0,
        ),
        part.ink(c.ink),
      ),
      numberStyle: TextStyle(color: c.inkFaint),
      padding: padding,
      rowColor: (change) => _toneOf(c, change).withValues(alpha: 0.1),
      signColor: (change) => _toneOf(c, change),
      builder: (context, details, child) => part.surface(
        face.copyWith(line: details.isFocused ? 1 : 0),
        // Inside the edge, so that a tinted line ends at it.
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(face.radius - 1),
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
                      end: 5,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label ?? '',
                              style: part.theme.textTheme.secondary,
                            ),
                          ),
                          if (copyable)
                            _copy(part, details, copyWord, copiedWord),
                        ],
                      ),
                    ),
                  ),
                  const BacklitDivider(),
                ],
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _copy(
    BacklitPart part,
    RawCodeBlockDetails details,
    String copyWord,
    String copiedWord,
  ) => BacklitButton.text(
    onPressed: details.copy,
    style: part.effects.asStyle().copyWith(
      minimumSize: const WidgetStatePropertyAll(Size(0, 30)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 13, vertical: 6),
      ),
      textStyle: WidgetStatePropertyAll(part.theme.textTheme.secondary),
    ),
    icon: BacklitSwap<bool>(
      value: details.copied,
      builder: (context, copied) =>
          BacklitIcon(copied ? BacklitIcons.check : BacklitIcons.copy),
    ),
    child: BacklitSwap<bool>(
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
        DiagnosticsProperty<BacklitStyle>('style', style, defaultValue: null),
      );
  }
}

Color _toneOf(BacklitColors colors, RawLineChange change) =>
    change == RawLineChange.added ? colors.success : colors.danger;
