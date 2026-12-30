import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../material/dressed.dart';
import '../material/metal.dart';
import '../material/paint.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// The middle of the numbers of the font Jost above the baseline, as a part of
/// the font size.
const double _figureMiddle = 0.3555;

/// A value in large numbers behind glass, as a clock, a counter or a total. The
/// numbers have equal width and are lit, or dim when [lit] is false. It takes
/// no input.
///
/// ```dart
/// StreamlineReadout(
///   child: Text('01:42:05'),
/// )
/// ```
///
/// {@category Display}
class StreamlineReadout extends StatelessWidget {
  /// A readout with [child].
  const StreamlineReadout({
    super.key,
    required this.child,
    this.lit = true,
    this.padding = const EdgeInsets.fromLTRB(20, 12, 20, 12),
    this.style,
  });

  /// The value, usually a [Text].
  final Widget child;

  /// Whether the numbers are lit. Set it to false for a clock that has stopped.
  final bool lit;

  /// The space between the edge and [child].
  final EdgeInsetsGeometry padding;

  /// Its style, over [StreamlineThemeData.readoutStyle]. Uses only its effects
  /// ([StreamlineFinishStyle.asStyle], [StreamlineEffects.asStyle]).
  final StreamlineStyle? style;

  @override
  Widget build(BuildContext context) => dressed(context, [
    style,
    StreamlineTheme.of(context).readoutStyle,
  ], _build);

  Widget _build(BuildContext context) {
    final m = Metal.of(context);
    final style = m.theme.textTheme.display.copyWith(
      color: m.figures(lit: lit),
      fontFeatures: const [FontFeature.tabularFigures()],
    );
    final size = MediaQuery.textScalerOf(context).scale(style.fontSize ?? 25);
    return StreamlinePaint(
      painter: _ReadoutPainter(m, streamlineSeated(context, StreamlineReadout)),
      child: _FiguresCentred(
        padding: padding.resolve(Directionality.of(context)),
        middle: size * _figureMiddle,
        child: DefaultTextStyle.merge(
          style: style,
          // A clock's figures change every second: only they repaint.
          child: RepaintBoundary(child: child),
        ),
      ),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(
      FlagProperty('lit', value: lit, ifFalse: 'dim', defaultValue: true),
    );
  }
}

class _ReadoutPainter extends CustomPainter {
  _ReadoutPainter(this.m, this.seated);

  final Metal m;
  final bool seated;

  @override
  void paint(Canvas c, Size s) =>
      m.instrument(c, rr(Offset.zero & s, m.corner(14)), seated);

  @override
  bool shouldRepaint(_ReadoutPainter old) => old.m != m || old.seated != seated;
}

/// Puts the middle of the numbers of [child], which is [middle] above their
/// baseline, in the middle of the box.
class _FiguresCentred extends SingleChildRenderObjectWidget {
  const _FiguresCentred({
    required this.padding,
    required this.middle,
    super.child,
  });

  final EdgeInsets padding;
  final double middle;

  @override
  _RenderFiguresCentred createRenderObject(BuildContext context) =>
      _RenderFiguresCentred(padding, middle);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFiguresCentred renderObject,
  ) => renderObject
    ..padding = padding
    ..middle = middle;
}

class _RenderFiguresCentred extends RenderShiftedBox {
  _RenderFiguresCentred(this._padding, this._middle) : super(null);

  EdgeInsets get padding => _padding;
  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  double get middle => _middle;
  double _middle;
  set middle(double value) {
    if (value == _middle) return;
    _middle = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      (child?.getMinIntrinsicWidth(height) ?? 0) + padding.horizontal;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      (child?.getMaxIntrinsicWidth(height) ?? 0) + padding.horizontal;

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(width) ?? 0) + padding.vertical;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(width) ?? 0) + padding.vertical;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final inner = child?.getDryLayout(constraints.deflate(padding).loosen());
    return constraints.constrain(
      (inner ?? Size.zero) + Offset(padding.horizontal, padding.vertical),
    );
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.constrain(Size(padding.horizontal, padding.vertical));
      return;
    }
    c.layout(constraints.deflate(padding).loosen(), parentUsesSize: true);
    size = constraints.constrain(
      c.size + Offset(padding.horizontal, padding.vertical),
    );
    final baseline = c.getDistanceToBaseline(
      TextBaseline.alphabetic,
      onlyReal: true,
    );
    final data = c.parentData! as BoxParentData;
    data.offset = Offset(
      padding.left,
      size.height / 2 -
          (_shrunkMiddle(c) ??
              (baseline == null ? c.size.height / 2 : baseline - middle)),
    );
  }

  // Where the middle of the figures is in [c] if it draws them smaller to fit,
  // about its own middle; null if they are whole. Its baseline can't tell: a
  // [FittedBox] gives that of the whole figures, a [RawStatValue] its own.
  double? _shrunkMiddle(RenderBox c) {
    final figures = _figuresOf(c);
    if (figures == null) return null;
    final whole = figures.getDryLayout(figures.constraints);
    final baseline = figures.getDryBaseline(
      figures.constraints,
      TextBaseline.alphabetic,
    );
    if (baseline == null || c.size.width > whole.width - .01) return null;
    final shrunk = c.size.width / whole.width;
    return c.size.height / 2 + (baseline - middle - whole.height / 2) * shrunk;
  }

  static RenderParagraph? _figuresOf(RenderObject at) {
    if (at is RenderParagraph) return at;
    RenderParagraph? found;
    at.visitChildren((child) => found ??= _figuresOf(child));
    return found;
  }
}
