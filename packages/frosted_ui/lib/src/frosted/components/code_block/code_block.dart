import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import '../../fonts.dart';
import '../../glyphs.dart';
import '../../parts/face.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../pressable/pressable.dart';
import '../swap/swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([FrostedCodeBlock.lines]). It stands on a pane sunk into the glass, its
/// name and a copy button over it.
///
/// It is set in DM Mono, a typeface with letters all as wide, that Frosted
/// brings along: the web has none. [style] and the theme's slot set another.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap].
/// A line a change adds or
/// takes away stands on its colour behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [RawCodeLine.span].
///
/// ```dart
/// FrostedCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class FrostedCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  FrostedCodeBlock(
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
  const FrostedCodeBlock.lines(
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

  /// Which way the lines run; null: from left to right, as code does. Give the
  /// reader's direction to words that are no code, such as a changed text.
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

  /// This part's style, over the theme's `components.codeBlock`:
  /// `backgroundColor` the panel, `textStyle` the code.
  ///
  /// Reads only `backgroundColor` and `textStyle`.
  final FrostedStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.frostedTheme;
    final colors = t.colorScheme;
    final own = RawStyleOf([
      style,
      context.frostedTheme.components.codeBlock,
    ], const {});
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    final corner = t.corner(RawCorner.medium, FrostedCorners.r14);
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        fontFamily: frostedFontFamily(frostedCodeFamily),
        fontFamilyFallback: t.textTheme.mono.fontFamilyFallback,
        fontSize: 13,
        height: 20 / 13,
        fontWeight: FontWeight.w400,
        color: colors.textPrimary,
      ).merge(own.textStyle),
      numberStyle: TextStyle(color: colors.textTertiary),
      padding: const EdgeInsets.all(FrostedSpacing.s14),
      rowColor: (change) => change == RawLineChange.added
          ? colors.successSubtle
          : colors.dangerSubtle,
      signColor: (change) =>
          change == RawLineChange.added ? colors.success : colors.danger,
      builder: (context, details, child) => FrostedFocusRing(
        shown: details.isFocused,
        radius: corner,
        child: FrostedGlass(
          material: FrostedMaterial.paint,
          radius: BorderRadius.circular(corner),
          color: own.backgroundColor ?? t.glass.well,
          edge: colors.border,
          edges: const EdgeInsets.all(FrostedStrokes.hairline),
          clipChild: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (label != null || copyable)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: colors.border,
                        width: FrostedStrokes.hairline,
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: FrostedSpacing.s14,
                      end: FrostedSpacing.s4,
                    ),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 40),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              label ?? '',
                              style: t.textTheme.bodySmall,
                            ),
                          ),
                          if (copyable)
                            FrostedButton.quiet(
                              size: FrostedButtonSize.small,
                              onPressed: details.copy,
                              icon: FrostedSwap<bool>(
                                value: details.copied,
                                builder: (context, copied) => Icon(
                                  copied
                                      ? FrostedGlyphs.check
                                      : LucideIcons.copy,
                                ),
                              ),
                              child: FrostedSwap<bool>(
                                value: details.copied,
                                builder: (context, copied) =>
                                    Text(copied ? copiedWord : copyWord),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              child,
            ],
          ),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ObjectFlagProperty<VoidCallback?>.has('onCopy', onCopy))
      ..add(StringProperty('copyLabel', copyLabel, defaultValue: null))
      ..add(StringProperty('copiedLabel', copiedLabel, defaultValue: null))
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
      ..add(
        DiagnosticsProperty<FrostedStyle>('style', style, defaultValue: null),
      );
  }
}
