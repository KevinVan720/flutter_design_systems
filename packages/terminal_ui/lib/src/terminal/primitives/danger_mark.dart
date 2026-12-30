import 'package:flutter/widgets.dart';

import '../theme.dart';

/// The label of an action that deletes something, with a "✗" before it.
class TermDangerMarked extends StatelessWidget {
  /// Shows [child], with the mark if [marked].
  const TermDangerMarked({
    super.key,
    required this.marked,
    required this.style,
    required this.child,
  });

  /// Whether the action deletes something.
  final bool marked;

  /// The text style of the mark.
  final TextStyle style;

  /// The label.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!marked) return child;
    return Row(
      mainAxisSize: MainAxisSize.min,
      // On the words' first line, when they wrap.
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            context.termGlyphs.cross,
            maxLines: 1,
            softWrap: false,
            style: style,
          ),
        ),
        SizedBox(width: context.termGrid.cellWidth),
        Flexible(child: child),
      ],
    );
  }
}
