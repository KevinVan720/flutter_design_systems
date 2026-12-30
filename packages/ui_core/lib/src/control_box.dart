/// Boxes that give controls in one line the same height.
library;

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// [child] with even leading, whatever else the text height behaviour above
// it says: a line's extra height shared equally above and below its glyphs.
Widget _evenLeading(BuildContext context, Widget child) {
  final above = DefaultTextHeightBehavior.maybeOf(context);
  return DefaultTextHeightBehavior(
    textHeightBehavior: TextHeightBehavior(
      applyHeightToFirstAscent: above?.applyHeightToFirstAscent ?? true,
      applyHeightToLastDescent: above?.applyHeightToLastDescent ?? true,
      leadingDistribution: TextLeadingDistribution.even,
    ),
    child: child,
  );
}

/// A box at least [minHeight] tall with its [child] centred, for a button or
/// any control that stands in a line with others.
///
/// Give all of them the same height here, not by padding. Larger text makes the
/// box taller. It draws nothing: the border, the background and the padding at
/// the sides are yours.
///
/// ```dart
/// const RawControlBox(minHeight: 40, child: Text('Save'))
/// ```
///
/// {@category Recipes}
/// {@category Controls}
class RawControlBox extends StatelessWidget {
  /// A box at least [minHeight] tall round [child].
  const RawControlBox({
    super.key,
    required this.minHeight,
    this.alignment = Alignment.center,
    required this.child,
  }) : assert(minHeight >= 0);

  /// [height] made larger by as much as a line of [style] grows at the user's
  /// text size, in whole pixels; never smaller than [height].
  ///
  /// Use the same [style] for all controls that can share a line, so that they
  /// stay equally high. A [style] without a [TextStyle.height] counts as 1.2.
  ///
  /// ```dart
  /// SizedBox(
  ///   height: RawControlBox.grownHeight(
  ///     context,
  ///     40,
  ///     const TextStyle(fontSize: 16, height: 1.5),
  ///   ),
  ///   child: const Center(widthFactor: 1, child: Text('Week')),
  /// )
  /// ```
  static double grownHeight(
    BuildContext context,
    double height,
    TextStyle style,
  ) {
    final size = style.fontSize ?? 14;
    final gain = MediaQuery.textScalerOf(context).scale(size) - size;
    if (gain <= 0) return height;
    return (height + gain * (style.height ?? 1.2)).ceilToDouble();
  }

  /// The smallest height, in logical pixels.
  final double minHeight;

  /// Where [child] stands in the box. For a field or a list row, use
  /// [AlignmentDirectional.centerStart].
  final AlignmentGeometry alignment;

  /// The content.
  final Widget child;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(minHeight: minHeight),
    // Both factors, or the box takes all the room its parent offers.
    child: Align(
      alignment: alignment,
      widthFactor: 1,
      heightFactor: 1,
      child: _evenLeading(context, child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('minHeight', minHeight))
      ..add(
        DiagnosticsProperty<AlignmentGeometry>(
          'alignment',
          alignment,
          defaultValue: Alignment.center,
        ),
      );
  }
}

/// A box at least [minHeight] tall for a text field, with one line centred in
/// it and [hint] on the line of the typed text.
///
/// Give it a `TextField` whose decoration is null as [child]. With [maxLines]
/// other than 1 the first line stands where a single one would, and the box
/// grows. A press anywhere in the box reaches the field.
///
/// It draws no border, background or padding. A screen reader doesn't read
/// [hint]: wrap the field in `Semantics(hint: ...)`. To centre the capital
/// letters and not the line, put a `RawCapCenter` round this box.
///
/// ```dart
/// RawTextEntryBox(
///   minHeight: 40,
///   controller: controller,
///   hint: const Text('Search'),
///   child: EditableText(
///     controller: controller,
///     focusNode: focusNode,
///     style: const TextStyle(fontSize: 16),
///     cursorColor: const Color(0xFF1B1F24),
///     backgroundCursorColor: const Color(0xFF8C959F),
///   ),
/// )
/// ```
///
/// {@category Recipes}
/// {@category Controls}
class RawTextEntryBox extends StatelessWidget {
  /// A box at least [minHeight] tall round the text field [child].
  const RawTextEntryBox({
    super.key,
    required this.minHeight,
    this.controller,
    this.hint,
    this.maxLines = 1,
    required this.child,
  }) : assert(minHeight >= 0),
       assert(
         hint == null || controller != null,
         'A hint shows while the controller is empty: pass the controller.',
       ),
       assert(maxLines == null || maxLines > 0);

  /// The smallest height, in logical pixels.
  final double minHeight;

  /// The field's controller, which you dispose. A [hint] needs it, to know when
  /// the field is empty.
  final TextEditingController? controller;

  /// Shown while the field is empty. It is at most as wide as the field, and
  /// the box doesn't grow with it, so give it one line.
  final Widget? hint;

  /// The same as the field's `maxLines`: 1 centres the line, any other number,
  /// or null for no limit, starts at the top.
  final int? maxLines;

  /// The text field.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    Widget layout({required bool showHint}) => _evenLeading(
      context,
      _TextEntryLayout(
        minHeight: minHeight,
        oneLine: maxLines == 1,
        editable: child,
        hint: showHint ? ExcludeSemantics(child: hint) : null,
      ),
    );
    // The same widgets with a hint and without, so that the editable keeps its
    // state as a hint comes or goes.
    return ListenableBuilder(
      listenable: Listenable.merge([if (hint != null) controller]),
      builder: (context, _) =>
          layout(showHint: hint != null && controller!.text.isEmpty),
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DoubleProperty('minHeight', minHeight))
      ..add(
        DiagnosticsProperty<TextEditingController>(
          'controller',
          controller,
          defaultValue: null,
        ),
      )
      ..add(IntProperty('maxLines', maxLines, defaultValue: 1));
  }
}

enum _Slot { editable, hint }

class _TextEntryLayout
    extends SlottedMultiChildRenderObjectWidget<_Slot, RenderBox> {
  const _TextEntryLayout({
    required this.minHeight,
    required this.oneLine,
    required this.editable,
    required this.hint,
  });

  final double minHeight;
  final bool oneLine;
  final Widget editable;
  final Widget? hint;

  @override
  Iterable<_Slot> get slots => _Slot.values;

  @override
  Widget? childForSlot(_Slot slot) => switch (slot) {
    _Slot.editable => editable,
    _Slot.hint => hint,
  };

  @override
  SlottedContainerRenderObjectMixin<_Slot, RenderBox> createRenderObject(
    BuildContext context,
  ) => _RenderTextEntry(minHeight, oneLine, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderTextEntry renderObject,
  ) {
    renderObject
      ..minHeight = minHeight
      ..oneLine = oneLine
      ..textDirection = Directionality.of(context);
  }
}

// What a layout comes to, for real or dry.
typedef _Measured = ({
  Size box,
  Size editable,
  BoxConstraints editableConstraints,
  double top,
});

class _RenderTextEntry extends RenderBox
    with SlottedContainerRenderObjectMixin<_Slot, RenderBox> {
  _RenderTextEntry(this._minHeight, this._oneLine, this._textDirection);

  double _minHeight;
  set minHeight(double value) {
    if (value == _minHeight) return;
    _minHeight = value;
    markNeedsLayout();
  }

  bool _oneLine;
  set oneLine(bool value) {
    if (value == _oneLine) return;
    _oneLine = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _editable => childForSlot(_Slot.editable)!;
  RenderBox? get _hint => childForSlot(_Slot.hint);

  // The height of one line of the editable inside the child.
  double? get _lineHeight {
    RenderEditable? found;
    void visit(RenderObject node) {
      if (found != null) return;
      if (node is RenderEditable) {
        found = node;
      } else {
        node.visitChildren(visit);
      }
    }

    visit(_editable);
    return found?.preferredLineHeight;
  }

  // What is left above a first line when several lines start where one
  // would stand; a single line is centred instead, and needs none.
  double get _air {
    final line = _lineHeight;
    if (_oneLine || line == null) return 0;
    return math.max(0.0, (_minHeight - line) / 2);
  }

  _Measured _measure(BoxConstraints constraints, ChildLayouter layoutChild) {
    final air = _air;
    final editableConstraints = BoxConstraints(
      minWidth: constraints.minWidth,
      maxWidth: constraints.maxWidth,
      maxHeight: math.max(0.0, constraints.maxHeight - 2 * air),
    );
    final editable = layoutChild(_editable, editableConstraints);
    final box = constraints.constrain(
      Size(editable.width, math.max(_minHeight, editable.height + 2 * air)),
    );
    return (
      box: box,
      editable: editable,
      editableConstraints: editableConstraints,
      top: _oneLine ? (box.height - editable.height) / 2 : air,
    );
  }

  // Where a child [width] wide starts in a box [boxWidth] wide.
  double _start(double boxWidth, double width) =>
      _textDirection == TextDirection.rtl ? boxWidth - width : 0;

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild).box;

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) {
    final measured = _measure(constraints, ChildLayoutHelper.dryLayoutChild);
    final distance = _editable.getDryBaseline(
      measured.editableConstraints,
      baseline,
    );
    return distance == null ? null : distance + measured.top;
  }

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) {
    final editable = _editable;
    final distance = editable.getDistanceToActualBaseline(baseline);
    if (distance == null) return null;
    return distance + (editable.parentData! as BoxParentData).offset.dy;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _editable.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _editable.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) =>
      math.max(_minHeight, _editable.getMinIntrinsicHeight(width) + 2 * _air);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      math.max(_minHeight, _editable.getMaxIntrinsicHeight(width) + 2 * _air);

  @override
  void performLayout() {
    final measured = _measure(constraints, ChildLayoutHelper.layoutChild);
    size = measured.box;
    final editable = _editable;
    final top = measured.top;
    (editable.parentData! as BoxParentData).offset = Offset(
      _start(size.width, editable.size.width),
      top,
    );
    final hint = _hint;
    if (hint == null) return;
    hint.layout(
      BoxConstraints(maxWidth: editable.size.width),
      parentUsesSize: true,
    );
    const alphabetic = TextBaseline.alphabetic;
    final typed = editable.getDistanceToBaseline(alphabetic, onlyReal: true);
    final own = hint.getDistanceToBaseline(alphabetic, onlyReal: true);
    final line = _lineHeight ?? editable.size.height;
    (hint.parentData! as BoxParentData).offset = Offset(
      _start(size.width, hint.size.width),
      typed != null && own != null
          ? top + typed - own
          : top + (line - hint.size.height) / 2,
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void draw(RenderBox? child) {
      if (child == null) return;
      final at = (child.parentData! as BoxParentData).offset;
      context.paintChild(child, offset + at);
    }

    draw(_hint);
    draw(_editable);
  }

  // A press anywhere in the box is a press on the editable: its nearest
  // point, as the box is taller than a line.
  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final editable = _editable;
    final at = (editable.parentData! as BoxParentData).offset;
    final inside = Offset(
      math.min(math.max(position.dx, at.dx), at.dx + editable.size.width - 1),
      math.min(math.max(position.dy, at.dy), at.dy + editable.size.height - 1),
    );
    return result.addWithPaintOffset(
      offset: at,
      position: inside,
      hitTest: (result, transformed) =>
          editable.hitTest(result, position: transformed),
    );
  }
}
