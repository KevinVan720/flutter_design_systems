/// Chooses whether the list of a combobox or a tag input opens above or below
/// the field. Inside ui_core; not exported.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../anchored_overlay.dart';

/// How much of a long list must fit on its side; with less space it moves to
/// the other side.
const double rawListLeast = 200;

/// The direction for the list: [asked], or the opposite if [flipped].
OptionsViewOpenDirection rawListDirection(
  OptionsViewOpenDirection asked, {
  required bool flipped,
}) => switch (asked) {
  OptionsViewOpenDirection.mostSpace => asked,
  OptionsViewOpenDirection.up when flipped => OptionsViewOpenDirection.down,
  OptionsViewOpenDirection.down when flipped => OptionsViewOpenDirection.up,
  _ => asked,
};

/// Measures a list and calls [onFlip] when it should be on the other side of
/// its field. A list on the wrong side isn't painted until it has moved.
class RawListSide extends SingleChildRenderObjectWidget {
  /// Measures [child], a list that is above its field if [opensUp] is true.
  const RawListSide({
    super.key,
    required this.field,
    required this.asked,
    required this.opensUp,
    required this.onFlip,
    super.child,
  });

  /// The context of the `RawAutocomplete`.
  final BuildContext field;

  /// The side the list should open on.
  final OptionsViewOpenDirection asked;

  /// Whether the list is above the field now.
  final bool opensUp;

  /// Called after the frame with whether the list should be on the opposite
  /// side of [asked].
  final ValueChanged<bool> onFlip;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderListSide(
    field,
    asked,
    opensUp,
    onFlip,
    MediaQuery.paddingOf(context),
    MediaQuery.viewInsetsOf(context),
  );

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) {
    (renderObject as _RenderListSide)
      ..field = field
      ..asked = asked
      ..opensUp = opensUp
      ..onFlip = onFlip
      ..padding = MediaQuery.paddingOf(context)
      ..insets = MediaQuery.viewInsetsOf(context);
  }
}

/// Tells a list on which side of its field it is.
class RawListSideScope extends InheritedWidget {
  /// Tells [child] that the list is on [side].
  const RawListSideScope({super.key, required this.side, required super.child});

  /// The side: [RawPopoverSide.above] or [RawPopoverSide.below].
  final RawPopoverSide side;

  /// The side of the list round [context], or null outside a list.
  static RawPopoverSide? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RawListSideScope>()?.side;

  @override
  bool updateShouldNotify(RawListSideScope old) => old.side != side;
}

class _RenderListSide extends RenderProxyBox {
  _RenderListSide(
    this.field,
    this._asked,
    this._opensUp,
    this.onFlip,
    this._padding,
    this._insets,
  );

  BuildContext field;
  ValueChanged<bool> onFlip;

  OptionsViewOpenDirection _asked;
  set asked(OptionsViewOpenDirection value) {
    if (value == _asked) return;
    _asked = value;
    markNeedsLayout();
  }

  bool _opensUp;
  set opensUp(bool value) {
    if (value == _opensUp) return;
    _opensUp = value;
    markNeedsLayout();
  }

  EdgeInsets _padding;
  set padding(EdgeInsets value) {
    if (value == _padding) return;
    _padding = value;
    markNeedsLayout();
  }

  EdgeInsets _insets;
  set insets(EdgeInsets value) {
    if (value == _insets) return;
    _insets = value;
    markNeedsLayout();
  }

  // Laid out on the wrong side: built on the other next frame.
  bool _wrongSide = false;

  // The room above and below the field in its overlay, as the autocomplete
  // measures it; null while the field is not laid out in one.
  ({double above, double below})? _rooms() {
    if (!field.mounted) return null;
    final box = field.findRenderObject();
    final overlay = Overlay.maybeOf(field)?.context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || overlay is! RenderBox) {
      return null;
    }
    if (!overlay.hasSize || !box.attached) return null;
    final rect = MatrixUtils.transformRect(
      box.getTransformTo(overlay),
      Offset.zero & box.size,
    );
    final bounds = _padding.deflateRect(
      _insets.deflateRect(Offset.zero & overlay.size),
    );
    return (
      above: math.max(0, rect.top - bounds.top),
      below: math.max(0, bounds.bottom - rect.bottom),
    );
  }

  @override
  void performLayout() {
    super.performLayout();
    final child = this.child;
    // The field's box, laid out before its list: read as a layout callback
    // reads the boxes round it (the autocomplete reads it so too).
    ({double above, double below})? rooms;
    invokeLayoutCallback<BoxConstraints>((_) => rooms = _rooms());
    final found = rooms;
    if (child == null || found == null) {
      _wrongSide = false;
      return;
    }
    final up = _asked == OptionsViewOpenDirection.up;
    final room = up ? found.above : found.below;
    final other = up ? found.below : found.above;
    final here = _opensUp ? found.above : found.below;
    // Its height in the larger room: what it needs.
    var extent = child.size.height;
    if (here < math.max(room, other)) {
      child.layout(
        constraints.copyWith(minHeight: 0, maxHeight: math.max(room, other)),
        parentUsesSize: true,
      );
      extent = child.size.height;
      super.performLayout();
    }
    final flip = room < math.min(extent, rawListLeast) && other > room;
    _wrongSide = (flip ? !up : up) != _opensUp;
    if (_wrongSide) {
      WidgetsBinding.instance
        ..addPostFrameCallback((_) => onFlip(flip), debugLabel: 'list side')
        ..ensureVisualUpdate();
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_wrongSide) super.paint(context, offset);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) =>
      !_wrongSide && super.hitTest(result, position: position);
}
