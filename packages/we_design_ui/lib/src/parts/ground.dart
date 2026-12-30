import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

enum _On { page, card, raised }

/// Tells the components in it whether they are on the page, on a card or on
/// something over the page.
class WeGround extends InheritedWidget {
  /// Tells [child] that it is on a card.
  const WeGround.card({super.key, required super.child}) : _on = _On.card;

  /// Tells [child] that it is on something over the page, such as a menu.
  const WeGround.raised({super.key, required super.child}) : _on = _On.raised;

  /// Tells [child] that it is on a page again.
  const WeGround.page({super.key, required super.child}) : _on = _On.page;

  final _On _on;

  static _On _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WeGround>()?._on ?? _On.page;

  /// Whether [context] is on a card or on something over the page.
  static bool isCard(BuildContext context) => _of(context) != _On.page;

  /// The background colour at [context].
  static Color colorOf(BuildContext context) {
    final c = WeTheme.of(context).colors;
    return switch (_of(context)) {
      _On.page => c.page,
      _On.card => c.card,
      _On.raised => c.raised,
    };
  }

  @override
  bool updateShouldNotify(WeGround old) => _on != old._on;
}
