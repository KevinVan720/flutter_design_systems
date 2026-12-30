import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPaintsNothing;

/// A [control] with a [message] below it, as an error. The control keeps its
/// size and its place, and also the focus while the message comes and goes.
class MessageUnder extends MultiChildRenderObjectWidget {
  /// A [control] with a [message] below it.
  MessageUnder({required Widget control, Widget? message, super.key})
    : super(children: [control, ?message]);

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMessageUnder();
}

class _Slot extends ContainerBoxParentData<RenderBox> {}

class _RenderMessageUnder extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot>
    implements RawPaintsNothing {
  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  RenderBox? get _message =>
      firstChild == null ? null : childAfter(firstChild!);

  // The control's room: its parent's, less the height a message takes.
  BoxConstraints _own(BoxConstraints constraints) =>
      _message == null ? constraints : constraints.copyWith(minHeight: 0);

  @override
  double computeMinIntrinsicWidth(double height) =>
      firstChild?.getMinIntrinsicWidth(height) ?? 0;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild?.getMaxIntrinsicWidth(height) ?? 0;

  @override
  double computeMinIntrinsicHeight(double width) =>
      (firstChild?.getMinIntrinsicHeight(width) ?? 0) +
      (_message?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (firstChild?.getMaxIntrinsicHeight(width) ?? 0) +
      (_message?.getMaxIntrinsicHeight(width) ?? 0);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      firstChild?.getDistanceToActualBaseline(baseline);

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => firstChild?.getDryBaseline(_own(constraints), baseline);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final control = firstChild;
    if (control == null) return constraints.smallest;
    final size = control.getDryLayout(_own(constraints));
    final message = _message;
    if (message == null) return size;
    final under = message.getDryLayout(
      BoxConstraints.tightFor(width: size.width),
    );
    return constraints.constrain(Size(size.width, size.height + under.height));
  }

  @override
  void performLayout() {
    final control = firstChild;
    if (control == null) {
      size = constraints.smallest;
      return;
    }
    control.layout(_own(constraints), parentUsesSize: true);
    final message = _message;
    if (message == null) {
      size = control.size;
      return;
    }
    message.layout(
      BoxConstraints.tightFor(width: control.size.width),
      parentUsesSize: true,
    );
    (message.parentData! as _Slot).offset = Offset(0, control.size.height);
    size = constraints.constrain(
      Size(control.size.width, control.size.height + message.size.height),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
