import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../theme.dart';

/// Places [children] in one to three columns, depending on its width. Children
/// beside each other have the same height.
///
/// It has two columns from 600 wide and three from 1024.
///
/// ```dart
/// CivicGrid(
///   children: [
///     CivicCard(title: Text('Parking'), child: Text('Permits, fines, bays')),
///     CivicCard(title: Text('Bins'), child: Text('Collections, new bins')),
///     CivicCard(title: Text('Council tax'), child: Text('Pay, discounts')),
///   ],
/// )
/// ```
class CivicGrid extends StatelessWidget {
  /// A grid of [children].
  const CivicGrid({
    super.key,
    required this.children,
    this.maxColumns = 3,
    this.spacing = CivicSpacing.s16,
  }) : assert(maxColumns > 0 && spacing >= 0);

  /// The children, row by row.
  final List<Widget> children;

  /// The greatest number of columns.
  final int maxColumns;

  /// The space between the children.
  final double spacing;

  /// The number of columns for [width], at most [maxColumns].
  static int columnsFor(double width, {int maxColumns = 3}) => math.min(
    maxColumns,
    width < CivicLayout.medium
        ? 1
        : width < CivicLayout.expanded
        ? 2
        : 3,
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final n = columnsFor(box.maxWidth, maxColumns: maxColumns);
      if (n == 1) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          spacing: spacing,
          children: children,
        );
      }
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: spacing,
        children: [
          for (var i = 0; i < children.length; i += n)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: spacing,
                children: [
                  for (var j = i; j < i + n; j++)
                    Expanded(
                      child: j < children.length
                          ? children[j]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('children', children.length))
      ..add(IntProperty('maxColumns', maxColumns, defaultValue: 3))
      ..add(DoubleProperty('spacing', spacing, defaultValue: CivicSpacing.s16));
  }
}
