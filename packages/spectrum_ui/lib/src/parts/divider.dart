import 'package:flutter/widgets.dart';

import '../theme/static_color.dart';
import '../theme/theme.dart';

/// How strong a [SpectrumDivider] is.
///
/// {@category Containers}
enum SpectrumDividerSize {
  /// 1 wide: between the rows of a list or the parts of a card.
  s(1),

  /// 2 wide: between the parts of a page.
  m(2),

  /// 4 wide and black: under the title of a page.
  l(4);

  const SpectrumDividerSize(this.width);

  /// How wide the line is.
  final double width;
}

/// A line between two things.
///
/// {@category Containers}
class SpectrumDivider extends StatelessWidget {
  /// A line across the page.
  const SpectrumDivider({
    super.key,
    this.size = SpectrumDividerSize.m,
    this.direction = Axis.horizontal,
    this.staticColor,
    this.color,
  });

  /// How strong it is.
  final SpectrumDividerSize size;

  /// Across the page, or down it between two things in a row.
  final Axis direction;

  /// Its colour on a picture or a coloured ground.
  final SpectrumStaticColor? staticColor;

  /// Its own colour, in place of the look's grey.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = SpectrumTheme.of(context).colors;
    final strong = size == SpectrumDividerSize.l;
    final step = strong ? 800 : 200;
    final across = direction == Axis.horizontal;
    final line = DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        color: color ?? staticColor?[step] ?? c.gray[step],
      ),
    );
    if (across) {
      return SizedBox(width: double.infinity, height: size.width, child: line);
    }
    // As high as there is room for, and gone where that has no end.
    return LimitedBox(
      maxHeight: 0,
      child: SizedBox(width: size.width, height: double.infinity, child: line),
    );
  }
}
