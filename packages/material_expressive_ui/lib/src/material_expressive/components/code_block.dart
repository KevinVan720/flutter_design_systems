import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../component_themes.dart';
import '../fonts.dart';
import '../icons.dart';
import '../parts/part_style.dart';
import '../parts/state_container.dart';
import '../spacing.dart';
import '../theme.dart';
import 'buttons.dart';
import 'swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([ExpressiveCodeBlock.lines]). It lies in a high container with large
/// corners, its name and a copy button over it.
///
/// It is set in Roboto Mono, a typeface with letters all as wide, that the
/// package brings along: the web has none. [style] and the theme's slot set
/// another.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap].
/// A line a change adds or
/// takes away stands on its colour behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [RawCodeLine.span].
///
/// ```dart
/// ExpressiveCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class ExpressiveCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  ExpressiveCodeBlock(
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
  const ExpressiveCodeBlock.lines(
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

  /// This part's style, over [ExpressiveThemeData.codeBlockTheme]: the panel's
  /// `backgroundColor` and `side`, the code's `textStyle`.
  ///
  /// Reads only `backgroundColor`, `side` and `textStyle`.
  final ExpressiveComponentThemeData? style;

  @override
  Widget build(BuildContext context) {
    final t = context.expressiveTheme;
    final c = t.colors;
    final own = ExpressivePartStyle(
      context.expressiveTheme.codeBlockTheme,
      style,
    );
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        fontFamily: expressiveFontFamily(expressiveCodeFamily),
        fontFamilyFallback: t.type.bodyMedium.fontFamilyFallback,
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: c.onSurface,
      ).merge(own.textStyle),
      numberStyle: TextStyle(color: c.onSurfaceVariant),
      padding: const EdgeInsets.all(ExpressiveSpacing.s16),
      rowColor: (change) =>
          change == RawLineChange.added ? c.primaryContainer : c.errorContainer,
      signColor: (change) => change == RawLineChange.added
          ? c.onPrimaryContainer
          : c.onErrorContainer,
      builder: (context, details, child) => ExpressiveFocusRingBox(
        focused: details.isFocused,
        shape: t.shapes.large,
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: own.background ?? c.surfaceContainerHigh,
            shape: t.shapes.large.copyWith(side: own.side ?? BorderSide.none),
          ),
          child: ClipPath(
            clipper: ShapeBorderClipper(
              shape: t.shapes.large,
              textDirection: Directionality.of(context),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label != null || copyable)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: ExpressiveSpacing.s16,
                      end: ExpressiveSpacing.s8,
                      top: ExpressiveSpacing.s8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label ?? '',
                            style: t.type.titleSmall.copyWith(
                              color: c.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (copyable)
                          ExpressiveTextButton(
                            size: ExpressiveButtonSize.extraSmall,
                            icon: ExpressiveSwap<bool>(
                              value: details.copied,
                              builder: (context, copied) => ExpressiveIcon(
                                copied
                                    ? ExpressiveSymbols.check
                                    : ExpressiveSymbols.contentCopy,
                              ),
                            ),
                            onPressed: details.copy,
                            child: ExpressiveSwap<bool>(
                              value: details.copied,
                              builder: (context, copied) =>
                                  Text(copied ? copiedWord : copyWord),
                            ),
                          ),
                      ],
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
        DiagnosticsProperty<ExpressiveComponentThemeData>(
          'style',
          style,
          defaultValue: null,
        ),
      );
  }
}
