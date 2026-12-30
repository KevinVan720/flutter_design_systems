import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/fonts.dart';
import 'grid.dart';

/// A box that lays out its [child] in device pixels, so that a text in it is
/// sharp on Pixel's grid.
///
/// [PixelText] is a [Text] in such a box, and enough for most texts. Use this
/// one for another widget with text, such as a [RichText].
///
/// Put only text in it: a padding or a size inside would be in device pixels.
///
/// ```dart
/// PixelDeviceBox(child: Text('Saved', style: PixelTheme.of(context).textTheme.body))
/// ```
///
/// {@category Grid}
class PixelDeviceBox extends StatelessWidget {
  /// A box for the text [child].
  const PixelDeviceBox({
    super.key,
    this.alignment = AlignmentDirectional.topStart,
    this.style,
    required this.child,
  });

  /// Where the text is when the box is larger.
  final AlignmentGeometry alignment;

  /// The style of the text, or the largest one of several, over the
  /// [DefaultTextStyle].
  final TextStyle? style;

  /// The text.
  final Widget child;

  /// The largest font size, in device pixels, at which letters are drawn
  /// directly. Larger ones are drawn small and then enlarged, so that their
  /// edges stay sharp.
  static const int largestGlyph = 128;

  /// How many times letters in [style] are enlarged at [devicePixelRatio]; 1
  /// when they aren't.
  static int blockScale(TextStyle? style, double devicePixelRatio) {
    final size = style?.fontSize;
    final face = PixelFace.ofFamily(style?.fontFamily);
    if (size == null || face == null) return 1;
    final fontPixel = (size * devicePixelRatio / face.em).round();
    if (fontPixel * face.em <= largestGlyph) return 1;
    for (var set = fontPixel; set >= 1; set--) {
      if (fontPixel % set == 0 && set * face.em <= largestGlyph) {
        return fontPixel ~/ set;
      }
    }
    return fontPixel;
  }

  @override
  Widget build(BuildContext context) {
    final grid = PixelGrid.of(context);
    final dpr = grid.devicePixelRatio;
    final media = MediaQuery.of(context);
    final block = blockScale(
      DefaultTextStyle.of(context).style.merge(style),
      dpr,
    );
    return _DeviceBox(
      grid: grid,
      block: block,
      alignment: alignment.resolve(Directionality.maybeOf(context)),
      child: PixelGridScope(
        grid: block == 1
            ? grid.inDevicePixels
            : PixelGrid(
                artPixel: grid.devicePixels / block,
                devicePixelRatio: 1,
              ),
        child: MediaQuery(
          data: media.copyWith(
            textScaler: _WholeScaler(dpr / block),
            devicePixelRatio: dpr,
          ),
          child: child,
        ),
      ),
    );
  }
}

// Scales a logical size to device pixels, landing on the whole number it is
// meant to be (a pixel face's sizes are whole font pixels) instead of a hair
// under it, which would move a strike or an underline by a device pixel.
class _WholeScaler extends TextScaler {
  const _WholeScaler(this.factor);

  final double factor;

  @override
  double scale(double fontSize) {
    final scaled = fontSize * factor;
    final whole = scaled.roundToDouble();
    return (scaled - whole).abs() < 1e-3 ? whole : scaled;
  }

  @override
  double get textScaleFactor => factor;

  @override
  bool operator ==(Object other) =>
      other is _WholeScaler && other.factor == factor;

  @override
  int get hashCode => factor.hashCode;
}

class _DeviceBox extends SingleChildRenderObjectWidget {
  const _DeviceBox({
    required this.grid,
    required this.block,
    required this.alignment,
    required super.child,
  });

  final PixelGrid grid;
  final int block;
  final Alignment alignment;

  @override
  _RenderDeviceBox createRenderObject(BuildContext context) =>
      _RenderDeviceBox(grid, alignment, block);

  @override
  void updateRenderObject(BuildContext context, _RenderDeviceBox renderObject) {
    renderObject
      ..grid = grid
      ..alignment = alignment
      ..block = block;
  }
}

class _RenderDeviceBox extends RenderProxyBox {
  _RenderDeviceBox(this._grid, this._alignment, this._block);

  // Device pixels a child unit takes: 1, or the block scale of large type.
  int _block;
  set block(int value) {
    if (value == _block) return;
    _block = value;
    markNeedsLayout();
    markNeedsCompositingBitsUpdate();
  }

  final LayerHandle<OffsetLayer> _shiftLayer = LayerHandle<OffsetLayer>();
  final LayerHandle<ImageFilterLayer> _blockLayer =
      LayerHandle<ImageFilterLayer>();

  @override
  bool get alwaysNeedsCompositing => _block > 1;

  @override
  void dispose() {
    _shiftLayer.layer = null;
    _blockLayer.layer = null;
    super.dispose();
  }

  PixelGrid _grid;
  set grid(PixelGrid value) {
    if (value == _grid) return;
    _grid = value;
    markNeedsLayout();
  }

  Alignment _alignment;
  set alignment(Alignment value) {
    if (value == _alignment) return;
    _alignment = value;
    markNeedsLayout();
  }

  double get _dpr => _grid.devicePixelRatio;
  int get _ap => _grid.devicePixels;

  // The child's place in the box, in device pixels: whole art pixels.
  Offset _place = Offset.zero;

  // The last snap, in logical pixels, for hit tests and transforms.
  Offset _snap = Offset.zero;

  double _down(double logical) {
    if (!logical.isFinite) return logical;
    return (logical * _dpr / _ap + 1e-6).floor() * _ap.toDouble();
  }

  // The child's constraints, in its units (device pixels over the block).
  BoxConstraints _deviceConstraints(BoxConstraints c) => BoxConstraints(
    maxWidth: _down(c.maxWidth) / _block,
    maxHeight: _down(c.maxHeight) / _block,
  );

  // A child size in device pixels.
  Size _device(Size child) => child * _block.toDouble();

  Size _logical(Size device) => Size(
    (device.width / _ap - 1e-6).ceil() * _grid.unit,
    (device.height / _ap - 1e-6).ceil() * _grid.unit,
  );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final c = child;
    if (c == null) return constraints.smallest;
    return constraints.constrain(
      _logical(_device(c.getDryLayout(_deviceConstraints(constraints)))),
    );
  }

  @override
  void performLayout() {
    final c = child;
    if (c == null) {
      size = constraints.smallest;
      return;
    }
    c.layout(_deviceConstraints(constraints), parentUsesSize: true);
    final device = _device(c.size);
    size = constraints.constrain(_logical(device));
    final roomX = size.width * _dpr - device.width;
    final roomY = size.height * _dpr - device.height;
    double place(double room, double t) =>
        room <= 0 ? 0 : ((room * (t + 1) / 2) / _ap).floor() * _ap.toDouble();
    _place = Offset(place(roomX, _alignment.x), place(roomY, _alignment.y));
  }

  // A child extent (in its units) in logical pixels, whole art pixels.
  double _intrinsic(double childExtent) => childExtent.isFinite
      ? (childExtent * _block / _ap - 1e-6).ceil() * _grid.unit
      : childExtent;

  double _deviceExtent(double logical) =>
      logical.isFinite ? logical * _dpr / _block : logical;

  @override
  double computeMinIntrinsicWidth(double height) =>
      _intrinsic(child?.getMinIntrinsicWidth(_deviceExtent(height)) ?? 0);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _intrinsic(child?.getMaxIntrinsicWidth(_deviceExtent(height)) ?? 0);

  @override
  double computeMinIntrinsicHeight(double width) => _intrinsic(
    child?.getMinIntrinsicHeight(
          width.isFinite ? _down(width) / _block : width,
        ) ??
        0,
  );

  @override
  double computeMaxIntrinsicHeight(double width) => _intrinsic(
    child?.getMaxIntrinsicHeight(
          width.isFinite ? _down(width) / _block : width,
        ) ??
        0,
  );

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final c = child;
    if (c == null) return null;
    final b = c.getDistanceToActualBaseline(baseline);
    return b == null ? null : (b * _block + _place.dy) / _dpr;
  }

  Matrix4 get _childTransform => Matrix4.identity()
    ..translateByDouble(_snap.dx, _snap.dy, 0, 1)
    ..scaleByDouble(1 / _dpr, 1 / _dpr, 1, 1)
    ..translateByDouble(_place.dx, _place.dy, 0, 1)
    ..scaleByDouble(_block.toDouble(), _block.toDouble(), 1, 1);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    transform.multiply(_childTransform);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final c = child;
    if (c == null) return false;
    return result.addWithPaintTransform(
      transform: _childTransform,
      position: position,
      hitTest: (result, position) => c.hitTest(result, position: position),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final c = child;
    if (c == null) return;
    final global = MatrixUtils.transformPoint(
      getTransformTo(null),
      Offset.zero,
    );
    _snap = _grid.snap(global);
    final transform = Matrix4.identity()
      ..scaleByDouble(1 / _dpr, 1 / _dpr, 1, 1);
    layer = context.pushTransform(needsCompositing, offset + _snap, transform, (
      context,
      offset,
    ) {
      if (_block == 1) {
        _shiftLayer.layer = null;
        _blockLayer.layer = null;
        context.paintChild(c, offset + _place);
        return;
      }
      // Set small, shown larger: every pixel copied, none smoothed. The
      // filter scales about its own origin, so the text is moved there by an
      // offset layer first; a filter layer's own offset would have the web
      // renderer bound the result about the wrong origin and cut its start.
      final k = _block.toDouble();
      final shift = (_shiftLayer.layer ??= OffsetLayer())
        ..offset = offset + _place;
      final filter = (_blockLayer.layer ??= ImageFilterLayer())
        ..imageFilter = ui.ImageFilter.matrix(
          Matrix4.diagonal3Values(k, k, 1).storage,
          filterQuality: ui.FilterQuality.none,
        );
      context.pushLayer(
        shift,
        (context, offset) => context.pushLayer(
          filter,
          (context, offset) => context.paintChild(c, offset),
          offset,
        ),
        Offset.zero,
      );
    }, oldLayer: layer as TransformLayer?);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DiagnosticsProperty<PixelGrid>('grid', _grid));
  }
}

/// A [Text] whose letters are sharp on Pixel's grid. Use it in place of a
/// [Text] everywhere in an app in Pixel.
///
/// ```dart
/// PixelText('3 books left', style: PixelTheme.of(context).textTheme.label)
/// ```
///
/// {@category Text}
class PixelText extends StatelessWidget {
  /// The text [data].
  const PixelText(
    String this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.fit = false,
  }) : textSpan = null;

  /// A text in several styles, as [Text.rich] is.
  const PixelText.rich(
    InlineSpan this.textSpan, {
    super.key,
    this.style,
    this.textAlign,
    this.textDirection,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.fit = false,
  }) : data = null;

  /// The text; null with [PixelText.rich].
  final String? data;

  /// The spans; null with [PixelText.new].
  final InlineSpan? textSpan;

  /// The style, over the [DefaultTextStyle].
  final TextStyle? style;

  /// How the lines are aligned. In a wider box, the text is also placed there.
  final TextAlign? textAlign;

  /// The direction of the text; when null, that of the text around it.
  final TextDirection? textDirection;

  /// Whether long lines wrap.
  final bool? softWrap;

  /// What happens to text that doesn't fit.
  final TextOverflow? overflow;

  /// The most lines; null for no limit.
  final int? maxLines;

  /// What a screen reader reads instead of the text.
  final String? semanticsLabel;

  /// Whether the text becomes smaller until it fits on one line, such as a
  /// timer with large text.
  ///
  /// The size changes in steps, so that the letters stay sharp. A text that is
  /// too wide at the smallest size wraps.
  final bool fit;

  @override
  Widget build(BuildContext context) {
    if (!fit) return _text(context, style);
    final around = DefaultTextStyle.of(context);
    final base = around.style.merge(style);
    final size = base.fontSize;
    if (size == null) return _text(context, style);
    final grid = PixelGrid.of(context);
    final face = PixelFace.ofFamily(base.fontFamily);
    final step = face == null ? size : face.em * grid.unit;
    final whole = (size / step).round();

    TextPainter painted(TextStyle style, {TextScaler? scaler, int? maxLines}) =>
        TextPainter(
          text: data != null
              ? TextSpan(text: data, style: style)
              : TextSpan(style: style, children: [textSpan!]),
          textDirection: textDirection ?? Directionality.of(context),
          textScaler: scaler ?? TextScaler.noScaling,
          maxLines: maxLines,
          textWidthBasis: around.textWidthBasis,
          textHeightBehavior:
              around.textHeightBehavior ??
              DefaultTextHeightBehavior.maybeOf(context),
        );

    double? widthOnOneLine;
    // The size in a box [maxWidth] wide, and whether the text wraps there.
    (double, bool) fitted(double maxWidth) {
      if (widthOnOneLine == null) {
        final painter = painted(base, maxLines: 1)..layout();
        widthOnOneLine = painter.width;
        painter.dispose();
      }
      final width = widthOnOneLine!;
      final k = _fitSteps(width, whole, maxWidth);
      return (step * k, width * k / whole > maxWidth + 1e-6);
    }

    return _FitBuilder(
      builder: (context, constraints) {
        if (!constraints.hasBoundedWidth) return _text(context, style);
        final (size, wrap) = fitted(constraints.maxWidth);
        return _text(
          context,
          face == null
              ? style
              : (style ?? const TextStyle()).copyWith(fontSize: size),
          wrap: wrap,
        );
      },
      sizeIn: (maxWidth) {
        final (size, wrap) = maxWidth.isFinite
            ? fitted(maxWidth)
            : (base.fontSize!, false);
        final shown = base.copyWith(fontSize: size);
        final block = PixelDeviceBox.blockScale(shown, grid.devicePixelRatio);
        final painter = painted(
          shown,
          scaler: _WholeScaler(grid.devicePixelRatio / block),
          maxLines: maxLines ?? (wrap ? around.maxLines : 1),
        );
        double inside(double logical) => logical.isFinite
            ? (logical / grid.unit + 1e-6).floor() * grid.devicePixels / block
            : logical;
        double outside(double extent) =>
            (extent * block / grid.devicePixels - 1e-6).ceil() * grid.unit;
        painter.layout(
          maxWidth: softWrap ?? around.softWrap
              ? inside(maxWidth)
              : double.infinity,
        );
        final taken = Size(outside(painter.width), outside(painter.height));
        final least = outside(painter.minIntrinsicWidth);
        painter.dispose();
        return (taken, least);
      },
    );
  }

  Widget _text(BuildContext context, TextStyle? style, {bool wrap = false}) {
    final maxLines = this.maxLines ?? (fit && !wrap ? 1 : null);
    final align = textAlign ?? DefaultTextStyle.of(context).textAlign;
    final alignment = switch (align) {
      TextAlign.center => AlignmentDirectional.topCenter,
      TextAlign.end => AlignmentDirectional.topEnd,
      TextAlign.right => Alignment.topRight,
      TextAlign.left => Alignment.topLeft,
      _ => AlignmentDirectional.topStart,
    };
    final text = data != null
        ? Text(
            data!,
            style: style,
            textAlign: textAlign,
            textDirection: textDirection,
            softWrap: softWrap,
            overflow: overflow,
            maxLines: maxLines,
            semanticsLabel: semanticsLabel,
          )
        : Text.rich(
            textSpan!,
            style: style,
            textAlign: textAlign,
            textDirection: textDirection,
            softWrap: softWrap,
            overflow: overflow,
            maxLines: maxLines,
            semanticsLabel: semanticsLabel,
          );
    return PixelDeviceBox(alignment: alignment, style: style, child: text);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('data', data, showName: false))
      ..add(IntProperty('maxLines', maxLines, defaultValue: null));
  }
}

/// Builds a text that fits its width, as a [LayoutBuilder] does, and can tell
/// how large it will be before that, so that it may stand in an
/// [IntrinsicHeight].
class _FitBuilder extends ConstrainedLayoutBuilder<BoxConstraints> {
  const _FitBuilder({required super.builder, required this.sizeIn});

  /// The text's size in a box as wide as this, which may be infinite, and the
  /// width of its longest word at that size.
  final (Size, double) Function(double maxWidth) sizeIn;

  @override
  _RenderFitBuilder createRenderObject(BuildContext context) =>
      _RenderFitBuilder(sizeIn);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderFitBuilder renderObject,
  ) {
    super.updateRenderObject(context, renderObject);
    renderObject.sizeIn = sizeIn;
  }
}

class _RenderFitBuilder extends RenderBox
    with
        RenderObjectWithChildMixin<RenderBox>,
        RenderObjectWithLayoutCallbackMixin,
        RenderAbstractLayoutBuilderMixin<BoxConstraints, RenderBox> {
  _RenderFitBuilder(this._sizeIn);

  (Size, double) Function(double maxWidth) _sizeIn;
  set sizeIn((Size, double) Function(double maxWidth) value) {
    if (value == _sizeIn) return;
    _sizeIn = value;
    markNeedsLayout();
  }

  @override
  double computeMinIntrinsicWidth(double height) => _sizeIn(0).$2;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _sizeIn(double.infinity).$1.width;

  @override
  double computeMinIntrinsicHeight(double width) => _sizeIn(width).$1.height;

  @override
  double computeMaxIntrinsicHeight(double width) => _sizeIn(width).$1.height;

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      constraints.constrain(_sizeIn(constraints.maxWidth).$1);

  @override
  void performLayout() {
    runLayoutCallback();
    final child = this.child;
    if (child == null) {
      size = constraints.smallest;
      return;
    }
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(child.size);
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      child?.getDistanceToActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      child?.hitTest(result, position: position) ?? false;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child case final child?) context.paintChild(child, offset);
  }
}

/// How many of [whole] steps of size a text [width] wide keeps to fit into
/// [maxWidth]; at least one.
int _fitSteps(double width, int whole, double maxWidth) {
  var k = whole;
  while (k > 1 && width * k / whole > maxWidth + 1e-6) {
    k--;
  }
  return k;
}

/// The size at which each of [texts] fits on one line of [maxWidth], so that
/// labels beside each other have the same size.
///
/// It is never larger than that of [style]. Null when [style] isn't in one of
/// Pixel's typefaces.
double? pixelFitSize(
  BuildContext context,
  Iterable<String> texts,
  TextStyle style,
  double maxWidth,
) {
  final base = DefaultTextStyle.of(context).style.merge(style);
  final face = PixelFace.ofFamily(base.fontFamily);
  final size = base.fontSize;
  if (face == null || size == null) return null;
  final step = face.em * PixelGrid.of(context).unit;
  final whole = (size / step).round();
  var widest = 0.0;
  for (final text in texts) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: base),
      textDirection: Directionality.of(context),
      maxLines: 1,
    )..layout();
    widest = math.max(widest, painter.width);
    painter.dispose();
  }
  return step * _fitSteps(widest, whole, maxWidth);
}

/// [value] rounded up to whole art pixels, and at least [least] of them.
double pixelAtLeast(PixelGrid grid, double value, int least) =>
    math.max(grid.ceilExtent(value), grid.art(least));
