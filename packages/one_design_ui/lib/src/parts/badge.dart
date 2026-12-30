import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../face/face.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A number or a dot, alone or at the corner of [child].
///
/// ```dart
/// OneBadge(
///   label: '3',
///   semanticLabel: '3 unread messages',
///   child: OneIconButton(
///     icon: const OneIcon(OneIcons.bell),
///     semanticLabel: 'Messages',
///     onPressed: openMessages,
///   ),
/// )
/// ```
///
/// {@category Containers}
class OneBadge extends StatelessWidget {
  /// A badge that says [label], or a dot without one.
  const OneBadge({
    super.key,
    this.label,
    this.child,
    this.tone = OneTone.neutral,
    this.semanticLabel,
    this.style,
  });

  /// The number, as text; null shows a dot.
  final String? label;

  /// What it is at the corner of; null shows the badge alone.
  final Widget? child;

  /// What it means; it decides the colour. A neutral one is orange, for
  /// something that waits; use [OneTone.accent] for something new.
  final OneTone tone;

  /// The name for a screen reader; null reads the [label]. A dot needs one to
  /// be read.
  final String? semanticLabel;

  /// Its style, over [OneThemeData.badgeStyle]: the background, the text and
  /// the space inside.
  final OneStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = OnePart(context, [
      style,
      OneTheme.of(context).badgeStyle,
    ], const {});
    final words = label;
    final strong = MediaQuery.highContrastOf(context);
    final badge = Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: part.surface(
        _face(part, strong),
        washes: false,
        child: words == null
            ? const SizedBox.square(dimension: 6)
            : ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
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
                        part.theme.textTheme.caption.copyWith(
                          fontVariations: const [FontVariation.weight(600)],
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        part.ink(_ink(part, strong)),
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

  // What waits for the person; a [tone] gives it another colour.
  static const Color _waits = Color(0xFFE65B18);

  // White on it is too faint for someone who asks for more contrast.
  Color _fill(OnePart part, bool strong) => switch (tone) {
    OneTone.neutral => strong ? part.colors.danger : _waits,
    OneTone.accent => part.accent,
    _ => tone.of(part.colors),
  };

  OneFace _face(OnePart part, bool strong) =>
      OneFace(fill: _fill(part, strong), radius: 9);

  Color _ink(OnePart part, bool strong) =>
      tone == OneTone.accent && part.look.backgroundColor == null
      ? part.onAccent
      : oneOn(part.look.backgroundColor ?? _fill(part, strong));

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(EnumProperty<OneTone>('tone', tone))
      ..add(DiagnosticsProperty<OneStyle>('style', style, defaultValue: null));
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
