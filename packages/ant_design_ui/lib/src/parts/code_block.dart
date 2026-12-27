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

/// One line of a [AntCodeBlock]: its words, its number, and whether a change
/// added it or took it away.
///
/// {@category Display}
typedef AntCodeLine = RawCodeLine;

/// What a change did to a [AntCodeLine].
///
/// {@category Display}
typedef AntLineChange = RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([AntCodeBlock.lines]). Its name and a button to copy it stand on a grey bar
/// over it.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap]. A
/// line a change adds or takes away stands on a faint band behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [AntCodeLine.span].
///
/// ```dart
/// AntCodeBlock('flutter pub add ant_ui', label: 'Terminal')
/// ```
///
/// {@category Display}
class AntCodeBlock extends StatelessWidget {
  /// [code] as it stands.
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

  /// [lines] one by one: a change, or lines in their colours.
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

  /// Its look over [AntThemeData.codeBlockStyle]:
  /// [RawStyle.backgroundColor] and [RawStyle.borderRadius] the
  /// piece, [RawStyle.textStyle] and [RawStyle.foregroundColor] the code,
  /// [RawStyle.padding] the room round it.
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
          child: ClipRRect(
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
