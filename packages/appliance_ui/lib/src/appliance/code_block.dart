import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'fonts.dart';
import 'material.dart';
import 'shared/window.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([ApplianceCodeBlock.lines]). It stands on a display let into a plate, with
/// its name and a copy button over the glass, a line that a change adds in the
/// signal's light behind a `+`, one it takes away in a red one behind a `−`.
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap]. A
/// screen reader hears which lines a change adds and takes away. The copy
/// leaves out the numbers, the signs and the lines taken away. Colouring the
/// language is the app's, through [RawCodeLine.span].
///
/// ```dart
/// ApplianceCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class ApplianceCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  ApplianceCodeBlock(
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
  const ApplianceCodeBlock.lines(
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

  /// This part's style, over [ApplianceThemeData.codeBlockStyle]: the
  /// display's, `textStyle` the code's.
  ///
  /// Reads only `fill`, `foreground`, `edge`, `side`, `shape`, `borderRadius`,
  /// `corners`, `depth`, `shadows` and `textStyle`.
  final ApplianceStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ApplianceTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.codeBlockStyle], const {});
    final glass = layered
        .on(
          applianceWindowDecoration(
            theme,
            ApplianceSurfaceDecoration.well(
              c,
              fill: c.display,
              radius: theme.radiusWell,
            ),
          ),
          colors: c,
        )
        .resolveCorners(theme, Directionality.of(context));
    final ink = layered.foregroundColor ?? c.onDisplay;
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.displaySignal : c.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        inherit: false,
        fontFamily: applianceRegisteredFamily(applianceCodeFontFamily),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        leadingDistribution: TextLeadingDistribution.even,
        textBaseline: TextBaseline.alphabetic,
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: applianceDisplayFaint(c, .6)),
      padding: const EdgeInsets.symmetric(
        horizontal: ApplianceSpacing.medium,
        vertical: ApplianceSpacing.medium,
      ),
      rowColor: (change) => toneOf(change).withValues(alpha: .18),
      signColor: (change) => ink,
      builder: (context, details, child) {
        final window = ApplianceSurface(
          decoration: glass.copyWith(
            focus: details.isFocused ? c.focus : c.focus.withValues(alpha: 0),
          ),
          child: ApplianceGroundScope(
            ground: ApplianceGround.well,
            child: ClipRRect(
              borderRadius: glass.borderRadius ?? glass.radius,
              child: applianceWindowFigures(theme, child),
            ),
          ),
        );
        if (label == null && !copyable) return window;
        return ApplianceSurface(
          decoration: ApplianceSurfaceDecoration.plate(
            c,
            radius: theme.radiusWell + ApplianceMetrics.windowInset,
          ),
          child: ApplianceGroundScope(
            ground: ApplianceGround.panel,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: ApplianceSpacing.regular,
                    end: ApplianceSpacing.small,
                  ),
                  child: Row(
                    spacing: ApplianceSpacing.small,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: ApplianceSpacing.small,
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
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: ApplianceSpacing.tight,
                          ),
                          child: ApplianceButton.text(
                            onPressed: details.copy,
                            style: const ApplianceStyle(
                              padding: WidgetStatePropertyAll(
                                EdgeInsets.symmetric(
                                  horizontal: ApplianceSpacing.small,
                                ),
                              ),
                            ),
                            child: ApplianceSwap<bool>(
                              value: details.copied,
                              builder: (context, copied) =>
                                  Text(copied ? copiedWord : copyWord),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    ApplianceMetrics.windowInset,
                    0,
                    ApplianceMetrics.windowInset,
                    ApplianceMetrics.windowInset,
                  ),
                  child: window,
                ),
              ],
            ),
          ),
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
        DiagnosticsProperty<ApplianceStyle>('style', style, defaultValue: null),
      );
  }
}
