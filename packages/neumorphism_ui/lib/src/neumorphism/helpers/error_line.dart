// The one line an error takes under its control: the look's error mark on its warmed bead, and the words in the caption
// and the ink.
import 'package:flutter/widgets.dart';

import '../theme.dart';
import 'error_mark.dart';

/// An error text, usually a [Text], as below a field.
class NeumorphicErrorLine extends StatelessWidget {
  /// An error text that shows [child].
  const NeumorphicErrorLine({
    super.key,
    required this.child,
    this.live = true,
    this.mark = true,
  });

  /// The text.
  final Widget child;

  /// Whether a screen reader reads it when it appears.
  final bool live;

  /// Whether it has an error mark. Set it to false below a field that has one already.
  final bool mark;

  @override
  Widget build(BuildContext context) {
    final t = NeumorphicTheme.of(context);
    return Semantics(
      liveRegion: live,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // The error mark in the danger ink and the words in it: the line reads as a failure, not as a note, and
          // never by colour alone.
          if (mark) ...[
            const NeumorphicErrorMark(size: 20, glyphSize: 12),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: DefaultTextStyle.merge(
              style: t.textTheme.caption.copyWith(
                color: t.colors.danger,
                fontWeight: FontWeight.w600,
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}
