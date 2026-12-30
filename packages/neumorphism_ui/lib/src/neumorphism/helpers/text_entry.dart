// The one way Neumorphism uses Flutter's TextField. The look draws the box (its groove, fill, ring, side air and a
// minimum height, the control's), and the editable inside it is bare: exactly its lines tall, placed by alignment. A
// line then stands where the look put it under any configuration: the platform's density, Material 2 or 3, larger
// text, or an app's own InputDecorationTheme between the look and the field. The bare decoration is each field file's
// own (_bareDecoration), so no Material type stands in the look's API.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../chrome_metrics.dart';
import '../theme.dart';

/// The [style] for the text and the hint of a field, with both in the middle of the line.
TextStyle neumorphicEntryStyle(TextStyle style) =>
    style.copyWith(leadingDistribution: TextLeadingDistribution.even);

/// The height of a line in [style], in the user's text size.
double neumorphicLineHeight(BuildContext context, TextStyle style) =>
    MediaQuery.textScalerOf(context).scale(style.fontSize ?? 14) *
    (style.height ?? 1);

/// The height of a field with one line; it is higher for a large text size.
double neumorphicFieldHeight(BuildContext context) => math.max(
  NeumorphicChromeMetrics.lineOf(context),
  neumorphicLineHeight(context, NeumorphicTheme.of(context).textTheme.body) +
      16,
);

/// The [height] of a control in the user's text size. It grows as much as a field does, so that both stay as high as
/// each other in a row.
double neumorphicGrownHeight(BuildContext context, double height) {
  final t = NeumorphicTheme.of(context);
  final field = neumorphicLineHeight(context, t.textTheme.body) + 16;
  return height + math.max(0.0, field - t.density.height(48));
}

/// The [size] of an icon beside text. It grows with the user's text size, up to one and a half times.
double neumorphicGlyphBeside(BuildContext context, double size) =>
    size * (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 1.5);

/// Puts a text field without a decoration into its place in a box, with one line in the middle of [height], or with the
/// first of several [lines] in the same place. A press beside the text gives the field the focus.
class NeumorphicEntrySeat extends StatelessWidget {
  /// A place for [child].
  const NeumorphicEntrySeat({
    super.key,
    required this.height,
    required this.focusNode,
    required this.child,
    this.line = 0,
    this.lines = 1,
    this.enabled = true,
    this.label,
    this.maxLength,
    this.node = true,
    this.expanded,
  });

  /// Whether this is the element for a screen reader. Set it to false where a [NeumorphicReach] round the box is that
  /// element.
  final bool node;

  /// Whether the list of the field is open; null for a field without one.
  final bool? expanded;

  /// The height.
  final double height;

  /// The height of one line, for more than one of the [lines].
  final double line;

  /// The number of lines.
  final int lines;

  /// The focus node of the field, which gets the focus.
  final FocusNode focusNode;

  /// Whether a press gives the field the focus.
  final bool enabled;

  /// The name for a screen reader.
  final String? label;

  /// The largest number of characters, for a screen reader.
  final int? maxLength;

  /// The text field.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final placed = lines > 1
        ? Padding(
            padding: EdgeInsets.symmetric(
              vertical: math.max(0.0, (height - line) / 2),
            ),
            child: child,
          )
        : ConstrainedBox(
            constraints: BoxConstraints(minHeight: height),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: child,
            ),
          );
    final band = _SeatMark(
      middle: lines == 1,
      child: Stack(
        children: [
          // Behind the editable, so a press on the text is the text's (its caret, its selection) and only a press off
          // it lands here.
          Positioned.fill(
            child: _SeatFill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTap: enabled ? focusNode.requestFocus : null,
              ),
            ),
          ),
          placed,
        ],
      ),
    );
    if (!node) return band;
    return Semantics(
      container: true,
      label: label,
      expanded: expanded,
      maxValueLength: maxLength,
      child: band,
    );
  }
}

/// Makes a press anywhere in the box of a field count: it gives the field the focus and moves the cursor to the nearest
/// character. A button in the box still gets its own presses.
class NeumorphicEntryReach extends SingleChildRenderObjectWidget {
  /// The box [child] of a field.
  const NeumorphicEntryReach({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderEntryReach();
}

class _RenderEntryReach extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!size.contains(position)) return false;
    // A press on something that answers presses (the words, a key in the box) is its own. The seat's own ground
    // only focuses, so a press there goes on to the words too, and its caret lands at the nearest character.
    final probe = BoxHitTestResult();
    if (super.hitTest(probe, position: position) &&
        probe.path.any(
          (e) =>
              e.target is RenderPointerListener &&
              (e.target as RenderObject).parent is! _RenderSeatFill,
        )) {
      return super.hitTest(result, position: position);
    }
    final seat = _seat(child);
    final inverse = seat == null
        ? null
        : Matrix4.tryInvert(seat.getTransformTo(this));
    if (seat == null || inverse == null || !seat.hasSize) {
      return super.hitTest(result, position: position);
    }
    final local = MatrixUtils.transformPoint(inverse, position);
    final s = seat.size;
    final point = Offset(
      local.dx.clamp(.5, math.max(.5, s.width - .5)),
      seat.middle
          ? s.height / 2
          : local.dy.clamp(.5, math.max(.5, s.height - .5)),
    );
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(point),
      position: point,
      hitTest: (result, _) => seat.hitTest(result, position: point),
    );
  }

  static _RenderSeatMark? _seat(RenderObject? node) {
    if (node == null) return null;
    if (node is _RenderSeatMark) return node;
    _RenderSeatMark? found;
    node.visitChildren((child) => found ??= _seat(child));
    return found;
  }
}

/// Marks the place of the text, for a press elsewhere in the box.
class _SeatMark extends SingleChildRenderObjectWidget {
  const _SeatMark({required this.middle, super.child});

  /// Whether a press counts as one on the middle of the text, because it has only one line.
  final bool middle;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSeatMark(middle);

  @override
  void updateRenderObject(BuildContext context, _RenderSeatMark renderObject) =>
      renderObject.middle = middle;
}

class _RenderSeatMark extends RenderProxyBox {
  _RenderSeatMark(this.middle);
  bool middle;
}

/// The background of the text's place. A press on it gives the field the focus.
class _SeatFill extends SingleChildRenderObjectWidget {
  const _SeatFill({super.child});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderSeatFill();
}

class _RenderSeatFill extends RenderProxyBox {}
