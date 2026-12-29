import 'package:flutter/widgets.dart';

/// What stands at the end of a field of words, such as the arrow that sends: on
/// the middle of their last line, however large the words are.
///
/// It goes into a [Row] whose children keep to its foot, beside words with [room]
/// over and under them. One line of words and what stands beside it then share
/// their middle with the field.
class OnLastLine extends StatelessWidget {
  /// [child], beside words in [style].
  const OnLastLine({
    super.key,
    required this.style,
    required this.room,
    this.width = 0,
    required this.child,
  });

  /// How the words are set.
  final TextStyle style;

  /// The room over and under the words. With it a line is as high as [child], or
  /// higher.
  final double room;

  /// How wide this is at the least.
  final double width;

  /// What stands there.
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final line =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    return ConstrainedBox(
      constraints: BoxConstraints(minWidth: width, minHeight: line + 2 * room),
      child: Center(widthFactor: 1, heightFactor: 1, child: child),
    );
  }
}
