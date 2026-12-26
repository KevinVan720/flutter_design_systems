import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../chrome_metrics.dart';
import '../../style.dart';
import '../../theme.dart';
import '../icon-button/icon_button.dart';
import '../pressable/pressable.dart';
import '../swap/swap.dart';

export 'package:ui_core/ui_core.dart' show RawCodeLine, RawLineChange;

/// Code to read and to copy: a command, a key, a file, or a change to one
/// ([LedgerCodeBlock.lines]). It is ruled paper with a double
/// margin line, set in the mono, its name and a copy button at the head.
///
/// Long lines scroll sideways together, by the arrow keys as well, or [wrap].
/// A line a change adds or
/// takes away stands on its colour behind a `+` or a `−`, and a screen
/// reader hears which. The copy leaves out the numbers, the signs and the
/// lines taken away. Colouring the language is the app's, through
/// [RawCodeLine.span].
///
/// ```dart
/// LedgerCodeBlock('flutter pub add ui_core', label: 'Terminal')
/// ```
class LedgerCodeBlock extends StatelessWidget {
  /// [code] as it stands.
  LedgerCodeBlock(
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
  const LedgerCodeBlock.lines(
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

  /// This part's style, over [LedgerComponentThemes.codeBlock]: the panel's
  /// `backgroundColor` and `sideColor`, the code's `textStyle`.
  ///
  /// Reads only `backgroundColor`, `sideColor` and `textStyle`.
  final LedgerStyle? style;

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final own = RawStyleOf([
      style,
      context.ledgerTheme.components.codeBlock,
    ], const {});
    final type = t.amount
        .copyWith(
          fontSize: 13,
          height: 20 / 13,
          fontWeight: FontWeight.w400,
          letterSpacing: 0,
          color: t.textPrimary,
        )
        .merge(own.textStyle);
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
      textStyle: type,
      numberStyle: TextStyle(color: t.textTertiary),
      // The scroll bar stands in the strip under the last line.
      padding: const EdgeInsets.fromLTRB(
        LedgerSpacing.s12,
        0,
        LedgerSpacing.s12,
        LedgerSpacing.s8,
      ),
      rowColor: (change) =>
          change == RawLineChange.added ? t.successSubtle : t.dangerSubtle,
      signColor: (change) =>
          change == RawLineChange.added ? t.success : t.danger,
      builder: (context, details, child) => LedgerFocusRing(
        borderRadius: BorderRadius.zero,
        color: t.textPrimary,
        shown: details.isFocused,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: own.backgroundColor ?? t.surface,
            border: Border.all(color: own.sideColor ?? t.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (label != null || copyable)
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: t.headRule)),
                  ),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: _headHeight),
                    padding: const EdgeInsetsDirectional.only(
                      start: LedgerSpacing.s16,
                      end: LedgerSpacing.s12,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            label ?? '',
                            style: t.meta.colored(t.textSecondary),
                          ),
                        ),
                        if (copyable)
                          LedgerIconButton(
                            LedgerSwap<bool>(
                              value: details.copied,
                              builder: (context, copied) => Icon(
                                copied ? LucideIcons.check : LucideIcons.copy,
                              ),
                            ),
                            semanticLabel: details.copied
                                ? copiedWord
                                : copyWord,
                            style: const LedgerStyle(
                              fixedSize: WidgetStatePropertyAll(
                                Size.square(LedgerChromeMetrics.iconGlyph),
                              ),
                            ),
                            onPressed: details.copy,
                          ),
                      ],
                    ),
                  ),
                ),
              CustomPaint(
                painter: _RuledPaper(
                  line:
                      MediaQuery.textScalerOf(context)
                          .scale(type.fontSize ?? 13) *
                      (type.height ?? 1),
                  rule: t.hairline,
                  margin: t.danger,
                  rtl: textDirection == TextDirection.rtl,
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(
                    start: _RuledPaper.marginEnd,
                  ).resolve(textDirection ?? TextDirection.ltr),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Room under the copy button for its focus rule.
  static const double _headHeight = 44;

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
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }
}

// Feint lines under each line of code and the page's double margin line where
// the lines start: the left for code, in any language.
class _RuledPaper extends CustomPainter {
  const _RuledPaper({
    required this.line,
    required this.rule,
    required this.margin,
    required this.rtl,
  });

  final double line;
  final Color rule;
  final Color margin;
  final bool rtl;

  /// How far in the margin's second line ends.
  static const double marginEnd = 16;

  @override
  void paint(Canvas canvas, Size size) {
    final feint = Paint()..color = rule;
    for (var y = line; y < size.height - 1; y += line) {
      canvas.drawRect(Rect.fromLTWH(0, y - 1, size.width, 1), feint);
    }
    final red = Paint()..color = margin.withValues(alpha: margin.a * .45);
    for (final x in const [marginEnd - 4, marginEnd - 1]) {
      final left = rtl ? size.width - x - 1 : x;
      canvas.drawRect(Rect.fromLTWH(left, 0, 1, size.height), red);
    }
  }

  @override
  bool shouldRepaint(_RuledPaper old) =>
      old.line != line ||
      old.rule != rule ||
      old.margin != margin ||
      old.rtl != rtl;
}
