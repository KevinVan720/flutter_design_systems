import 'package:flutter/widgets.dart';

/// Whether what stands here stands on a card, a dialog or a sheet rather than
/// on the page. Not exported.
class NothingGround extends InheritedWidget {
  /// [child] on a card.
  const NothingGround.card({super.key, required super.child}) : _dialog = false;

  /// [child] in a dialog, where a field is a line under its words.
  const NothingGround.dialog({super.key, required super.child})
    : _dialog = true;

  final bool _dialog;

  static NothingGround? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NothingGround>();

  /// Whether [context] is on one.
  static bool isCard(BuildContext context) => _of(context) != null;

  /// Whether [context] is in a dialog, on nothing else.
  static bool isDialog(BuildContext context) => _of(context)?._dialog ?? false;

  @override
  bool updateShouldNotify(NothingGround old) => _dialog != old._dialog;
}
