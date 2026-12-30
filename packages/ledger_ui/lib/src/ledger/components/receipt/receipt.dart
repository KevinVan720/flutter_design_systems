import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../../parts/corners.dart';
import '../../parts/narrow.dart';
import '../../parts/styled.dart';
import '../../style.dart';
import '../../theme.dart';
import '../engravings/engravings.dart';
import '../money/money.dart';
import '../seal/seal.dart';
import '../structure/structure.dart';
import '../../parts/content.dart';

/// A card, for one group of a page.
///
/// ```dart
/// LedgerSlip(child: memo)
/// ```
class LedgerSlip extends StatelessWidget {
  /// A card around [child].
  const LedgerSlip({required this.child, this.padding, this.style, super.key});

  /// What is on it.
  final Widget child;

  /// The space around [child]; null takes that of the style.
  final EdgeInsetsGeometry? padding;

  /// Its style, over [LedgerComponentThemes.slip].
  ///
  /// Doesn't use `textStyle` and `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(
        DiagnosticsProperty<EdgeInsetsGeometry>(
          'padding',
          padding,
          defaultValue: null,
        ),
      )
      ..add(
        DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
      );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final so = LedgerStyleOf([style, t.components.slip], const {});
    final paper = so.paper(
      RawBoxDecoration(
        color: t.surface,
        borderRadius: ledgerRadius(t, so, RawCorner.medium),
        boxShadow: t.paperShadow,
      ),
    );
    // A card for the keyline check: what is printed on it starts and ends
    // on its side room.
    return Container(
      constraints: so.sized(const BoxConstraints()),
      padding: padding ?? so.padding(Directionality.of(context)),
      decoration: paper,
      child: _SlipCorners(
        corners: paper.borderRadius ?? BorderRadius.zero,
        child: child,
      ),
    );
  }
}

// The corners of the slip a band is printed on: its band's top corners
// are the slip's own, an app's included.
class _SlipCorners extends InheritedWidget {
  const _SlipCorners({required this.corners, required super.child});

  final BorderRadiusGeometry corners;

  // The top corners of the slip above [context], square at the foot; a
  // band outside a slip takes the slip's own step.
  static BorderRadius topOf(BuildContext context, LedgerThemeData t) {
    final slip = context.dependOnInheritedWidgetOfExactType<_SlipCorners>();
    final r = (slip?.corners ?? ledgerStep(t, RawCorner.medium)).resolve(
      Directionality.of(context),
    );
    return BorderRadius.only(topLeft: r.topLeft, topRight: r.topRight);
  }

  @override
  bool updateShouldNotify(_SlipCorners old) => old.corners != corners;
}

/// The padding at the sides of a receipt.
double _side(bool wide) => wide ? 36 : 20;

/// A strip of engraved waves at the top of a [LedgerSlip], as on a receipt.
///
/// Put it first in the card and give the card no padding.
///
/// ```dart
/// LedgerSlip(child: Column(children: [const LedgerSlipBand(), Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Column(children: [const LedgerSlipHead(Text('Wren · New goal'), Text('Savings')), ...fields]))]))
/// ```
class LedgerSlipBand extends StatelessWidget {
  /// A strip of waves.
  const LedgerSlipBand({this.style, super.key});

  /// Its style, over [LedgerComponentThemes.receipt]. `backgroundColor` is the
  /// colour of the waves.
  ///
  /// Uses only `backgroundColor`, `shape`, `borderRadius`, `corners`,
  /// `minimumSize`, `maximumSize` and `fixedSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    // `.receipt-band`: height 14, color var(--green), opacity .5, radius
    // var(--r-sheet) var(--r-sheet) 0 0.
    final so = LedgerStyleOf([style, t.components.receipt], const {});
    return ExcludeSemantics(
      child: ClipRRect(
        borderRadius: ledgerGivesCorners(so)
            ? ledgerRadiusOf(
                t,
                so,
                const RawCorners.only(
                  topStart: RawCorner.medium,
                  topEnd: RawCorner.medium,
                ),
                bottom: false,
              )
            : _SlipCorners.topOf(context, t),
        child: Opacity(
          opacity: .5,
          child: so.bounded(
            LedgerGuillocheBand(color: so.backgroundColor ?? t.accent),
          ),
        ),
      ),
    );
  }
}

/// A line of holes across a [LedgerSlip], where it would be torn.
///
/// ```dart
/// LedgerStub()
/// ```
class LedgerStub extends StatelessWidget {
  /// A line of holes.
  const LedgerStub({this.style, super.key});

  /// Its style, over [LedgerComponentThemes.stub].
  ///
  /// Uses only `padding`, `minimumSize`, `maximumSize` and `fixedSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final so = LedgerStyleOf([style, t.components.stub], const {});
    return ExcludeSemantics(
      child: ConstrainedBox(
        constraints: so.sized(const BoxConstraints.tightFor(height: 18)),
        child: Row(
          children: [
            CustomPaint(
              size: const Size(9, 18),
              painter: _NotchPainter(t, start: true),
            ),
            Expanded(
              child: Padding(
                padding:
                    so.padding(Directionality.of(context)) ??
                    EdgeInsets.symmetric(
                      horizontal: wide ? 22 : LedgerSpacing.s14,
                    ),
                child: const LedgerPerforation(),
              ),
            ),
            CustomPaint(
              size: const Size(9, 18),
              painter: _NotchPainter(t, start: false),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotchPainter extends CustomPainter {
  _NotchPainter(this.t, {required this.start});

  final LedgerThemeData t;
  final bool start;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Radius.circular(size.height / 2);
    // The cut reaches over the slip's 1 px edge, so the edge stops at the
    // notch rather than running across its mouth.
    final shape = RRect.fromRectAndCorners(
      Rect.fromLTWH(start ? -1 : 0, 0, size.width + 1, size.height),
      topRight: start ? r : Radius.zero,
      bottomRight: start ? r : Radius.zero,
      topLeft: start ? Radius.zero : r,
      bottomLeft: start ? Radius.zero : r,
    );
    canvas.drawRRect(shape, Paint()..color = t.background);
    // `inset ∓1px 0 0 rgba(20, 26, 31, .08)`: a hair along its round edge.
    canvas
      ..save()
      ..clipRRect(shape)
      ..drawRRect(
        shape.shift(Offset(start ? -1 : 1, 0)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = const Color(0x14141A1F),
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_NotchPainter old) => old.t != t || old.start != start;
}

/// The first line of a [LedgerSlip]: what it is, and its number or date.
///
/// ```dart
/// LedgerSlipHead(Text('Wren · New goal'), Text('Savings'))
/// ```
class LedgerSlipHead extends StatelessWidget {
  /// A line from [start] to [end].
  const LedgerSlipHead(this.start, this.end, {this.style, super.key});

  /// What it is.
  final Widget start;

  /// Its number, date or class.
  final Widget end;

  /// Its style, over [LedgerComponentThemes.receipt].
  ///
  /// Uses only `foregroundColor`, `padding` and `textStyle`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('start', start))
      ..add(ledgerSlotProperty('end', end));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    // `.receipt-head .meta`: set 11 (no words under
    // 11 px), on the meta's 16px line (`.meta`: 11px/16px);
    // `.receipt-head`: padding 12px 0 18px (16px 0 26px from 1024), gap 12px.
    final so = LedgerStyleOf([this.style, t.components.receipt], const {});
    final style = so.textStyleOver(t.meta.sized(11).line(16));
    final larger = MediaQuery.textScalerOf(context).scale(1) > 1;
    return Padding(
      padding:
          so.padding(Directionality.of(context)) ??
          EdgeInsets.only(
            top: wide ? LedgerSpacing.s16 : LedgerSpacing.s12,
            bottom: wide ? 26 : 18,
          ),
      // At a large text size the end turns under the start when the two do
      // not fit one line, rather than squeeze the kind's words apart.
      child: larger
          ? Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: LedgerSpacing.s12,
              runSpacing: LedgerSpacing.s2,
              children: [
                ledgerText(start, upper: true, style: style),
                ledgerText(end, upper: true, style: style),
              ],
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: LedgerSpacing.s12,
              children: [
                Flexible(child: ledgerText(start, upper: true, style: style)),
                ledgerText(end, upper: true, style: style),
              ],
            ),
    );
  }
}

/// The receipt of a payment: who it was with, the amount, a stamp and the
/// details.
///
/// ```dart
/// LedgerReceipt(kind: Text('Wren · Transaction'), number: Text('No. T280812BLUE'), leading: const LedgerMonogram('Blue Fern Café', size: LedgerMonogramSize.record), name: Text('Blue Fern Café'), subtitle: Text('Dining out · Wren Card ··7730'), figure: const LedgerFigure(-6.75), seal: const LedgerSeal(kicker: Text('Wren Card'), value: Text('Pending'), foot: Text('Oct 28'), tone: LedgerSealTone.plain), details: const [LedgerKeyValue(Text('Status'), Text('Pending'))])
/// ```
class LedgerReceipt extends StatelessWidget {
  /// A receipt for [name].
  const LedgerReceipt({
    required this.kind,
    required this.number,
    required this.leading,
    required this.name,
    required this.subtitle,
    required this.figure,
    required this.seal,
    required this.details,
    this.style,
    super.key,
  });

  /// What it is, such as "Transaction".
  final Widget kind;

  /// Its number.
  final Widget number;

  /// What is before the name, usually a [LedgerMonogram].
  final Widget leading;

  /// The shop or the person.
  final Widget name;

  /// The text below the name.
  final Widget subtitle;

  /// The amount; its size is set by the receipt.
  final LedgerFigure figure;

  /// The stamp; its size is set by the receipt.
  final LedgerSeal seal;

  /// The rows of details, usually [LedgerKeyValue]s.
  final List<Widget> details;

  /// The width from which the desktop layout is used.
  static const double _deskFrom = 520;

  /// The space between the amount and the stamp.
  static const double _figureSealGap = LedgerSpacing.s12;

  /// Its style, over [LedgerComponentThemes.receipt].
  ///
  /// Doesn't use `iconSize`.
  final LedgerStyle? style;

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ledgerSlotProperty('kind', kind))
      ..add(ledgerSlotProperty('number', number))
      ..add(ledgerSlotProperty('name', name))
      ..add(ledgerSlotProperty('subtitle', subtitle))
      ..add(DiagnosticsProperty<LedgerFigure>('figure', figure))
      ..add(DiagnosticsProperty<LedgerSeal>('seal', seal));
    properties.add(
      DiagnosticsProperty<LedgerStyle>('style', style, defaultValue: null),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) =>
        LedgerLayout.isWide(context) && box.maxWidth < _deskFrom
        ? LedgerNarrowScope(child: Builder(builder: _build))
        : _build(context),
  );

  Widget _build(BuildContext context) {
    final t = context.ledgerTheme;
    final wide = LedgerLayout.isWide(context);
    final side = _side(wide);
    final size = wide
        ? LedgerSealSize.receipt.desk
        : LedgerSealSize.receipt.phone;
    final stamp = LedgerSeal(
      kicker: seal.kicker,
      value: seal.value,
      foot: seal.foot,
      tone: seal.tone,
      size: LedgerSealSize.receipt,
    );
    // `.receipt .seal`: margin 0 -4px -6px 0 (0 4px 0 0 from 1024). Its
    // ring ends on the slip's side room here, as the details' values do:
    // Ledger's 4 past it on a phone (4 short from 1024) read as nearly
    // aligned, not as stamped. It still sinks 6 into the stub's room.
    // An oval or a box stamp stands wider than tall.
    final across = size * t.marks.stamp.shape.aspect;
    final pressed = wide
        ? SizedBox(width: across, height: size, child: stamp)
        : SizedBox(
            width: across,
            height: size - 6,
            child: OverflowBox(
              alignment: Alignment.topLeft,
              minWidth: across,
              maxWidth: across,
              minHeight: size,
              maxHeight: size,
              child: stamp,
            ),
          );
    final so = LedgerStyleOf([style, t.components.receipt], const {});
    final name0 = so.textStyleOver(
      wide ? t.title.sized(40).line(42) : t.title.line(32),
    );
    return LedgerSlip(
      style: ledgerLayered(style, t.components.receipt),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const LedgerSlipBand(),
          Padding(
            padding:
                so.padding(Directionality.of(context)) ??
                EdgeInsets.fromLTRB(
                  side,
                  0,
                  side,
                  wide ? LedgerSpacing.s8 : LedgerSpacing.s6,
                ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LedgerSlipHead(kind, number),
                Row(
                  spacing: LedgerSpacing.s14,
                  children: [
                    leading,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: ledgerText(name, style: name0),
                          ),
                          const SizedBox(height: LedgerSpacing.s4),
                          ledgerText(subtitle, style: t.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: EdgeInsets.only(
                    top: wide ? 36 : 28,
                    bottom: wide ? 30 : 22,
                  ),
                  child: LayoutBuilder(
                    builder: (context, row) => Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      spacing: _figureSealGap,
                      children: [
                        // The figure stands whole (`white-space: nowrap`);
                        // when it and the seal overrun the row, as a
                        // paycheck's +$3,412.50 does on a phone, the seal
                        // gives way into the slip's side (`.seal { flex:
                        // none }` overflowing), its round pressed in full.
                        // A figure wider than the row itself (seven
                        // figures at a large text size) is set smaller to
                        // fit, never cut.
                        LimitedBox(
                          maxWidth: math.max(0, row.maxWidth - _figureSealGap),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: AlignmentDirectional.bottomStart,
                            child: LedgerFigure(
                              figure.amount,
                              size: LedgerFigureSize.receipt,
                              tone: figure.tone,
                              showSign: figure.showSign,
                              showCents: figure.showCents,
                            ),
                          ),
                        ),
                        Flexible(child: pressed),
                      ],
                    ),
                  ),
                ),
                _Bleed(side: side, child: const LedgerStub()),
                Padding(
                  padding: const EdgeInsets.only(bottom: LedgerSpacing.s6),
                  child: LedgerRows(children: details),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws its child up to the edges of the card.
class _Bleed extends StatelessWidget {
  const _Bleed({required this.side, required this.child});

  final double side;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => OverflowBox(
      alignment: Alignment.center,
      minWidth: box.maxWidth + 2 * side,
      maxWidth: box.maxWidth + 2 * side,
      // Its own height is the child's: in a column (unbounded) the box
      // would otherwise try to be infinitely tall.
      fit: OverflowBoxFit.deferToChild,
      child: child,
    ),
  );
}
