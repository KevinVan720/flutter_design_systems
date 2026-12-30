import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../theme.dart';

/// Shows or hides [child] with a short animation, for a row in a column or a
/// list. A hidden child takes no room, and its state is gone.
///
/// ```dart
/// MinimalReveal(visible: showNote, child: MinimalListTile(title: Text('Note')))
/// ```
class MinimalReveal extends StatefulWidget {
  /// Shows [child] while [visible] is true.
  const MinimalReveal({
    super.key,
    required this.visible,
    required this.child,
    this.axis = Axis.vertical,
  });

  /// Whether [child] shows.
  final bool visible;

  /// What it shows or hides.
  final Widget child;

  /// The direction it opens in: down for a row in a column, sideways for
  /// something in a row.
  final Axis axis;

  @override
  State<MinimalReveal> createState() => _MinimalRevealState();

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(DiagnosticsProperty<bool>('visible', visible))
      ..add(EnumProperty<Axis>('axis', axis, defaultValue: Axis.vertical));
  }
}

class _MinimalRevealState extends State<MinimalReveal>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: MinimalMotion.standard.base,
    value: widget.visible ? 1 : 0,
  )..addStatusListener(_onStatus);

  late final CurvedAnimation _curve = CurvedAnimation(
    parent: _controller,
    curve: MinimalMotion.standard.curve,
    reverseCurve: MinimalMotion.standard.curve.flipped,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The theme's timing and curve, read where they can change.
    final motion = MinimalMotion.of(context);
    _controller.duration = motion.base;
    _curve
      ..curve = motion.curve
      ..reverseCurve = motion.curve.flipped;
  }

  @override
  void didUpdateWidget(MinimalReveal oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible == oldWidget.visible) return;
    if (context.minimalStill) {
      _controller.value = widget.visible ? 1 : 0;
    } else if (widget.visible) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  void _onStatus(AnimationStatus status) {
    // The collapse finished (rebuild so the child is dropped for real), or
    // the arrival did (rebuild so the clip comes off).
    if (status.isDismissed || status.isCompleted) setState(() {});
  }

  @override
  void dispose() {
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.visible && _controller.isDismissed) {
      return const SizedBox.shrink();
    }
    // Leaving, the child is seen for the length of the collapse but is no
    // longer part of the page: it takes no taps, holds no keyboard focus
    // and says nothing. The
    // wrappers stay in the tree either way, so flipping back mid-move
    // keeps the child's element and state.
    final content = ExcludeFocus(
      excluding: !widget.visible,
      child: IgnorePointer(
        ignoring: !widget.visible,
        child: ExcludeSemantics(
          excluding: !widget.visible,
          child: widget.child,
        ),
      ),
    );
    final moving = !widget.visible || !_controller.isCompleted;
    final vertical = widget.axis == Axis.vertical;
    return ClipRect(
      // Settled, nothing is clipped: a focus ring drawn outside the child's
      // edge must survive. (A SizeTransition would clip for good.)
      clipBehavior: moving ? Clip.hardEdge : Clip.none,
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, child) => vertical
            // The child keeps the width it is given, as it would standing
            // in the column itself: a note runs from the start edge and a
            // rule across the whole row, never centred in the reveal.
            ? _Unfold(factor: _curve.value.clamp(0.0, 1.0), child: child)
            : Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: _curve.value.clamp(0.0, 1.0),
                child: child,
              ),
        child: FadeTransition(opacity: _curve, child: content),
      ),
    );
  }
}

/// [child] with its full width and [factor] of its height.
class _Unfold extends SingleChildRenderObjectWidget {
  const _Unfold({required this.factor, super.child});

  final double factor;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderUnfold(factor, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderUnfold renderObject) {
    renderObject
      ..factor = factor
      ..textDirection = Directionality.of(context);
  }
}

class _RenderUnfold extends RenderShiftedBox {
  _RenderUnfold(this._factor, this._textDirection) : super(null);

  double _factor;
  set factor(double value) {
    if (value == _factor) return;
    _factor = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  /// The constraints of the child: the width as given, and any height up to the
  /// limit.
  BoxConstraints _inner(BoxConstraints c) => BoxConstraints(
    minWidth: c.minWidth,
    maxWidth: c.maxWidth,
    maxHeight: c.maxHeight,
  );

  Size _sizeFor(BoxConstraints c, Size child) =>
      c.constrain(Size(child.width, child.height * _factor));

  @override
  Size computeDryLayout(covariant BoxConstraints constraints) {
    final kid = child;
    if (kid == null) return constraints.smallest;
    return _sizeFor(constraints, kid.getDryLayout(_inner(constraints)));
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      (child?.getMinIntrinsicHeight(width) ?? 0) * _factor;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      (child?.getMaxIntrinsicHeight(width) ?? 0) * _factor;

  @override
  void performLayout() {
    final kid = child;
    if (kid == null) {
      size = constraints.smallest;
      return;
    }
    kid.layout(_inner(constraints), parentUsesSize: true);
    size = _sizeFor(constraints, kid.size);
    (kid.parentData! as BoxParentData).offset = Offset(
      _textDirection == TextDirection.rtl ? size.width - kid.size.width : 0.0,
      0,
    );
  }

  @override
  double? computeDryBaseline(
    covariant BoxConstraints constraints,
    TextBaseline baseline,
  ) => child?.getDryBaseline(_inner(constraints), baseline);
}
