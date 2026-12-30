// A page's foot and the keys in it. A key of this look keeps to its words wherever it stands and takes a width only when
// it is told to (`wide`), so the foot tells it: across a phone the page's one key is as wide as the page, from 600 wide
// it is as wide as its words.
import 'package:flutter/widgets.dart';

/// Tells a button that it is at the bottom of a page.
class NeumorphicPageFoot extends InheritedWidget {
  /// The bottom of a page. With [whole] a button there is as wide as the page.
  const NeumorphicPageFoot({
    super.key,
    required this.whole,
    required super.child,
  });

  /// Whether a button is as wide as the page, as on a phone.
  final bool whole;

  /// Whether a button in [box] fills the width at the bottom of a page; null for a button in another place. [wide] is
  /// what the button asks for.
  static bool? wideIn(
    BuildContext context,
    BoxConstraints box, {
    required bool wide,
  }) {
    final foot = context
        .dependOnInheritedWidgetOfExactType<NeumorphicPageFoot>();
    return foot == null ? null : box.hasTightWidth || wide && foot.whole;
  }

  /// Whether [context] is at the bottom of a page.
  static bool holds(BuildContext context) =>
      context.getInheritedWidgetOfExactType<NeumorphicPageFoot>() != null;

  @override
  bool updateShouldNotify(NeumorphicPageFoot oldWidget) =>
      oldWidget.whole != whole;
}
