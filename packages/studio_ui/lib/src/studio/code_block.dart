import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'button.dart';
import 'component_themes.dart';
import 'parts/fonts.dart';
import 'surface.dart';
import 'swap.dart';
import 'theme.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and copy, as a command, a file or a change to one
/// ([StudioCodeBlock.lines]), with a name and a button to copy it.
///
/// In a change, added lines have a `+` and removed ones a `−`, and a screen
/// reader says which are which. Copying leaves out the numbers, these signs and
/// the removed lines. Long lines scroll sideways, unless [wrap] is true. To
/// colour the code, use [RawCodeLine.span].
///
/// ```dart
/// StudioCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class StudioCodeBlock extends StatelessWidget {
  /// A block with [code].
  StudioCodeBlock(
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
  const StudioCodeBlock.lines(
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

  /// What the code is, as its language or the name of its file.
  final String? label;

  /// Whether the lines have numbers.
  final bool lineNumbers;

  /// Whether long lines wrap instead of scrolling.
  final bool wrap;

  /// The direction of the lines. Null is from left to right, as for code. For
  /// other text, as a changed paragraph, give the direction of its language.
  final TextDirection? textDirection;

  /// Whether it has a button to copy the code.
  final bool copyable;

  /// Called when the code has been copied.
  final VoidCallback? onCopy;

  /// The label of the button to copy; null says it in the user's language.
  final String? copyLabel;

  /// The label of the button just after copying; null says it in the user's
  /// language.
  final String? copiedLabel;

  /// Its style, over [StudioComponentThemes.codeBlock].
  ///
  /// Uses only `backgroundColor`, `foregroundColor`, `sideColor`, `side`,
  /// `shape`, `borderRadius`, `corners`, `depth`, `shadows` and `textStyle`,
  /// which is for the code.
  final StudioStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = StudioTheme.of(context);
    final c = theme.colors;
    final layered = RawStyleOf([style, theme.components.codeBlock], const {});
    final glass = layered
        .on(c.displayDecoration.copyWith(radius: theme.radiusDisplay))
        .resolveCorners(theme);
    final ink = glass.foreground ?? c.onDisplay;
    final label = this.label;
    final words = RawWidgetsLocalizations.of(context);
    final copyWord = copyLabel ?? words.copyButtonLabel;
    final copiedWord = copiedLabel ?? words.copiedLabel;
    Color toneOf(RawLineChange change) =>
        change == RawLineChange.added ? c.indicator : c.danger;
    return RawCodeBlock(
      lines: lines,
      lineNumbers: lineNumbers,
      wrap: wrap,
      textDirection: textDirection,
      onCopy: onCopy,
      copiedLabel: copiedWord,
      textStyle: TextStyle(
        inherit: false,
        fontFamily: studioRegisteredFamily(studioCodeFontFamily),
        fontFamilyFallback: theme.textTheme.body.fontFamilyFallback,
        leadingDistribution: TextLeadingDistribution.even,
        textBaseline: TextBaseline.alphabetic,
        fontSize: 14,
        height: 22 / 14,
        fontWeight: FontWeight.w400,
        letterSpacing: 0,
        color: ink,
      ).merge(layered.textStyle),
      numberStyle: TextStyle(color: c.onDisplayMuted),
      padding: const EdgeInsets.symmetric(
        horizontal: StudioSpacing.regular,
        vertical: StudioSpacing.medium,
      ),
      rowColor: (change) => toneOf(change).withValues(alpha: .2),
      signColor: (change) => ink,
      builder: (context, details, child) => StudioSurface(
        decoration: glass.copyWith(
          focus: c.focusRing.withValues(alpha: details.isFocused ? 1 : 0),
        ),
        child: StudioGroundScope(
          ground: StudioGround.glass,
          child: RawClipRRect(
            borderRadius:
                glass.borderRadius ?? BorderRadius.circular(glass.radius),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (label != null || copyable)
                  DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: c.displayLine)),
                    ),
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(
                        start: StudioSpacing.regular,
                        end: StudioSpacing.small,
                      ),
                      child: Row(
                        spacing: StudioSpacing.small,
                        children: [
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: StudioSpacing.small,
                              ),
                              child: Text(
                                label ?? '',
                                style: theme.textTheme.secondary,
                              ),
                            ),
                          ),
                          if (copyable)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: StudioSpacing.tight,
                              ),
                              child: StudioButton.text(
                                StudioSwap<bool>(
                                  value: details.copied,
                                  builder: (context, copied) =>
                                      Text(copied ? copiedWord : copyWord),
                                ),
                                onPressed: details.copy,
                                style: const StudioStyle(
                                  padding: WidgetStatePropertyAll(
                                    EdgeInsets.symmetric(
                                      horizontal: StudioSpacing.small,
                                    ),
                                  ),
                                ),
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
        DiagnosticsProperty<StudioStyle>('style', style, defaultValue: null),
      );
  }
}
