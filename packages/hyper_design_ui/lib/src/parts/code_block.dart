import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../face/face.dart';
import '../face/ground.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'edge_fade.dart';
import 'kit.dart';
import 'swap.dart';

/// One line of a [HyperCodeBlock]: its words, its number, and whether a change
/// added it or took it away.
///
/// {@category Display}
typedef HyperCodeLine = RawCodeLine;

/// What a change did to a [HyperCodeLine].
///
/// {@category Display}
typedef HyperLineChange = RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([HyperCodeBlock.lines]). It stands on a card of its own, its name and
/// a copy button over a hairline.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap].
/// A line a change adds or takes away stands on a faint band behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [HyperCodeLine.span].
///
/// The code is set in Geist Mono, which comes with the package; a family
/// named in [style] takes its place.
///
/// ```dart
/// HyperCodeBlock('flutter pub add hyper_design_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class HyperCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  HyperCodeBlock(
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
  const HyperCodeBlock.lines(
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
  final List<HyperCodeLine> lines;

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

  /// Its look over [HyperThemeData.codeBlockStyle]:
  /// [RawStyle.backgroundColor] and [RawStyle.borderRadius] the
  /// piece, [RawStyle.textStyle] and [RawStyle.foregroundColor] the code,
  /// [RawStyle.padding] the room round it.
  final HyperStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = HyperPart(context, [
      style,
      HyperTheme.of(context).codeBlockStyle,
    ], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final face = part.face(
      HyperFace(
        fill: part.ground == HyperGroundKind.page
            ? c.card
            : part.ground.fillColor(c),
        radius: 16,
      ),
    );
    final padding = part.padding(const EdgeInsets.all(16));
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
          fontFamily: 'packages/$hyperFontPackage/$hyperCodeFontFamily',
          fontFamilyFallback: ['monospace', 'Menlo', 'Consolas'],
          fontSize: 13,
          height: 20 / 13,
          letterSpacing: 0,
        ),
        part.ink(c.ink),
      ),
      numberStyle: TextStyle(color: c.inkMuted),
      padding: padding,
      rowColor: (change) => _toneOf(c, change).withValues(alpha: 0.1),
      signColor: (change) => _toneOf(c, change),
      builder: (context, details, child) => part.surface(
        face.copyWith(line: details.isFocused ? 1 : 0),
        washes: false,
        // A tinted line ends at the corner.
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
                    end: 7,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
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
                const HyperDivider(),
              ],
              HyperEdgeFade(enabled: !wrap, child: child),
            ],
          ),
        ),
      ),
    );
  }

  Widget _copy(
    HyperPart part,
    RawCodeBlockDetails details,
    String copyWord,
    String copiedWord,
  ) => HyperButton.text(
    onPressed: details.copy,
    style: part.feel.asStyle().copyWith(
      // As high as its line of keyboard focus has room for in the row.
      minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      ),
      textStyle: WidgetStatePropertyAll(part.theme.textTheme.secondary),
    ),
    icon: HyperSwap<bool>(
      value: details.copied,
      builder: (context, copied) =>
          HyperIcon(copied ? HyperIcons.check : HyperIcons.copy),
    ),
    child: HyperSwap<bool>(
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
        DiagnosticsProperty<HyperStyle>('style', style, defaultValue: null),
      );
  }
}

Color _toneOf(HyperColors colors, RawLineChange change) =>
    change == RawLineChange.added ? colors.success : colors.danger;
