import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawFocusShown, RawTapTargets;

import '../surface/face.dart';
import 'common.dart';
import 'outset.dart';

/// Controls joined into one: buttons, fields and selects side by side, with one
/// line between two and corners only at the ends.
///
/// ```dart
/// AntCompact(
///   children: [
///     Expanded(child: AntInput(hintText: 'Address')),
///     AntButton(onPressed: copy, child: const Text('Copy')),
///   ],
/// )
/// ```
///
/// A button with more behind an arrow is an [AntButton] beside an
/// [AntDropdown] whose own button is an [AntButton.icon].
///
/// {@category Inputs}
class AntCompact extends StatelessWidget {
  /// The controls [children] in one.
  const AntCompact({super.key, required this.children});

  /// The controls; one in an [Expanded] takes the room that is left.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => antJoined(children);

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(IntProperty('children', children.length));
  }
}

/// [children] as one row, each with the line it shares with the one before it;
/// that of the one at [top] is seen whole. Not exported.
Widget antJoined(List<Widget> children, {int? top}) => _Joined(children, top);

/// Says which ends of a control are the ends of what it is joined into. Not
/// exported.
class AntJoint extends InheritedWidget {
  /// Tells [child].
  const AntJoint({
    super.key,
    required this.start,
    required this.end,
    required super.child,
  });

  /// Whether it is the first.
  final bool start;

  /// Whether it is the last.
  final bool end;

  /// [own] with corners only at the ends of the row it is in.
  static AntFace faceOf(AntPart part, AntFace own) {
    final joint = part.context.dependOnInheritedWidgetOfExactType<AntJoint>();
    if (joint == null || joint.start && joint.end) return own;
    final all = part.cornersOf(own);
    final ltr = part.direction == TextDirection.ltr;
    final left = ltr ? joint.start : joint.end;
    final right = ltr ? joint.end : joint.start;
    return own.copyWith(
      corners: BorderRadius.only(
        topLeft: left ? all.topLeft : Radius.zero,
        bottomLeft: left ? all.bottomLeft : Radius.zero,
        topRight: right ? all.topRight : Radius.zero,
        bottomRight: right ? all.bottomRight : Radius.zero,
      ),
    );
  }

  /// The least width of a control in a row: what a finger or the pointer needs.
  /// Its face is as wide as its target there, and no room shows between two of
  /// them. 0 for a control by itself.
  static double leastOf(BuildContext context) {
    final joint = context.dependOnInheritedWidgetOfExactType<AntJoint>();
    if (joint == null || joint.start && joint.end) return 0;
    return RawTapTargets.of(context).sizeOn().width;
  }

  @override
  bool updateShouldNotify(AntJoint old) => old.start != start || old.end != end;
}

class _Joined extends StatefulWidget {
  const _Joined(this.children, this.top);

  final List<Widget> children;
  final int? top;

  @override
  State<_Joined> createState() => _JoinedState();
}

class _JoinedState extends State<_Joined> {
  int? _over, _focused;
  late final RawFocusShown _ring = RawFocusShown((_) => setState(() {}));

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  Widget _one(int i, Widget child) => AntOutset(
    start: i == 0 ? 0 : 1,
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (has) {
        if (!has && _focused != i) return;
        setState(() => _focused = has ? i : null);
        _ring.onFocusChange(has);
      },
      child: MouseRegion(
        opaque: false,
        onEnter: (_) => setState(() => _over = i),
        onExit: (_) => setState(() {
          if (_over == i) _over = null;
        }),
        child: AntJoint(
          start: i == 0,
          end: i == widget.children.length - 1,
          child: child,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => _Row(
    top: _ring.value ? _focused : widget.top ?? _over,
    children: [
      for (final (i, child) in widget.children.indexed)
        if (child is Flexible)
          Flexible(
            key: child.key,
            flex: child.flex,
            fit: child.fit,
            child: _one(i, child.child),
          )
        else
          KeyedSubtree(key: child.key, child: _one(i, child)),
    ],
  );
}

// A row that paints one of them last: its whole line and its ring show.
class _Row extends Row {
  const _Row({required this.top, required super.children})
    : super(mainAxisSize: MainAxisSize.min);

  final int? top;

  @override
  RenderFlex createRenderObject(BuildContext context) => _RenderRow(
    direction: direction,
    mainAxisAlignment: mainAxisAlignment,
    mainAxisSize: mainAxisSize,
    crossAxisAlignment: crossAxisAlignment,
    textDirection: getEffectiveTextDirection(context),
    verticalDirection: verticalDirection,
  )..top = top;

  @override
  void updateRenderObject(BuildContext context, RenderFlex renderObject) {
    super.updateRenderObject(context, renderObject);
    (renderObject as _RenderRow).top = top;
  }
}

class _RenderRow extends RenderFlex {
  _RenderRow({
    super.direction,
    super.mainAxisAlignment,
    super.mainAxisSize,
    super.crossAxisAlignment,
    super.textDirection,
    super.verticalDirection,
  });

  int? _top;
  set top(int? value) {
    if (value == _top) return;
    _top = value;
    markNeedsPaint();
  }

  @override
  void defaultPaint(PaintingContext context, Offset offset) {
    RenderBox? last;
    var child = firstChild;
    for (var i = 0; child != null; i++) {
      final place = child.parentData! as FlexParentData;
      if (i == _top) {
        last = child;
      } else {
        context.paintChild(child, place.offset + offset);
      }
      child = place.nextSibling;
    }
    if (last != null) {
      final place = last.parentData! as FlexParentData;
      context.paintChild(last, place.offset + offset);
    }
  }
}
