import 'package:flutter/widgets.dart';

import '../theme/static_color.dart';
import '../theme/theme.dart';

/// The width of a [SpectrumDivider].
///
/// {@category Containers}
enum SpectrumDividerSize {
  /// 1 wide, for between the rows of a list or inside a card.
  s(1),

  /// 2 wide, for between the sections of a page.
  m(2),

  /// 4 wide and much stronger, for below the title of a page.
  l(4);

  const SpectrumDividerSize(this.width);

  /// The width.
  final double width;
}

/// A line between two things.
///
/// {@category Containers}
class SpectrumDivider extends StatelessWidget {
  /// A line.
  const SpectrumDivider({
    super.key,
    this.size = SpectrumDividerSize.m,
    this.direction = Axis.horizontal,
    this.staticColor,
    this.color,
  });

  /// How wide and strong it is.
  final SpectrumDividerSize size;

  /// Whether it is horizontal or vertical. A vertical one is as tall as its
  /// parent allows, and needs a parent with a limited height.
  final Axis direction;

  /// White or black, for a line on a picture or a coloured background.
  final SpectrumStaticColor? staticColor;

  /// The colour; the theme's grey when null.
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
