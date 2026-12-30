import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A small count or a dot, alone or at the corner of [child].
///
/// ```dart
/// WeBadge(
///   label: '3',
///   semanticLabel: '3 unread messages',
///   child: WeIconButton(
///     icon: const WeIcon(WeIcons.bellringOn),
///     semanticLabel: 'Messages',
///     onPressed: openMessages,
///   ),
/// )
/// ```
///
/// {@category Containers}
class WeBadge extends StatelessWidget {
  /// A badge with [label], or a dot without one.
  const WeBadge({
    super.key,
    this.label,
    this.child,
    this.tone = WeTone.danger,
    this.semanticLabel,
    this.style,
  });

  /// The count, as text in the user's language; null for a dot.
  final String? label;

  /// The widget that has the badge at its corner.
  final Widget? child;

  /// The kind, which sets the colour. Use [WeTone.neutral], grey, for a count
  /// that needs no attention.
  final WeTone tone;

  /// What a screen reader says instead of the [label]. A dot needs one.
  final String? semanticLabel;

  /// Its style, over [WeThemeData.badgeStyle].
  ///
  /// Doesn't use `iconColor`, `iconSize`, `minimumSize` and `mouseCursor`.
  final WeStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = WePart(context, [
      style,
      WeTheme.of(context).badgeStyle,
    ], const {});
    final c = part.colors;
    final words = label;
    final badge = Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: WeSurface(
        face: part.face(
          WeFace(
            fill: tone == WeTone.neutral ? c.inkFaint : tone.of(c),
            radius: double.infinity,
          ),
        ),
        child: words == null
            ? const SizedBox.square(dimension: 9.6)
            : ConstrainedBox(
                // Round for one figure, at any size of text.
                constraints: BoxConstraints(
                  minWidth: math.max(
                    18,
                    MediaQuery.textScalerOf(context).scale(12) * 4 / 3 + 2,
                  ),
                  minHeight: 18,
                ),
                child: Padding(
                  padding: part.padding(
                    const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      words,
                      maxLines: 1,
                      style: part.text(
                        part.type.caption.copyWith(height: 4 / 3),
                        part.ink(const Color(0xFFFFFFFF)),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
    final host = child;
    if (host == null) return badge;
    return _OnCorner(
      direction: part.direction,
      isDot: words == null,
      badge: badge,
      child: host,
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(EnumProperty<WeTone>('tone', tone))
      ..add(DiagnosticsProperty<WeStyle>('style', style, defaultValue: null));
  }
}

enum _Slot { child, badge }

// The badge's middle a little inside the child's upper corner, at its reading
// end; a longer count grows outwards.
class _OnCorner extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _OnCorner({
    required this.direction,
    required this.isDot,
    required this.child,
    required this.badge,
  });

  final TextDirection direction;
  final bool isDot;
  final Widget child, badge;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget childForSlot(_Slot slot) => switch (slot) {
    _Slot.child => child,
    _Slot.badge => badge,
  };

  @override
  _RenderOnCorner createRenderObject(BuildContext context) =>
      _RenderOnCorner(direction, isDot: isDot);

  @override
  void updateRenderObject(BuildContext context, _RenderOnCorner renderObject) =>
      renderObject.set(direction, isDot: isDot);
}

class _RenderOnCorner extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderOnCorner(this._direction, {required this._isDot});

  TextDirection _direction;
  bool _isDot;

  void set(TextDirection direction, {required bool isDot}) {
    if (direction == _direction && isDot == _isDot) return;
    _direction = direction;
    _isDot = isDot;
    markNeedsLayout();
  }

  RenderBox get _child => childForSlot(_Slot.child)!;
  RenderBox get _badge => childForSlot(_Slot.badge)!;

  @override
  Iterable<RenderBox> get children => [
    ?childForSlot(_Slot.child),
    ?childForSlot(_Slot.badge),
  ];

  @override
  double computeMinIntrinsicWidth(double height) =>
      _child.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _child.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _child.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _child.getMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _child.getDryLayout(constraints);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _child.getDistanceToActualBaseline(baseline);

  @override
  void performLayout() {
    _child.layout(constraints, parentUsesSize: true);
    size = _child.size;
    _badge.layout(const BoxConstraints(), parentUsesSize: true);
    final badge = _badge.size;
    final inset = _isDot ? 5.0 : 3.0;
    // A round badge has its middle there; the rest of a long one goes out.
    final start = size.width - inset - badge.height / 2;
    (_badge.parentData! as BoxParentData).offset = Offset(
      _direction == TextDirection.ltr
          ? start
          : size.width - start - badge.width,
      inset - badge.height / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context
      ..paintChild(_child, offset)
      ..paintChild(
        _badge,
        offset + (_badge.parentData! as BoxParentData).offset,
      );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      _child.hitTest(result, position: position);

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final at = (child.parentData! as BoxParentData).offset;
    transform.translateByDouble(at.dx, at.dy, 0, 1);
  }
}
