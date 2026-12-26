import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lays [child] out [by] wider on each side than the room it is given, so that
/// a row with some room round its words has the words on the page's own edge
/// and its hover round them.
class SetOut extends StatelessWidget {
  const SetOut({super.key, required this.by, required this.child});

  final double by;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => OverflowBox(
      minWidth: box.maxWidth + 2 * by,
      maxWidth: box.maxWidth + 2 * by,
      fit: OverflowBoxFit.deferToChild,
      child: child,
    ),
  );
}
