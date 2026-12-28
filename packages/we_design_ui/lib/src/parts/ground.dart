import 'package:flutter/widgets.dart';

import '../theme/theme.dart';

enum _On { page, card, raised }

/// Whether what stands here stands on a card, a dialog or a sheet rather than
/// on the page. Not exported.
class WeGround extends InheritedWidget {
  /// [child] on a card.
  const WeGround.card({super.key, required super.child}) : _on = _On.card;

  /// [child] on what floats: a popover, a menu.
  const WeGround.raised({super.key, required super.child}) : _on = _On.raised;

  /// [child] on a page of its own again, as in a picture shown whole.
  const WeGround.page({super.key, required super.child}) : _on = _On.page;

  final _On _on;

  static _On _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WeGround>()?._on ?? _On.page;

  /// Whether [context] is on one.
  static bool isCard(BuildContext context) => _of(context) != _On.page;

  /// The colour under [context].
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
