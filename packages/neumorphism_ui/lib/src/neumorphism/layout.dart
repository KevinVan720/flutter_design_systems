// Layout: the 12-column grid and a column whose rows take up the slack. Cards in a row share a height and their lists
// grow, so no card ends in a hole. Neither needs IntrinsicHeight, and neither crashes under a scroll view.

import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'helpers/part_layout.dart';
import 'theme.dart';

/// Widgets beside each other in a window of 1024 or wider, and below each other in a narrower one. The width is divided
/// into 12 columns, and [spans] says how many each widget takes.
///
/// ```dart
/// NeumorphicRow(spans: [8, 4], children: [Text('Main'), Text('Aside')])
/// ```
class NeumorphicRow extends StatelessWidget {
  /// A row of [children].
  const NeumorphicRow({
    super.key,
    required this.spans,
    required this.children,
    this.from,
  });

  /// The share of each child, in columns if they add up to 12. A child without a number has 1.
  final List<int> spans;

  /// The widgets.
  final List<Widget> children;

  /// The size class from which the children are beside each other, measured on the row itself. With
  /// [NeumorphicWindow.medium], a tablet shows a list beside the open item. Null does so only in a window of 1024 or
  /// wider.
  final NeumorphicWindow? from;

  @override
  Widget build(BuildContext context) {
    assert(spans.every((s) => s > 0));
    final from = this.from;
    if (NeumorphicTheme.of(context).desk) return _apart(context);
    if (from == null) return NeumorphicColumn(gap: 28, children: children);
    return LayoutBuilder(
      builder: (context, box) =>
          NeumorphicWindow.forWidth(box.maxWidth).index >= from.index
          ? _apart(context)
          : NeumorphicColumn(gap: 28, children: children),
    );
  }

  Widget _apart(BuildContext context) {
    final shares = [
      for (var i = 0; i < children.length; i++)
        i < spans.length ? math.max(0, spans[i]) : 1,
    ];
    return NeumorphicEqualRow(
      flex: shares,
      gap: 28,
      // A grid of as many columns as the spans add up to, so a span crosses its gutters and the row is filled.
      columns: math.max(1, shares.fold(0, (a, b) => a + b)),
      // Side by side, each section is a column of its own keylines: a page's halves don't share a row. Each is a
      // column for the keyboard too: Tab walks down one before the next, in the order a screen reader and a browser
      // read them, never across from a list's row to the pane beside it and back.
      children: [
        for (final child in children)
          FocusTraversalGroup(
            policy: FocusTraversalGroup.maybeOf(context),
            child: child,
          ),
      ],
    );
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IterableProperty<int>('spans', spans))
      ..add(EnumProperty<NeumorphicWindow>('from', from, defaultValue: null));
  }
}
