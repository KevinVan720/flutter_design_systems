import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A row or a column in which the child with the focus is painted over the
/// others, so that its focus ring is whole.
class SpectrumJoined extends StatefulWidget {
  /// A row or a column of [children].
  const SpectrumJoined({
    super.key,
    this.direction = Axis.horizontal,
    this.mainAxisSize = MainAxisSize.min,
    this.crossAxisAlignment = CrossAxisAlignment.center,
    this.spacing = 0,
    required this.children,
  });

  /// Whether they are in a row or in a column.
  final Axis direction;

  /// Whether it takes all the space along [direction].
  final MainAxisSize mainAxisSize;

  /// How they are aligned across [direction].
  final CrossAxisAlignment crossAxisAlignment;

  /// The space between two of them.
  final double spacing;

  /// The children; one in a [Flexible] takes the space that is left.
  final List<Widget> children;

  @override
  State<SpectrumJoined> createState() => _SpectrumJoinedState();
}

class _SpectrumJoinedState extends State<SpectrumJoined> {
  int? _focused;

  Widget _heard(int i, Widget child) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    includeSemantics: false,
    onFocusChange: (has) {
      if (has) {
        setState(() => _focused = i);
      } else if (_focused == i) {
        setState(() => _focused = null);
      }
    },
    child: child,
  );

  @override
  Widget build(BuildContext context) => _FocusLast(
    last: _focused,
    direction: widget.direction,
    mainAxisSize: widget.mainAxisSize,
    crossAxisAlignment: widget.crossAxisAlignment,
    spacing: widget.spacing,
    children: [
      for (final (i, child) in widget.children.indexed)
        if (child is Flexible)
          Flexible(
            key: child.key,
            flex: child.flex,
            fit: child.fit,
            child: _heard(i, child.child),
          )
        else
          KeyedSubtree(key: child.key, child: _heard(i, child)),
    ],
  );
}

class _FocusLast extends Flex {
  const _FocusLast({
    required this.last,
    required super.direction,
    required super.mainAxisSize,
    required super.crossAxisAlignment,
    required super.spacing,
    required super.children,
  });

  final int? last;

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderFocusLast(
    direction: direction,
    mainAxisSize: mainAxisSize,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
    spacing: spacing,
  )..last = last;

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderFocusLast).last = last;
  }
}

class _RenderFocusLast extends RenderFlex {
  _RenderFocusLast({
    required super.direction,
    required super.mainAxisSize,
    required super.crossAxisAlignment,
    required super.textDirection,
    required super.spacing,
  });

  int? _last;
  set last(int? value) {
    if (value == _last) return;
    _last = value;
    markNeedsPaint();
  }

  @override
  void defaultPaint(PaintingContext context, Offset offset) {
    final children = getChildrenAsList();
    void paint(RenderBox child) => context.paintChild(
      child,
      (child.parentData! as FlexParentData).offset + offset,
    );
    for (final (i, child) in children.indexed) {
      if (i != _last) paint(child);
    }
    if (_last case final last? when last < children.length) {
      paint(children[last]);
    }
  }
}
