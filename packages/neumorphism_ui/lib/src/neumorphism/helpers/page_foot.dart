// A page's foot and the keys in it. A key of this look keeps to its words wherever it stands and takes a width only when
// it is told to (`wide`), so the foot tells it: across a phone the page's one key is as wide as the page, from 600 wide
// it is as wide as its words.
import 'package:flutter/widgets.dart';

/// Stands round what a page has at its foot.
class NeumorphicPageFoot extends InheritedWidget {
  /// The foot of a phone's page or a sheet's ([whole]), or of a wider page.
  const NeumorphicPageFoot({
    super.key,
    required this.whole,
    required super.child,
  });

  /// Whether the foot's key takes the page's width.
  final bool whole;

  /// Whether the key laid out in [box] is wide in the foot it stands in: null outside a page's foot. A width that is
  /// given (a cell of a row that shares the foot) is taken; otherwise a key that asks to be [wide] is on a phone only.
  static bool? wideIn(
    BuildContext context,
    BoxConstraints box, {
    required bool wide,
  }) {
    final foot = context
        .dependOnInheritedWidgetOfExactType<NeumorphicPageFoot>();
    return foot == null ? null : box.hasTightWidth || wide && foot.whole;
  }

  /// Whether [context] stands in a page's foot.
  static bool holds(BuildContext context) =>
      context.getInheritedWidgetOfExactType<NeumorphicPageFoot>() != null;

  @override
  bool updateShouldNotify(NeumorphicPageFoot oldWidget) =>
      oldWidget.whole != whole;
}
