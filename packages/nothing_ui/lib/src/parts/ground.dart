import 'package:flutter/widgets.dart';

/// Whether what stands here stands on a card, a dialog or a sheet rather than
/// on the page. Not exported.
class NothingGround extends InheritedWidget {
  /// [child] on a card.
  const NothingGround.card({super.key, required super.child});

  /// Whether [context] is on one.
  static bool isCard(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NothingGround>() != null;

  @override
  bool updateShouldNotify(NothingGround old) => false;
}
