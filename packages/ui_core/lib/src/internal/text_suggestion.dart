// The grey words after a text field's text: the controller that draws them,
// and the line that keeps their button in view. Inside ui_core; not exported.
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A controller that shows a suggestion after the text of the field. Not
/// exported.
///
/// The suggestion isn't in the text, and the cursor can't move into it.
class SuggestingController extends TextEditingController {
  /// Shows what [tail] returns after the text of [inner].
  SuggestingController(this.inner, this.tail);

  /// The controller of the field, with the text.
  final TextEditingController inner;

  /// Returns the suggestion in the style of the text; an empty list for none.
  final List<InlineSpan> Function(TextStyle? style) tail;

  @override
  // Equal to the controller it draws for: a field that swaps one for the
  // other keeps its undo history.
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  bool operator ==(Object other) =>
      identical(this, other) ||
      identical(inner, other) ||
      (other is SuggestingController && identical(inner, other.inner));

  @override
  // As for equality.
  // ignore: avoid_equals_and_hash_code_on_mutable_classes
  int get hashCode => inner.hashCode;

  @override
  TextEditingValue get value => inner.value;

  @override
  set value(TextEditingValue value) {
    inner.value = value.copyWith(
      selection: _within(value.selection, value.text.length),
    );
  }

  @override
  set selection(TextSelection selection) =>
      super.selection = _within(selection, text.length);

  static TextSelection _within(TextSelection selection, int length) =>
      selection.end <= length
      ? selection
      : TextSelection(
          baseOffset: math.min(selection.baseOffset, length),
          extentOffset: math.min(selection.extentOffset, length),
        );

  @override
  void addListener(VoidCallback listener) => inner.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => inner.removeListener(listener);

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final text = inner.buildTextSpan(
      context: context,
      style: style,
      withComposing: withComposing,
    );
    final after = tail(style);
    if (after.isEmpty) return text;
    return TextSpan(style: style, children: [text, ...after]);
  }
}

/// A widget in the text that a screen reader skips.
class UnreadWidgetSpan extends WidgetSpan {
  /// [child], in the middle of its line.
  const UnreadWidgetSpan({required super.child})
    : super(alignment: PlaceholderAlignment.middle);

  @override
  void computeSemanticsInformation(
    List<InlineSpanSemanticsInformation> collector,
  ) {}
}

/// A line of text with a button directly after it, or at the end when the text
/// is longer than the line.
class SuggestionLine extends MultiChildRenderObjectWidget {
  /// [text] with [button] after it.
  SuggestionLine({
    super.key,
    required this.wordsEnd,
    required this.onNarrower,
    required Widget text,
    required Widget button,
  }) : super(children: [text, button]);

  /// Where the text ends in its box.
  final double? Function() wordsEnd;

  /// Called during layout when the button leaves the text less room.
  final VoidCallback onNarrower;

  @override
  RenderSuggestionLine createRenderObject(BuildContext context) =>
      RenderSuggestionLine(wordsEnd, onNarrower, Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    RenderSuggestionLine renderObject,
  ) {
    renderObject
      ..wordsEnd = wordsEnd
      ..onNarrower = onNarrower
      ..textDirection = Directionality.of(context);
  }
}

/// The render object of a [SuggestionLine].
class RenderSuggestionLine extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, MultiChildLayoutParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, MultiChildLayoutParentData> {
  /// A line whose text ends at [wordsEnd].
  RenderSuggestionLine(this.wordsEnd, this.onNarrower, this._textDirection);

  /// Where the text ends in its box.
  double? Function() wordsEnd;

  /// Called during layout when the button leaves the text less room.
  VoidCallback onNarrower;
  double _buttonWidth = 0;

  /// The direction of the line.
  TextDirection get textDirection => _textDirection;
  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  RenderBox get _text => firstChild!;
  RenderBox get _button => lastChild!;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! MultiChildLayoutParentData) {
      child.parentData = MultiChildLayoutParentData();
    }
  }

  BoxConstraints _forText(BoxConstraints constraints, double button) =>
      constraints.deflate(EdgeInsets.only(left: button));

  @override
  void performLayout() {
    _button.layout(constraints.loosen(), parentUsesSize: true);
    final button = _button.size;
    if (button.width > _buttonWidth) onNarrower();
    _buttonWidth = button.width;
    _text.layout(_forText(constraints, button.width), parentUsesSize: true);
    final text = _text.size;
    size = constraints.constrain(Size(text.width + button.width, text.height));
    final rtl = _textDirection == TextDirection.rtl;
    // The text's own box, read inside the text's subtree: as a layout callback
    // may.
    double? words;
    invokeLayoutCallback<BoxConstraints>((_) => words = wordsEnd());
    final end = (words ?? (rtl ? 0 : text.width)).clamp(0.0, text.width);
    (_text.parentData! as MultiChildLayoutParentData).offset = Offset(
      rtl ? button.width : 0,
      0,
    );
    (_button.parentData! as MultiChildLayoutParentData).offset = Offset(
      // In a right-to-left line the text's box stands past the button's
      // width, so the words' end less it is the end itself.
      end,
      (text.height - button.height) / 2,
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final button = _button.getDryLayout(constraints.loosen());
    final text = _text.getDryLayout(_forText(constraints, button.width));
    return constraints.constrain(Size(text.width + button.width, text.height));
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) => _text.getDryBaseline(
    _forText(constraints, _button.getDryLayout(constraints.loosen()).width),
    baseline,
  );

  // The text's: the button stands on no line of its own.
  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      _text.getDistanceToActualBaseline(baseline);

  @override
  double computeMinIntrinsicWidth(double height) =>
      _text.getMinIntrinsicWidth(height) +
      _button.getMinIntrinsicWidth(double.infinity);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _text.getMaxIntrinsicWidth(height) +
      _button.getMaxIntrinsicWidth(double.infinity);

  @override
  double computeMinIntrinsicHeight(double width) =>
      _text.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _text.getMaxIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
