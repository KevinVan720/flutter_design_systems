import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

import '../chrome_metrics.dart';
import '../component_themes.dart';
import '../theme.dart';
import 'styled.dart';
import 'tap_band.dart';

/// Sizes that fields and form rows share.
abstract final class MinimalFieldMetrics {
  /// The gap between a row's icon and its label.
  static const double rowIconGap = MinimalChromeMetrics.rowIconGap;

  /// The side padding of a field.
  static const double inset = MinimalChromeMetrics.fieldInset;

  /// How far the highlight and the focus ring of a form row reach past its
  /// text.
  static const EdgeInsets rowReach = EdgeInsets.symmetric(
    horizontal: MinimalSpacing.s12,
  );

  /// The width of a field's border while it has the focus.
  static const double focusEdge = 1.5;

  /// The width of the text cursor.
  static const double cursor = 1.5;

  /// The font size of a value in Geist Mono, such as a time.
  static const double valueType = 13;

  /// The line height of a value in Geist Mono.
  static const double valueLeading = 20;
}

/// How far the text of a `MinimalTextField` starts from its edge; [icon] adds
/// the room for one.
double minimalFieldTextStart(
  BuildContext context,
  MinimalStyle? style, {
  bool icon = false,
}) {
  final t = context.minimalTheme;
  final so = RawStyleOf([style, t.components.textField], const {});
  final direction = Directionality.of(context);
  final padding = so.padding(direction);
  final inset = padding == null
      ? t.density
            .padding(const EdgeInsets.only(left: MinimalFieldMetrics.inset))
            .left
      : direction == TextDirection.ltr
      ? padding.left
      : padding.right;
  return so.borderSide(t.border, t.borderWidth).width +
      inset +
      (icon ? MinimalIconSize.i16 + MinimalSpacing.s8 : 0);
}

/// The style of a value in Geist Mono.
extension MinimalFieldType on MinimalThemeData {
  /// [MinimalThemeData.mono] in the size of a value.
  TextStyle get monoValue => mono.copyWith(
    fontSize: MinimalFieldMetrics.valueType,
    height: MinimalFieldMetrics.valueLeading / MinimalFieldMetrics.valueType,
  );
}

/// The border of a field with the focus: in the accent colour, or red when
/// [invalid]. When not [shown] it is transparent, but must stay: without it the
/// field would lose its text input.
Decoration minimalFocusEdge(
  MinimalThemeData t, {
  required bool shown,
  bool invalid = false,
  OutlinedBorder? shape,
}) => minimalFrame(
  shape ?? t.shapes.small,
  side: BorderSide(
    color: !shown
        ? const Color(0x00000000)
        : invalid
        ? t.destructive
        : t.ring,
    width: MinimalFieldMetrics.focusEdge,
  ),
);

/// Creates a controller and a focus node when a field gets none, and rebuilds
/// the field when they change.
mixin MinimalFieldOwner<W extends StatefulWidget> on State<W> {
  TextEditingController? _ownedController;
  FocusNode? _ownedFocus;

  /// The controller the field was given, or null.
  TextEditingController? get externalController;

  /// The focus node the field was given, or null.
  FocusNode? get externalFocusNode;

  /// Called when the field gains or loses the focus.
  void focusChanged(bool focused) {}

  /// The controller that was given, or else its own.
  TextEditingController get controller =>
      externalController ?? (_ownedController ??= TextEditingController());

  /// The focus node that was given, or else its own.
  FocusNode get focusNode => externalFocusNode ?? (_ownedFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    controller.addListener(_refresh);
    focusNode.addListener(_focusChanged);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  void _focusChanged() {
    _refresh();
    focusChanged(focusNode.hasFocus);
  }

  /// Call it in `didUpdateWidget` with the old widget's controller and focus
  /// node.
  void syncField({
    required TextEditingController? oldController,
    required FocusNode? oldFocusNode,
  }) {
    if (oldController != externalController) {
      (oldController ?? _ownedController)?.removeListener(_refresh);
      if (externalController == null) {
        // The field keeps what the caller's controller held, whether it
        // owned a controller before or not.
        final owned = _ownedController ??= TextEditingController();
        if (oldController != null) owned.value = oldController.value;
      }
      controller.addListener(_refresh);
    }
    if (oldFocusNode != externalFocusNode) {
      (oldFocusNode ?? _ownedFocus)?.removeListener(_focusChanged);
      focusNode.addListener(_focusChanged);
    }
  }

  @override
  void dispose() {
    controller.removeListener(_refresh);
    focusNode.removeListener(_focusChanged);
    _ownedController?.dispose();
    _ownedFocus?.dispose();
    super.dispose();
  }
}

/// Tells the controls in [child] that the `MinimalFormField` around them shows
/// an error.
class MinimalFieldErrorScope extends InheritedWidget {
  /// [wrong] for the controls in [child].
  const MinimalFieldErrorScope({
    super.key,
    required this.wrong,
    required super.child,
  });

  /// Whether the form field shows an error.
  final bool wrong;

  /// Whether there is a form field around [context].
  static bool around(BuildContext context) =>
      context.getInheritedWidgetOfExactType<MinimalFieldErrorScope>() != null;

  /// Whether a form field around [context] shows an error.
  static bool of(BuildContext context) =>
      (context
              .dependOnInheritedWidgetOfExactType<MinimalFieldErrorScope>()
              ?.wrong ??
          false) ||
      RawInputDecorator.isErrorOf(context);

  @override
  bool updateShouldNotify(MinimalFieldErrorScope oldWidget) =>
      wrong != oldWidget.wrong;
}

/// Tells the text field of a combobox whether its list is open.
class MinimalFieldOpenScope extends InheritedWidget {
  /// [open] for the text field in [child].
  const MinimalFieldOpenScope({
    super.key,
    required this.open,
    required super.child,
  });

  /// Whether the list is open.
  final bool open;

  /// Whether the list of the combobox around [context] is open; null outside
  /// one.
  static bool? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MinimalFieldOpenScope>()?.open;

  @override
  bool updateShouldNotify(MinimalFieldOpenScope oldWidget) =>
      open != oldWidget.open;
}

/// Makes the tap target of a field's text as tall as the field, also for a
/// screen reader.
class MinimalFieldTarget extends SingleChildRenderObjectWidget {
  /// [child] with a larger tap target. Set [node] to false where the field
  /// already gives a screen reader the text.
  const MinimalFieldTarget({super.key, this.node = true, super.child});

  /// Whether it is an element of its own for a screen reader.
  final bool node;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderFieldTarget(minimalBandTapTargetHeight(context), node: node);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as _RenderFieldTarget)
        ..floor = minimalBandTapTargetHeight(context)
        ..node = node;
}

class _RenderFieldTarget extends RenderProxyBox {
  _RenderFieldTarget(this._floor, {required this._node});

  bool _node;
  set node(bool v) {
    if (v == _node) return;
    _node = v;
    markNeedsSemanticsUpdate();
  }

  double _floor;
  set floor(double v) {
    if (v == _floor) return;
    _floor = v;
    markNeedsSemanticsUpdate();
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    if (!_node) return;
    config
      ..isSemanticBoundary = true
      ..isMergingSemanticsOfDescendants = true;
  }

  /// The text's area, at least as large as a tap target.
  @override
  Rect get semanticBounds {
    final min = _floor;
    final width = size.width < min ? min : size.width;
    final height = size.height < min ? min : size.height;
    return Rect.fromCenter(
      center: size.center(Offset.zero),
      width: width,
      height: height,
    );
  }

  /// A tap beside the text but in [semanticBounds] counts as one on the text.
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (size.contains(position) && super.hitTest(result, position: position)) {
      return true;
    }
    if (!semanticBounds.contains(position)) return false;
    // Half a pixel in from either end (a box holds its far edge no more),
    // then further in while the line's own box, shifted by its capitals or
    // its caret's room, leaves the end bare.
    for (final edge in const [0.5, 4.0, 8.0]) {
      if (size.width < 2 * edge) break;
      final inside = Offset(
        position.dx.clamp(edge, size.width - edge),
        size.height / 2,
      );
      final hit = result.addWithRawTransform(
        transform: MatrixUtils.forceToPoint(inside),
        position: inside,
        hitTest: (result, _) => super.hitTest(result, position: inside),
      );
      if (hit) return true;
    }
    return false;
  }
}
