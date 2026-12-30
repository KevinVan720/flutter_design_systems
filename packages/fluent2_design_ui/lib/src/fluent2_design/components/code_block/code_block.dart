import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../icons.dart';
import '../../theme.dart';
import '../button/button.dart';
import '../pressable/pressable.dart';
import '../swap/swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy, such as a command or a file. With
/// [Fluent2CodeBlock.lines] it also shows changes, with added and removed
/// lines.
///
/// It doesn't colour the code by itself; give coloured text with
/// [RawCodeLine.span].
///
/// ```dart
/// Fluent2CodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class Fluent2CodeBlock extends StatelessWidget {
  /// Shows [code].
  Fluent2CodeBlock(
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

  /// Shows [lines], which can be added, removed or coloured.
  const Fluent2CodeBlock.lines(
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

  /// A title, such as the language or the name of the file.
  final String? label;

  /// Whether the lines are numbered.
  final bool lineNumbers;

  /// Whether long lines wrap; otherwise they scroll sideways.
  final bool wrap;

  /// The direction of the text; left to right when null, as code is.
  final TextDirection? textDirection;

  /// Whether there is a button to copy the code. Removed lines aren't copied.
  final bool copyable;

  /// Called after the code was copied.
  final VoidCallback? onCopy;

  /// The label of the copy button; "Copy" in the app's language when null.
  final String? copyLabel;

  /// The label just after copying; "Copied" in the app's language when null.
  final String? copiedLabel;

  /// Its style, over [Fluent2ComponentThemes.codeBlock].
  ///
  /// Uses only `backgroundColor`, `sideColor` and `textStyle`.
  final Fluent2Style? style;

  @override
  Widget build(BuildContext context) {
    final t = context.fluent2Theme;
    final own = RawStyleOf([
      style,
      context.fluent2Theme.components.codeBlock,
    ], const {});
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
      textStyle: t.code.merge(own.textStyle),
      numberStyle: TextStyle(color: t.colors.neutralForeground3),
      padding: EdgeInsets.all(t.spacing.m),
      rowColor: (change) => change == RawLineChange.added
          ? t.colors.statusSuccessBackground1
          : t.colors.statusDangerBackground1,
      signColor: (change) => change == RawLineChange.added
          ? t.colors.statusSuccessForeground1
          : t.colors.statusDangerForeground1,
      builder: (context, details, child) => Stack(
        fit: StackFit.passthrough,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: own.backgroundColor ?? t.colors.neutralBackground3,
              borderRadius: BorderRadius.circular(t.radiusMedium),
            ),
            // The stroke runs over the changed lines' colour.
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                border: Border.all(
                  color: own.sideColor ?? t.colors.neutralStroke2,
                ),
                borderRadius: BorderRadius.circular(t.radiusMedium),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(t.radiusMedium),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (label != null || copyable)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start: t.spacing.m,
                          end: t.spacing.xs,
                          top: t.spacing.xs,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                label ?? '',
                                style: t.caption1.c(
                                  t.colors.neutralForeground2,
                                ),
                              ),
                            ),
                            if (copyable)
                              Fluent2Button(
                                appearance: Fluent2ButtonAppearance.subtle,
                                size: Fluent2ButtonSize.small,
                                icon: Fluent2Swap<bool>(
                                  value: details.copied,
                                  builder: (context, copied) => Icon(
                                    copied
                                        ? Fluent2Icons.checkmark
                                        : Fluent2Icons.copy,
                                  ),
                                ),
                                onPressed: details.copy,
                                child: Fluent2Swap<bool>(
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
          if (details.isFocused)
            const Positioned.fill(
              child: IgnorePointer(child: Fluent2FocusRing()),
            ),
        ],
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
        DiagnosticsProperty<Fluent2Style>('style', style, defaultValue: null),
      );
  }
}
