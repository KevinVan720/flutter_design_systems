import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../face/face.dart';
import '../face/fading.dart';
import '../face/ground.dart';
import 'common.dart';

// How a menu comes out of what opened it. Not exported.

/// Puts a menu over the button that opened it: their upper edges are one, and
/// their edges at [align]. Opened from a row or another wide piece it stands a
/// little inside, under the row's words.
///
/// With [beside] it stands next to the button instead, as over a bar of tools.
/// Where the screen has no room below, it opens upwards in the same way.
Offset hyperMenuPlace(
  RawPopoverPositionContext at, {
  RawPopoverAlign align = RawPopoverAlign.end,
  bool beside = false,
}) {
  final button = at.anchorRect, menu = at.surfaceSize, room = at.bounds;
  final wide = hyperIsRow(button, menu);
  final aside = wide ? 16.0 : 0.0, down = wide ? 14.5 : 0.0;
  final left = button.left + aside, right = button.right - menu.width - aside;
  final ltr = at.textDirection == TextDirection.ltr;
  final x = switch (align) {
    RawPopoverAlign.center => button.center.dx - menu.width / 2,
    RawPopoverAlign.start => ltr ? left : right,
    RawPopoverAlign.end => ltr ? right : left,
  };
  const gap = 10.0;
  final below = beside ? button.bottom + gap : button.top + down;
  final above =
      (beside ? button.top - gap : button.bottom - down) - menu.height;
  final fits = below + menu.height <= room.bottom || above < room.top;
  return Offset(
    x.clamp(room.left, math.max(room.left, room.right - menu.width)),
    (fits ? below : above).clamp(
      room.top,
      math.max(room.top, room.bottom - menu.height),
    ),
  );
}

/// Whether [button] is a row or a field, much wider than its [menu].
bool hyperIsRow(Rect button, Size menu) => button.width > menu.width + 72;

/// The piece of a menu, which grows out of what opened it and goes back into
/// it: a button turns into the menu, and out of a row it opens like a blind.
class HyperGrowing extends StatelessWidget {
  /// Opens [child] on a piece with [face], as [info] says.
  const HyperGrowing({
    super.key,
    required this.part,
    required this.face,
    required this.info,
    required this.child,
  });

  /// The part it belongs to.
  final HyperPart part;

  /// Its face.
  final HyperFace face;

  /// How open it is, where it stands and where its button does.
  final RawPopoverInfo info;

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final way = info.animation;
    if (RawMotionScope.of(context) != RawMotionMode.full) {
      return HyperGround(
        kind: HyperGroundKind.glass,
        child: HyperFading(
          opacity: way.drive(const _Share(0, 1)),
          child: part.surface(face, washes: false, child: child),
        ),
      );
    }
    final growth = _Growth(info);
    return HyperGround(
      kind: HyperGroundKind.glass,
      child: Stack(
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          Positioned.fill(
            child: HyperFading(
              opacity: way.drive(_Growth.fade(isRow: growth.isRowNow)),
              child: _GrowingBox(
                growth: growth,
                child: part.surface(
                  face,
                  washes: false,
                  child: const SizedBox.expand(),
                ),
              ),
            ),
          ),
          HyperFading(
            opacity: null,
            child: _GrowingWords(
              growth: growth,
              radius: face.radius,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

// The part of the way from [from] to [to], as 0 to 1.
class _Share extends Animatable<double> {
  const _Share(this.from, this.to);

  final double from, to;

  @override
  double transform(double t) => ((t - from) / (to - from)).clamp(0.0, 1.0);
}

// Where the piece is on its way.
class _Growth {
  const _Growth(this.info);

  final RawPopoverInfo info;

  Animation<double> get way => info.animation;

  // A spring comes to rest a hair before its end.
  bool get isOpen => (way.value - 1).abs() < 0.002;

  // What opened it, seen from the menu's own corner; null before it stands.
  Rect? _button() {
    final place = info.surfaceRect.value;
    return place == null ? null : info.anchorRect.shift(-place.topLeft);
  }

  bool isRow(Size whole) => hyperIsRow(info.anchorRect, whole);

  /// [isRow] of the menu as it stands; false before it does.
  bool get isRowNow => switch (info.surfaceRect.value) {
    final place? => isRow(place.size),
    null => false,
  };

  /// How the piece and its words come: out of a row at once, out of a button
  /// while they grow.
  static Animatable<double> fade({required bool isRow}) =>
      isRow ? const _Share(0, 0.12) : const _Share(0.08, 0.55);

  // Whether it opened upwards.
  bool isUp(Size whole) {
    final button = _button();
    return button != null && button.center.dy > whole.height / 2;
  }

  Rect at(Size whole) {
    final end = Offset.zero & whole;
    final button = _button();
    if (button == null || isOpen) return end;
    final Rect start;
    if (isRow(whole)) {
      // A strip at the foot of the row's words, towards its end.
      final up = isUp(whole);
      final size = Size(
        whole.width * 0.75,
        math.min(whole.height, math.max(36, whole.height * 0.25)),
      );
      final over = button.overlaps(end.deflate(1));
      final y = over
          ? (up ? button.top + 3 : button.bottom - 3)
          : (up ? whole.height - size.height / 2 : size.height / 2);
      final toEnd = (button.center.dx - end.center.dx).sign * -19;
      start = Rect.fromCenter(
        center: Offset(end.center.dx + (over ? toEnd : 0), y),
        width: size.width,
        height: size.height,
      );
    } else {
      start = button;
    }
    final p = way.value;
    // It is on its place before it has its size.
    final there = p >= 1 ? 1.0 : 1 - math.pow(1 - math.max(p, 0), 2.3);
    return Rect.fromCenter(
      center: Offset.lerp(start.center, end.center, there.toDouble())!,
      width: math.max(0, lerpDouble(start.width, end.width, p)!),
      height: math.max(0, lerpDouble(start.height, end.height, p)!),
    );
  }
}

class _GrowingBox extends SingleChildRenderObjectWidget {
  const _GrowingBox({required this.growth, super.child});

  final _Growth growth;

  @override
  _RenderGrowingBox createRenderObject(BuildContext context) =>
      _RenderGrowingBox(growth);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderGrowingBox renderObject,
  ) => renderObject.growth = growth;
}

class _RenderGrowingBox extends RenderShiftedBox {
  _RenderGrowingBox(this._growth) : super(null);

  _Growth _growth;
  set growth(_Growth value) {
    final old = _growth;
    _growth = value;
    if (attached && old.way != value.way) {
      old.way.removeListener(markNeedsLayout);
      value.way.addListener(markNeedsLayout);
    }
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _growth.way.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _growth.way.removeListener(markNeedsLayout);
    super.detach();
  }

  // As large as the menu, whatever is in it: a frame lays out the piece alone.
  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      constraints.biggest;

  @override
  void performLayout() {
    final at = _growth.at(size);
    child!.layout(BoxConstraints.tight(at.size));
    (child!.parentData! as BoxParentData).offset = at.topLeft;
  }

  @override
  bool hitTestSelf(Offset position) => true;
}

class _GrowingWords extends SingleChildRenderObjectWidget {
  const _GrowingWords({
    required this.growth,
    required this.radius,
    super.child,
  });

  final _Growth growth;
  final double radius;

  @override
  _RenderGrowingWords createRenderObject(BuildContext context) =>
      _RenderGrowingWords(growth, radius);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderGrowingWords renderObject,
  ) => renderObject
    ..growth = growth
    ..radius = radius;
}

// The rows, as large as the piece lets them be and cut off at its edge.
class _RenderGrowingWords extends RenderProxyBox {
  _RenderGrowingWords(this._growth, this._radius);

  _Growth _growth;
  set growth(_Growth value) {
    final old = _growth;
    _growth = value;
    if (attached && old.way != value.way) {
      old.way.removeListener(_moved);
      value.way.addListener(_moved);
    }
    markNeedsPaint();
  }

  double _radius;
  set radius(double value) {
    if (value == _radius) return;
    _radius = value;
    markNeedsPaint();
  }

  final LayerHandle<ClipRRectLayer> _cut = LayerHandle();
  final LayerHandle<TransformLayer> _sized = LayerHandle();
  final LayerHandle<OpacityLayer> _faint = LayerHandle();

  void _moved() {
    markNeedsPaint();
    // A screen reader finds the rows where they are now.
    markNeedsSemanticsUpdate();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _growth.way.addListener(_moved);
  }

  @override
  void detach() {
    _growth.way.removeListener(_moved);
    super.detach();
  }

  @override
  void dispose() {
    _cut.layer = null;
    _sized.layer = null;
    _faint.layer = null;
    super.dispose();
  }

  // Rows keep the shape they were laid out in and get smaller as one.
  Matrix4 _way() {
    final at = _growth.at(size);
    if (size.width <= 0) return Matrix4.identity();
    final scale = at.width / size.width;
    final fromFoot = _growth.isUp(size) && !_growth.isRow(size);
    final y = fromFoot ? at.bottom - size.height * scale : at.top;
    return Matrix4.translationValues(at.left, y, 0)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    if (!_growth.isOpen) transform.multiply(_way());
  }

  // Too small to be pressed: a press is lost on it.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _growth.way.value >= 0.6 &&
      super.hitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (_growth.isOpen) {
      _cut.layer = null;
      _sized.layer = null;
      _faint.layer = null;
      context.paintChild(child, offset);
      return;
    }
    final p = _growth.way.value;
    final shown = _Growth.fade(isRow: _growth.isRow(size)).transform(p);
    if (shown <= 0) return;
    final at = _growth.at(size);
    final corner = math.min(_radius, at.shortestSide / 2);
    _cut.layer = context.pushClipRRect(
      true,
      offset,
      at,
      RRect.fromRectAndRadius(at, Radius.circular(corner)),
      (context, offset) => _sized.layer = context.pushTransform(
        true,
        offset,
        _way(),
        (context, offset) => shown >= 1
            ? context.paintChild(child, offset)
            : _faint.layer = context.pushOpacity(
                offset,
                (shown * 255).round(),
                (context, offset) => context.paintChild(child, offset),
                oldLayer: _faint.layer,
              ),
        oldLayer: _sized.layer,
      ),
      oldLayer: _cut.layer,
    );
  }
}

/// What opens a menu: it knows whether the menu is open, and a small button
/// goes away under the menu it has turned into.
class HyperMenuOpener extends StatefulWidget {
  /// [child], whose menu [isOpen].
  const HyperMenuOpener({
    super.key,
    required this.isOpen,
    required this.goes,
    required this.child,
  });

  /// Whether the menu is open.
  final bool isOpen;

  /// Whether the menu comes to stand over it.
  final bool goes;

  /// What opens it.
  final Widget child;

  @override
  State<HyperMenuOpener> createState() => _HyperMenuOpenerState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(FlagProperty('isOpen', value: isOpen, ifTrue: 'open'));
  }
}

class _HyperMenuOpenerState extends State<HyperMenuOpener>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shown = AnimationController(
    vsync: this,
    value: 1,
  );
  bool _small = false;

  @override
  void didUpdateWidget(HyperMenuOpener old) {
    super.didUpdateWidget(old);
    if (old.isOpen == widget.isOpen) return;
    if (RawMotionScope.of(context) != RawMotionMode.full) {
      _shown.value = 1;
      return;
    }
    if (widget.isOpen) {
      final box = context.findRenderObject();
      // Only what the menu surely covers.
      _small = widget.goes && box is RenderBox && box.size.width <= 200;
      _shown.animateTo(
        0,
        duration: const Duration(milliseconds: 100),
        curve: const Interval(0.2, 1),
      );
    } else {
      _shown.animateTo(
        1,
        duration: const Duration(milliseconds: 240),
        curve: const Interval(0.6, 1),
      );
    }
  }

  @override
  void dispose() {
    _shown.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final around = HyperFading.maybeOf(context);
    return HyperMenuOpened(
      isOpen: widget.isOpen,
      rest: _shown,
      child: HyperFading(
        opacity: around ?? (_small ? _shown : kAlwaysCompleteAnimation),
        child: widget.child,
      ),
    );
  }
}

/// Tells a row that opens a choice whether it is open, and how much of its
/// value shows.
class HyperMenuOpened extends InheritedWidget {
  /// Tells [child].
  const HyperMenuOpened({
    super.key,
    required this.isOpen,
    required this.rest,
    required super.child,
  });

  /// Whether the menu is open.
  final bool isOpen;

  /// How much shows of what the menu stands for.
  final Animation<double> rest;

  /// The menu that the row at [context] opens; null for a row that opens none.
  static HyperMenuOpened? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HyperMenuOpened>();

  @override
  bool updateShouldNotify(HyperMenuOpened old) =>
      isOpen != old.isOpen || rest != old.rest;
}
