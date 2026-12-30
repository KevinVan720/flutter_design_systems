import 'package:flutter/widgets.dart';

import '../book_marks.dart';
import '../chrome_metrics.dart';
import '../theme.dart';

/// The line above a total, as [LedgerRules.totals] of the theme sets it;
/// [color] replaces its colour.
Widget ledgerTotalRule(LedgerThemeData t, {Color? color}) => ExcludeSemantics(
  child: Container(
    height: LedgerChromeMetrics.doubleRule,
    decoration: switch (t.marks.rules.totals) {
      LedgerTotalRule.double => BoxDecoration(
        border: Border(
          top: BorderSide(color: color ?? t.headRule),
          bottom: BorderSide(color: color ?? t.headRule),
        ),
      ),
      LedgerTotalRule.single => BoxDecoration(
        border: Border(top: BorderSide(color: color ?? t.headRule)),
      ),
      LedgerTotalRule.none => null,
    },
  ),
);

/// A total with two lines below it, if [LedgerRules.underlineTotals] of the
/// theme asks for them.
Widget ledgerClosedFigure(LedgerThemeData t, Widget figure) =>
    !t.marks.rules.underlineTotals
    ? figure
    : Container(
        padding: const EdgeInsets.only(bottom: _apart),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: t.headRule)),
        ),
        child: Container(
          padding: const EdgeInsets.only(bottom: _under),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: t.headRule)),
          ),
          child: figure,
        ),
      );

const double _apart = 2;
const double _under = 1;

/// Paints the lines of the paper behind a page.
class LedgerPaperPainter extends CustomPainter {
  /// Paints [grain] in [color].
  const LedgerPaperPainter({
    required this.grain,
    required this.color,
    required this.marginColor,
    required this.rtl,
    this.margin,
  });

  /// Which lines there are.
  final LedgerPaperGrain grain;

  /// The colour of the lines.
  final Color color;

  /// Where the line at the start of the page is; null for none.
  final double? margin;

  /// The colour of that line.
  final Color marginColor;

  /// Whether the start is at the right.
  final bool rtl;

  /// Whether there is anything to paint.
  static bool draws(LedgerPaper paper, LedgerRules rules) =>
      paper.grain != LedgerPaperGrain.plain || rules.margin;

  @override
  void paint(Canvas canvas, Size size) {
    final hair = Paint()
      ..color = color
      ..strokeWidth = 1;
    switch (grain) {
      case LedgerPaperGrain.plain:
        break;
      case LedgerPaperGrain.laid:
        final close = Paint()
          ..color = color.withValues(alpha: color.a * .5)
          ..strokeWidth = 1;
        for (var y = 1.5; y < size.height; y += 3) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), close);
        }
        for (var x = 13.5; x < size.width; x += 26) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), hair);
        }
      case LedgerPaperGrain.feint:
        for (var y = 23.5; y < size.height; y += 24) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), hair);
        }
      case LedgerPaperGrain.quadrille:
        for (var y = 15.5; y < size.height; y += 16) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), hair);
        }
        for (var x = 15.5; x < size.width; x += 16) {
          canvas.drawLine(Offset(x, 0), Offset(x, size.height), hair);
        }
    }
    final at = margin;
    if (at != null) {
      final rule = Paint()
        ..color = marginColor
        ..strokeWidth = 1;
      for (final x in [at + .5, at + _marginApart + .5]) {
        final dx = rtl ? size.width - x : x;
        canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), rule);
      }
    }
  }

  static const double _marginApart = 3;

  @override
  bool shouldRepaint(LedgerPaperPainter old) =>
      old.grain != grain ||
      old.color != color ||
      old.margin != margin ||
      old.marginColor != marginColor ||
      old.rtl != rtl;
}
