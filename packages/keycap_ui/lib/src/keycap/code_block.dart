import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'cap.dart';
import 'fonts.dart';
import 'parts/backlight.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and copy, such as a command or a file, with a name and a button
/// to copy it. [KeycapCodeBlock.lines] shows a change, with a plus before added
/// lines and a minus before removed ones.
///
/// The copy leaves out the line numbers, the signs and the removed lines. For
/// colours in the code, set [RawCodeLine.span]. The font is Red Hat Mono, which
/// comes with Keycap; [style] can set another.
///
/// ```dart
/// KeycapCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class KeycapCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  KeycapCodeBlock(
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

  /// A block with [lines], for a change to a file or for coloured code.
  const KeycapCodeBlock.lines(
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

  /// What the code is, such as its language or the name of its file.
  final String? label;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether long lines wrap instead of scrolling.
  final bool wrap;

  /// The direction of the lines. Null is from left to right, as for code. For
  /// other text, give the direction of its language.
  final TextDirection? textDirection;

  /// Whether it has a button to copy the code.
  final bool copyable;

  /// Called when the code has been copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; null uses a text in the user's language.
  final String? copyLabel;

  /// The label of the copy button just after copying; null uses a text in the
  /// user's language.
  final String? copiedLabel;

  /// The style; it overrides [KeycapThemeData.codeBlockStyle]. It is for the
  /// box, and `textStyle` for the code.
  ///
  /// Doesn't use `overlayColor`, `minimumSize`, `maximumSize`, `fixedSize`,
  /// `depth` and `shadows`.
  final KeycapStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = KeycapTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final ink = layered.foregroundColor ?? c.text;
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.success : c.dangerText;
    // The name stands on one line with the key's word, which is on its top
    // face, over the front wall.
    final walls = copyable
        ? keycapWalls(
            theme,
            KeycapMetrics.grown(
              context,
              theme.controlHeight,
              theme.textTheme.label,
            ),
          )
        : (side: 0.0, back: 0.0, front: 0.0);
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        inherit: false,
        fontFamily: keycapRegisteredFamily(keycapCodeFontFamily),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        leadingDistribution: TextLeadingDistribution.even,
        textBaseline: TextBaseline.alphabetic,
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.textMuted),
      padding: const EdgeInsets.symmetric(
        horizontal: KeycapSpacing.regular,
        vertical: KeycapSpacing.medium,
      ),
      rowColor: (change) => toneOf(change).withValues(alpha: .16),
      signColor: toneOf,
      builder: (context, details, child) => KeycapWell(
        style: KeycapStyle.layered([style, theme.codeBlockStyle]),
        borderColor: details.isFocused ? keycapFocusLight(c) : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (label != null || copyable)
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: c.hairline)),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: KeycapSpacing.regular,
                    end: KeycapSpacing.small,
                  ),
                  child: Row(
                    spacing: KeycapSpacing.small,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            top: KeycapSpacing.small + walls.back,
                            bottom: KeycapSpacing.small + walls.front,
                          ),
                          child: Text(
                            label ?? '',
                            style: theme.textTheme.secondary.copyWith(
                              color: c.textMuted,
                            ),
                          ),
                        ),
                      ),
                      if (copyable)
                        KeycapButton.text(
                          onPressed: details.copy,
                          style: const KeycapStyle(
                            padding: WidgetStatePropertyAll(
                              EdgeInsets.symmetric(
                                horizontal: KeycapSpacing.small,
                              ),
                            ),
                          ),
                          child: KeycapSwap<bool>(
                            value: details.copied,
                            builder: (context, copied) =>
                                Text(copied ? copiedWord : copyWord),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            child,
          ],
        ),
      ),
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
        DiagnosticsProperty<KeycapStyle>('style', style, defaultValue: null),
      );
  }
}
