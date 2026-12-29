import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../icons/icons.dart';
import '../surface/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/text_theme.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'common.dart';
import 'edge_fade.dart';
import 'kit.dart';
import 'swap.dart';

/// One line of a [NothingCodeBlock]: its words, its number, and whether a change
/// added it or took it away.
///
/// {@category Display}
typedef NothingCodeLine = RawCodeLine;

/// What a change did to a [NothingCodeLine].
///
/// {@category Display}
typedef NothingLineChange = RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([NothingCodeBlock.lines]). It stands on a sunk piece, its name and a copy
/// button over a hairline.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap]. A line a change adds or
/// takes away stands on a faint band behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [NothingCodeLine.span].
///
/// The code is set in Geist Mono, which comes with the package; a family
/// named in [style] takes its place.
///
/// ```dart
/// NothingCodeBlock('flutter pub add nothing_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class NothingCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  NothingCodeBlock(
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
  const NothingCodeBlock.lines(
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
  final List<NothingCodeLine> lines;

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

  /// Its look over [NothingThemeData.codeBlockStyle]:
  /// [RawStyle.backgroundColor] and [RawStyle.borderRadius] the
  /// piece, [RawStyle.textStyle] and [RawStyle.foregroundColor] the code,
  /// [RawStyle.padding] the room round it.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).codeBlockStyle,
    ], const {});
    final c = part.colors;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final face = part.face(
      NothingFace(fill: c.card, radius: math.min(16, part.corners.card)),
    );
    final padding = part.padding(const EdgeInsets.all(14));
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
        textStyle: part.text(
          const TextStyle(
            fontFamily: 'packages/$nothingFontPackage/$nothingCodeFontFamily',
            fontFamilyFallback: ['monospace', 'Menlo', 'Consolas'],
            fontSize: 13,
            height: 20 / 13,
            letterSpacing: 0,
          ),
          part.ink(c.ink),
        ),
        numberStyle: TextStyle(color: c.inkMuted),
        padding: padding,
        rowColor: (change) =>
            (change == RawLineChange.added ? c.success : c.danger).withValues(
              alpha: 0.1,
            ),
        signColor: (change) => _toneOf(c, change),
        builder: (context, details, child) => part.surface(
          face.copyWith(focus: details.isFocused ? 1 : 0),
          // Inside the hairline, so that a tinted line ends at it.
          child: Padding(
            padding: const EdgeInsets.all(1),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(math.max(0, face.radius - 1)),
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
                                style: part.type.secondary,
                              ),
                            ),
                            if (copyable)
                              _copy(part, details, copyWord, copiedWord),
                          ],
                        ),
                      ),
                    ),
                    const NothingDivider(),
                  ],
                  NothingEdgeFade(enabled: !wrap, child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _copy(
    NothingPart part,
    RawCodeBlockDetails details,
    String copyWord,
    String copiedWord,
  ) => NothingButton.text(
    onPressed: details.copy,
    style: NothingStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 32)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      ),
      textStyle: WidgetStatePropertyAll(part.type.secondary),
    ),
    icon: NothingSwap<bool>(
      value: details.copied,
      builder: (context, copied) =>
          NothingIcon(copied ? NothingIcons.check : NothingIcons.copy),
    ),
    child: NothingSwap<bool>(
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
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
  }
}

Color _toneOf(NothingColors colors, RawLineChange change) =>
    change == RawLineChange.added ? colors.success : colors.dangerText;
