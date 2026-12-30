import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../surface/face.dart';
import '../surface/surface.dart';
import '../theme/colors.dart';
import '../theme/style.dart';
import '../theme/theme.dart';
import 'common.dart';

/// A number or a dot, alone or at the corner of [child].
///
/// ```dart
/// NothingBadge(
///   label: '3',
///   semanticLabel: '3 unread messages',
///   child: NothingIconButton(
///     icon: const NothingIcon(NothingIcons.bell),
///     semanticLabel: 'Messages',
///     onPressed: openMessages,
///   ),
/// )
/// ```
///
/// {@category Containers}
class NothingBadge extends StatelessWidget {
  /// A badge that says [label], or a dot without one.
  const NothingBadge({
    super.key,
    this.label,
    this.child,
    this.tone = NothingTone.neutral,
    this.active = false,
    this.semanticLabel,
    this.style,
  }) : assert(
         !active || tone == NothingTone.neutral,
         'a tone has a colour of its own',
       );

  /// The number, as text; null shows a dot.
  final String? label;

  /// What it is at the corner of; null shows the badge alone.
  final Widget? child;

  /// What it means; it decides the colour.
  final NothingTone tone;

  /// Whether it has the accent colour, for something new or something that is
  /// running. Use it only once at a time.
  final bool active;

  /// The name for a screen reader; null reads the [label]. A dot needs one to
  /// be read.
  final String? semanticLabel;

  /// Its style, over [NothingThemeData.badgeStyle]: the background, the text
  /// and the space inside.
  final NothingStyle? style;

  @override
  Widget build(BuildContext context) {
    final part = NothingPart(context, [
      style,
      NothingTheme.of(context).badgeStyle,
    ], const {});
    final words = label;
    final badge = Semantics(
      label: semanticLabel ?? words,
      excludeSemantics: true,
      child: NothingSurface(
        face: part.face(_face(part)),
        child: words == null
            ? const SizedBox.square(dimension: 9)
            : ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
                child: Padding(
                  padding: part.padding(
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  ),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
                    child: Text(
                      words,
                      maxLines: 1,
                      style: part.text(
                        part.type.caption.copyWith(
                          fontVariations: const [FontVariation.weight(500)],
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                        part.ink(_ink(part)),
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

  // Red for what is new or wrong, the ink for a count that only counts.
  NothingFace _face(NothingPart part) {
    final c = part.colors;
    return NothingFace(
      fill: switch (tone) {
        NothingTone.neutral => active ? c.accent : c.main,
        NothingTone.danger => c.danger,
        _ => tone.of(c),
      },
      radius: double.infinity,
    );
  }

  Color _ink(NothingPart part) {
    final c = part.colors;
    return switch (tone) {
      NothingTone.neutral => active ? c.onAccent : c.onMain,
      NothingTone.danger => const Color(0xFFFFFFFF),
      _ => c.page,
    };
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('label', label, defaultValue: null))
      ..add(EnumProperty<NothingTone>('tone', tone))
      ..add(FlagProperty('active', value: active, ifTrue: 'active'))
      ..add(
        DiagnosticsProperty<NothingStyle>('style', style, defaultValue: null),
      );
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
