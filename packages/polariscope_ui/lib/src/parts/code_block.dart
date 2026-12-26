import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../material/dressed.dart';
import '../theme/bands.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'button.dart';
import 'card.dart';
import 'kit.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one. It
/// stands on a calm plate whose colours keep to its edge, its name and a copy
/// button over it. A line that a change adds is tinted behind a `+`, one it
/// takes away behind a `−`.
///
/// It is set in Azeret Mono, a typeface with letters all as wide, that
/// Polariscope brings along: the web has none. [style] and the theme's slot set
/// another. Long lines scroll sideways together, by the arrow keys as well, or
/// [wrap]. A screen reader hears which lines a change adds and takes away. The
/// copy leaves out the numbers, the signs and the lines taken away. Colouring
/// the language is the app's, through [RawCodeLine.span].
///
/// ```dart
/// PolariscopeCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class PolariscopeCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  PolariscopeCodeBlock(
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
  const PolariscopeCodeBlock.lines(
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
  final List<RawCodeLine> lines;

  /// What the code is: its language, a file's name.
  final String? label;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether a long line goes on under itself instead of scrolling.
  final bool wrap;

  /// Which way the lines run; null: from left to right, as code does. A changed
  /// text that is no code takes its own.
  final TextDirection? textDirection;

  /// Whether it offers a copy.
  final bool copyable;

  /// Told after the code was copied.
  final VoidCallback? onCopy;

  /// The copy button's word; null: `RawWidgetsLocalizations.copyButtonLabel`,
  /// in the reader's language.
  final String? copyLabel;

  /// The copy button's word for a moment after a copy; null:
  /// `RawWidgetsLocalizations.copiedLabel`.
  final String? copiedLabel;

  /// This part's style, over [PolariscopeThemeData.codeBlockStyle]: the
  /// plate's, `textStyle` and `foreground` the code's.
  ///
  /// Reads only `fill`, `foreground`, `textStyle`, [PolariscopeBands.asStyle]
  /// and [PolariscopeEffects.asStyle].
  final PolariscopeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = PolariscopeTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.success : c.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        // By its registered name: with `package:` an app's own family would be
        // looked for in this package too.
        fontFamily:
            'packages/$polariscopeFontPackage/$polariscopeCodeFontFamily',
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        fontSize: 13.5,
        height: 22 / 13.5,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: layered.foregroundColor ?? c.ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.inkSoft),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      rowColor: (change) => toneOf(change).withValues(alpha: .13),
      signColor: (change) => c.ink,
      builder: (context, details, child) {
        final head = label == null && !copyable
            ? null
            : Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        label ?? '',
                        style: theme.textTheme.label.copyWith(color: c.ink),
                      ),
                    ),
                    if (copyable)
                      PolariscopeButton(
                        small: true,
                        onPressed: details.copy,
                        child: PolariscopeSwap<bool>(
                          value: details.copied,
                          builder: (context, copied) =>
                              Text(copied ? copiedWord : copyWord),
                        ),
                      ),
                  ],
                ),
              );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ?head,
            dressed(
              context,
              [style, theme.codeBlockStyle, theme.cardStyle],
              (context) => plateFace(
                context,
                kind: PolariscopeCard,
                focused: details.isFocused,
                bands: layered.slot(PolariscopeBands.slot) == null
                    ? theme.effects.bands.copyWith(cover: 0)
                    : null,
                // A long line ends inside the edge.
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: child,
                ),
              ),
              ground: DressedGround.plate,
            ),
          ],
        );
      },
    );
  }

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
        DiagnosticsProperty<PolariscopeStyle>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
