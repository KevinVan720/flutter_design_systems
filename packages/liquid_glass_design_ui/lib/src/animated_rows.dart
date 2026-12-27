import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';

/// Rows that come, go and change places as [items] changes, as the rows of iOS's lists do: tasks, the steps of a plan, files on their way.
///
/// ```dart
/// GlassAnimatedRows<Task>(
///   items: tasks,
///   keyOf: (task) => task.id,
///   itemBuilder: (context, task) => GlassListRow(title: Text(task.name)),
/// )
/// ```
///
/// A row that comes fades in where it will stand while the rows under it glide down off it, one that goes fades while they cover it, and one with a
/// new place moves there. Give it the new list and nothing else: [keyOf] says which rows are the same. Rows that change places pass over one
/// another: give them the [background] they lie on, and one covers the other. With Reduce Motion every row stands in its place at once and a new one
/// fades in. A row on its way out takes no taps and no focus and isn't read. Every row is built: for some hundred, not thousands. A
/// [GlassListSection] animates the rows of its card itself.
class GlassAnimatedRows<T> extends StatelessWidget {
  /// Rows of [items], the first at the top.
  const GlassAnimatedRows({
    super.key,
    required this.items,
    required this.itemBuilder,
    this.keyOf,
    this.spacing = 0,
    this.background,
  });

  /// The items, in order.
  final List<T> items;

  /// Builds an item's row.
  final Widget Function(BuildContext context, T item) itemBuilder;

  /// What tells an item from the others and stays the same from list to list; the item itself when null.
  final Object? Function(T item)? keyOf;

  /// The room between two rows.
  final double spacing;

  /// The colour behind each row, that of the card or the page they lie on, so that a row on its way covers those it passes; none when null.
  final Color? background;

  // Measured from UICollectionView's lists on iOS: rows added, deleted and moved.
  static const _motion = RawMotion.spring(dampingRatio: 1, stiffness: 444);

  @override
  Widget build(BuildContext context) => RawAnimatedRows<T>(
    items: items,
    itemBuilder: background == null
        ? itemBuilder
        : (context, item) =>
              ColoredBox(color: background!, child: itemBuilder(context, item)),
    keyOf: keyOf,
    spacing: spacing,
    motion: _motion,
    transitionBuilder: (context, details, child) => ClipRect(
      clipper: _Uncovered(details.presence, spacing),
      child: FadeTransition(opacity: details.presence, child: child),
    ),
  );

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(IntProperty('items', items.length))
      ..add(DoubleProperty('spacing', spacing, defaultValue: 0.0))
      ..add(ColorProperty('background', background, defaultValue: null));
  }
}

// As much of a row that comes or goes as the rows under it leave free: they have no ground of their own that would cover it.
class _Uncovered extends CustomClipper<Rect> {
  const _Uncovered(this.presence, this.spacing) : super(reclip: presence);

  final Animation<double> presence;
  final double spacing;

  // Beside and above it nothing is cut, not even a ring.
  static const _far = 100.0;

  @override
  Rect getClip(Size size) {
    final free = (size.height + spacing) * presence.value;
    return Rect.fromLTRB(
      -_far,
      -_far,
      size.width + _far,
      presence.value < 1 ? math.min(free, size.height) : size.height + _far,
    );
  }

  @override
  bool shouldReclip(_Uncovered old) =>
      old.presence != presence || old.spacing != spacing;
}
