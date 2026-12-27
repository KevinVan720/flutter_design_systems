import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme/theme.dart';
import 'program.dart';

/// The wall that the light of the pieces on it falls on.
///
/// A piece's light lies outside the piece. So a wall paints the light of every
/// piece in [child] at once, over its own [color] and under everything that
/// stands on it, as Material paints ink on the material below a button. The
/// light of two neighbours adds up, and it never falls over a face or a word.
///
/// Every page of a `BacklitApp` has one, and so has every card, menu, dialog
/// and sheet. A box of an app's own that pieces stand on is a wall too; a
/// plain `ColoredBox` or `DecoratedBox` would hide their light.
///
/// ```dart
/// BacklitWall(
///   color: BacklitTheme.of(context).colors.panel,
///   radius: 26,
///   child: Center(child: BacklitButton.primary(onPressed: go, child: go)),
/// )
/// ```
///
/// {@category Light}
class BacklitWall extends StatelessWidget {
  /// A wall behind [child].
  const BacklitWall({
    super.key,
    this.color,
    this.radius = 0,
    this.isPainted = true,
    this.isBounded = true,
    this.softness = 20,
    required this.child,
  });

  /// A wall that isn't seen, in front of a page, for pieces that float side by
  /// side (two buttons over a list): it takes the light of them all, so that
  /// none lies on the face of the next.
  const BacklitWall.clear({super.key, this.color, required this.child})
    : radius = 0,
      isPainted = false,
      isBounded = false,
      softness = 20;

  /// Its colour; the theme's wall when null.
  final Color? color;

  /// Its corners' radius.
  final double radius;

  /// Whether it paints its [color]; false where something else has painted it
  /// already.
  final bool isPainted;

  /// Whether light ends softly at its outline, as on a card; false for a page,
  /// where it goes on beyond the window.
  final bool isBounded;

  /// How far from its outline light begins to end, in logical pixels: a panel
  /// lets it go softly, the side of an opening stops it.
  final double softness;

  /// What stands on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => _Wall(
    color: color ?? BacklitTheme.of(context).colors.wall,
    radius: radius,
    isPainted: isPainted,
    isBounded: isBounded,
    softness: softness,
    child: child,
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color, defaultValue: null))
      ..add(DoubleProperty('radius', radius, defaultValue: 0.0));
  }
}

class _Wall extends SingleChildRenderObjectWidget {
  const _Wall({
    required this.color,
    required this.radius,
    required this.isPainted,
    required this.isBounded,
    required this.softness,
    super.child,
  });

  final Color color;
  final double radius;
  final bool isPainted;
  final bool isBounded;
  final double softness;

  @override
  RenderBacklitWall createRenderObject(BuildContext context) =>
      RenderBacklitWall(
        color: color,
        radius: radius,
        isPainted: isPainted,
        isBounded: isBounded,
        softness: softness,
      );

  @override
  void updateRenderObject(BuildContext context, RenderBacklitWall wall) => wall
    ..color = color
    ..radius = radius
    ..isPainted = isPainted
    ..isBounded = isBounded
    ..softness = softness;
}

/// A piece whose light falls on a wall. Not exported.
abstract interface class BacklitLit {
  /// The piece.
  RenderBox get box;

  /// Whether any light comes from it now.
  bool get shines;

  /// How far its light goes, in logical pixels.
  double get reach;

  /// Its light as it falls on [wall] from [place], in its own coordinates;
  /// null when none does.
  ui.Picture? lightOn(RenderBacklitWall wall, BacklitPlace place);
}

/// Where a piece stands on its wall. Not exported.
class BacklitPlace {
  /// From its top left to the wall's; null when it is more than moved.
  Offset offset = Offset.zero;

  /// How it is moved, turned or scaled, when it is more than moved.
  Matrix4? transform;

  /// What it fades with.
  double opacity = 1;

  /// The edges of what it scrolls or is clipped in, from its own top left.
  final BacklitEdges edges = BacklitEdges();

  /// The wall's outline, from the piece's top left.
  Rect outline = Rect.zero;

  double _l = 0, _t = 0, _r = 0, _b = 0;

  /// The piece, as it lies on the wall.
  Rect get piece => Rect.fromLTRB(_l, _t, _r, _b);

  /// Finds [box] on [wall]; false when it isn't painted or its light can't
  /// reach what shows.
  bool find(RenderBox box, RenderBacklitWall wall, double reach) {
    offset = Offset.zero;
    transform = null;
    opacity = 1;
    edges.clear();
    _l = 0;
    _t = 0;
    _r = box.size.width;
    _b = box.size.height;
    RenderObject child = box;
    while (!identical(child, wall)) {
      final parent = child.parent;
      if (parent == null || !parent.paintsChild(child)) return false;
      if (_isCovered(parent, child)) return false;
      _fade(parent);
      if (opacity <= 0.002) return false;
      _step.setIdentity();
      parent.applyPaintTransform(child, _step);
      _move(_step);
      final clip = parent.describeApproximatePaintClip(child);
      if (clip != null && !_cut(clip, reach)) return false;
      child = parent;
    }
    final size = wall.size;
    if (_r < -reach ||
        _b < -reach ||
        _l > size.width + reach ||
        _t > size.height + reach) {
      return false;
    }
    if (!wall.isBounded) {
      // At the wall's own edge light goes on beyond the window.
      if (edges.left <= 0.5) edges.atLeft = 0;
      if (edges.top <= 0.5) edges.atTop = 0;
      if (edges.right >= size.width - 0.5) edges.atRight = 0;
      if (edges.bottom >= size.height - 0.5) edges.atBottom = 0;
    }
    outline = Offset.zero & size;
    final turned = transform;
    if (turned == null) {
      edges
        ..left -= offset.dx
        ..top -= offset.dy
        ..right -= offset.dx
        ..bottom -= offset.dy;
      outline = outline.shift(-offset);
    } else {
      final back = Matrix4.tryInvert(turned);
      if (back == null) return false;
      final within = MatrixUtils.transformRect(
        back,
        Rect.fromLTRB(edges.left, edges.top, edges.right, edges.bottom),
      );
      edges
        ..left = within.left
        ..top = within.top
        ..right = within.right
        ..bottom = within.bottom;
      outline = MatrixUtils.transformRect(back, outline);
    }
    return true;
  }

  static final Matrix4 _step = Matrix4.identity();

  // A page under another one stays laid out, and the overlay that leaves it
  // out tells so only in what it gives a screen reader.
  static bool _isCovered(RenderObject parent, RenderObject child) {
    if (parent is! ContainerRenderObjectMixin<RenderBox, StackParentData>) {
      return false;
    }
    var isThere = false;
    parent.visitChildrenForSemantics((c) => isThere |= identical(c, child));
    return !isThere;
  }

  void _fade(RenderObject parent) {
    if (parent is RenderOpacity) {
      opacity *= parent.opacity;
    } else if (parent is RenderAnimatedOpacityMixin) {
      opacity *= parent.opacity.value;
    } else if (parent is RenderSliverOpacity) {
      opacity *= parent.opacity;
    }
  }

  void _move(Matrix4 step) {
    final by = MatrixUtils.getAsTranslation(step);
    if (by != null) {
      if (by == Offset.zero) return;
      if (transform case final turned?) {
        turned.leftTranslateByDouble(by.dx, by.dy, 0, 1);
      } else {
        offset += by;
      }
      _l += by.dx;
      _r += by.dx;
      _t += by.dy;
      _b += by.dy;
      edges
        ..left += by.dx
        ..right += by.dx
        ..top += by.dy
        ..bottom += by.dy;
      return;
    }
    final before =
        transform ?? Matrix4.translationValues(offset.dx, offset.dy, 0);
    transform = step.multiplied(before);
    final piece = MatrixUtils.transformRect(
      step,
      Rect.fromLTRB(_l, _t, _r, _b),
    );
    _l = piece.left;
    _t = piece.top;
    _r = piece.right;
    _b = piece.bottom;
    final view = MatrixUtils.transformRect(
      step,
      Rect.fromLTRB(edges.left, edges.top, edges.right, edges.bottom),
    );
    edges
      ..left = view.left
      ..top = view.top
      ..right = view.right
      ..bottom = view.bottom;
  }

  // A side counts as soon as it cuts the piece: until then the light goes on
  // over the wall beside a list, and then it ends there softly.
  bool _cut(Rect clip, double reach) {
    if (_r < clip.left - reach ||
        _l > clip.right + reach ||
        _b < clip.top - reach ||
        _t > clip.bottom + reach) {
      return false;
    }
    double share(double over) => (over / _onset).clamp(0.0, 1.0);
    final left = share(clip.left - _l);
    if (left > 0 && (edges.atLeft == 0 || clip.left > edges.left)) {
      edges
        ..left = clip.left
        ..atLeft = math.max(left, edges.atLeft);
    }
    final top = share(clip.top - _t);
    if (top > 0 && (edges.atTop == 0 || clip.top > edges.top)) {
      edges
        ..top = clip.top
        ..atTop = math.max(top, edges.atTop);
    }
    final right = share(_r - clip.right);
    if (right > 0 && (edges.atRight == 0 || clip.right < edges.right)) {
      edges
        ..right = clip.right
        ..atRight = math.max(right, edges.atRight);
    }
    final bottom = share(_b - clip.bottom);
    if (bottom > 0 && (edges.atBottom == 0 || clip.bottom < edges.bottom)) {
      edges
        ..bottom = clip.bottom
        ..atBottom = math.max(bottom, edges.atBottom);
    }
    return true;
  }

  // How far a piece is cut before its light has gone from beyond the edge.
  static const double _onset = 12;
}

/// Paints a [BacklitWall]: its colour, and the light of the pieces on it.
///
/// The light is in a layer of its own that finds each lit piece again for
/// every frame, so light goes with a list that scrolls or a panel that glides
/// while nothing is painted again.
///
/// {@category Light}
class RenderBacklitWall extends RenderProxyBox {
  /// A wall of [color].
  RenderBacklitWall({
    required this._color,
    this._radius = 0,
    this._isPainted = true,
    this._isBounded = true,
    this._softness = 20,
  });

  /// The colour the light falls on.
  Color get color => _color;
  Color _color;
  set color(Color value) {
    if (value == _color) return;
    _color = value;
    markNeedsPaint();
  }

  /// Its corners' radius.
  double get radius => _radius;
  double _radius;
  set radius(double value) {
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  /// Whether it paints its colour.
  bool get isPainted => _isPainted;
  bool _isPainted;
  set isPainted(bool value) {
    if (value == _isPainted) return;
    _isPainted = value;
    markNeedsPaint();
  }

  /// Whether light ends softly at its outline.
  bool get isBounded => _isBounded;
  bool _isBounded;
  set isBounded(bool value) {
    if (value == _isBounded) return;
    _isBounded = value;
    markNeedsPaint();
  }

  /// Whether it stands unseen in front of a page: [BacklitWall.clear].
  bool get isClear => !_isPainted && !_isBounded;

  /// How far from its outline light begins to end.
  double get softness => _softness;
  double _softness;
  set softness(double value) {
    if (value == _softness) return;
    _softness = value;
    markNeedsPaint();
  }

  final Set<BacklitLit> _pieces = {};
  final LayerHandle<_LightLayer> _light = LayerHandle<_LightLayer>();
  static final BacklitPlace _place = BacklitPlace();

  // It keeps a layer for light from the first light on.
  bool _hasLight = false;

  @override
  bool get alwaysNeedsCompositing => _hasLight;

  /// The wall [box] stands on, or null.
  static RenderBacklitWall? of(RenderObject box) {
    for (var at = box.parent; at != null; at = at.parent) {
      if (at is RenderBacklitWall) return at;
    }
    return null;
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    // The light beside a page can come at any time: its layer is there.
    if (!_hasLight && _isPage && of(this) != null) {
      _hasLight = true;
      markNeedsCompositingBitsUpdate();
    }
  }

  /// Takes the light of [piece] from now on. Not for an app.
  void add(BacklitLit piece) {
    _pieces.add(piece);
    if (piece.shines) lightMoved();
  }

  /// Lets [piece] go. Not for an app.
  void remove(BacklitLit piece) {
    if (_pieces.remove(piece)) owner?.requestVisualUpdate();
  }

  /// Asks for a frame with the light as it now is. Not for an app.
  void lightMoved() {
    if (!attached) return;
    if (_hasLight) {
      owner!.requestVisualUpdate();
      return;
    }
    _hasLight = true;
    markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  void _addLight(ui.SceneBuilder builder, Offset offset) {
    if (!hasSize) return;
    if (_isPage) _addLightFromBeside(builder, offset);
    _addPieces(builder, offset);
  }

  // A page that stands on another wall, as one opened beside a sidebar, is
  // one wall with it: the light of what stands beside the page goes on over
  // it.
  bool get _isPage => _isPainted && !_isBounded;

  void _addLightFromBeside(ui.SceneBuilder builder, Offset offset) {
    for (
      var outer = of(this);
      outer != null;
      outer = outer._isBounded ? null : of(outer)
    ) {
      final here = getTransformTo(outer);
      final page = MatrixUtils.transformRect(here, Offset.zero & size);
      if (!outer._pieces.any((p) => outer!._shinesInto(p, page))) continue;
      final back = Matrix4.tryInvert(here);
      if (back == null) return;
      builder
        ..pushClipRect(offset & size)
        ..pushTransform(
          (Matrix4.translationValues(
            offset.dx,
            offset.dy,
            0,
          )..multiply(back)).storage,
        );
      outer._addPieces(builder, Offset.zero, into: page);
      builder
        ..pop()
        ..pop();
    }
  }

  // Whether light of [piece], which is not on [page] itself, reaches it.
  bool _shinesInto(BacklitLit piece, Rect page) {
    if (!piece.shines || !piece.box.hasSize) return false;
    if (!_place.find(piece.box, this, piece.reach)) return false;
    final place = _place.piece;
    return !place.deflate(1).overlaps(page) &&
        place.inflate(piece.reach).overlaps(page);
  }

  void _addPieces(ui.SceneBuilder builder, Offset offset, {Rect? into}) {
    for (final piece in _pieces) {
      if (!piece.shines || !piece.box.hasSize) continue;
      if (into == null
          ? !_place.find(piece.box, this, piece.reach)
          : !_shinesInto(piece, into)) {
        continue;
      }
      final picture = piece.lightOn(this, _place);
      if (picture == null) continue;
      final turned = _place.transform;
      if (turned == null) {
        builder.addPicture(offset + _place.offset, picture);
      } else {
        builder
          ..pushTransform(
            (Matrix4.translationValues(
              offset.dx,
              offset.dy,
              0,
            )..multiply(turned)).storage,
          )
          ..addPicture(Offset.zero, picture)
          ..pop();
      }
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_isPainted && _color.a > 0 && !size.isEmpty) {
      final paint = Paint()..color = _color;
      final rect = offset & size;
      if (_radius > 0) {
        final corner = math.min(_radius, size.shortestSide / 2);
        context.canvas.drawRRect(
          RRect.fromRectAndRadius(rect, Radius.circular(corner)),
          paint,
        );
      } else {
        context.canvas.drawRect(rect, paint);
      }
    }
    if (_hasLight) {
      final layer = _light.layer ??= _LightLayer(this);
      layer.offset = offset;
      context.addLayer(layer);
    } else {
      _light.layer = null;
    }
    super.paint(context, offset);
  }

  @override
  void dispose() {
    _light.layer = null;
    super.dispose();
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(ColorProperty('color', color))
      ..add(DoubleProperty('radius', radius))
      ..add(IntProperty('pieces', _pieces.length));
  }
}

class _LightLayer extends Layer {
  _LightLayer(this.wall);

  final RenderBacklitWall wall;
  Offset offset = Offset.zero;

  // Every frame may have moved a piece, and nothing tells the wall.
  @override
  bool get alwaysNeedsAddToScene => true;

  @override
  bool supportsRasterization() => true;

  @override
  void addToScene(ui.SceneBuilder builder) => wall._addLight(builder, offset);

  @override
  bool findAnnotations<S extends Object>(
    AnnotationResult<S> result,
    Offset localPosition, {
    required bool onlyFirst,
  }) => false;
}
