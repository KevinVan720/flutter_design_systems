import 'package:flutter/widgets.dart';

import '../surface.dart';
import '../theme.dart';

/// How far the colour of a cell goes below the borders around it, for the cells of [brutalRuledCells]; 0 at a side
/// without a border.
class BrutalCellReach extends InheritedWidget {
  /// This [reach] for the cells in [child].
  const BrutalCellReach({super.key, required this.reach, required super.child});

  /// The distance past each side.
  final EdgeInsetsGeometry reach;

  /// The nearest one above [context]; 0 outside such a row.
  static EdgeInsets of(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<BrutalCellReach>()?.reach ??
              EdgeInsets.zero)
          .resolve(Directionality.of(context));

  @override
  bool updateShouldNotify(BrutalCellReach old) => reach != old.reach;
}

/// A cell whose colour goes a little below the borders around it. Otherwise a thin light line could show between the
/// cell and its border.
class BrutalReachingFill extends StatelessWidget {
  /// The colour [fill] below [child], past its sides by [reach].
  const BrutalReachingFill({
    super.key,
    required this.reach,
    required this.fill,
    required this.child,
  });

  /// The distance past each side.
  final EdgeInsets reach;

  /// The colour of the cell, which changes gradually.
  final Color fill;

  /// The cell.
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    fit: StackFit.passthrough,
    children: [
      Positioned(
        left: -reach.left,
        top: -reach.top,
        right: -reach.right,
        bottom: -reach.bottom,
        child: AnimatedBrutalSurface(
          motion: BrutalTheme.of(context).motion.color,
          decoration: BrutalSurfaceDecoration(
            fill: fill,
            border: fill.withValues(alpha: 0),
            foreground: fill,
            borderWidth: 0,
          ),
          child: const SizedBox.expand(),
        ),
      ),
      child,
    ],
  );
}

/// A row of [cells] with a [rule] between them, drawn over them.
///
/// Each cell is [width] wide, or takes an equal share when that is null. [reach] is how far the colour of each cell
/// goes below the borders around it, and [ruleRise] how far the rules go up past the row.
Widget brutalRuledCells({
  required List<Widget> cells,
  required double gap,
  required Widget Function() rule,
  required EdgeInsetsGeometry Function(int index) reach,
  double? width,
  MainAxisSize mainAxisSize = MainAxisSize.max,
  double ruleRise = 0,
}) {
  Widget slot(Widget child) => width == null
      ? Expanded(child: child)
      : SizedBox(width: width, child: child);
  return Stack(
    clipBehavior: Clip.none,
    fit: StackFit.passthrough,
    children: [
      Row(
        mainAxisSize: mainAxisSize,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, cell) in cells.indexed) ...[
            if (i > 0) SizedBox(width: gap),
            slot(BrutalCellReach(reach: reach(i), child: cell)),
          ],
        ],
      ),
      Positioned(
        left: 0,
        right: 0,
        top: -ruleRise,
        bottom: 0,
        child: IgnorePointer(
          child: Row(
            mainAxisSize: mainAxisSize,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cells.length; i++) ...[
                if (i > 0) rule(),
                slot(const SizedBox()),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}
