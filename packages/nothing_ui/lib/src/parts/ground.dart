import 'package:flutter/widgets.dart';

/// Tells whether something is on a card, a dialog or a sheet, and not directly
/// on the page.
class NothingGround extends InheritedWidget {
  /// [child] on a card.
  const NothingGround.card({super.key, required super.child}) : _dialog = false;

  /// [child] in a dialog, where a text field is only a line.
  const NothingGround.dialog({super.key, required super.child})
    : _dialog = true;

  final bool _dialog;

  static NothingGround? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NothingGround>();

  /// Whether [context] is on a card, a dialog or a sheet.
  static bool isCard(BuildContext context) => _of(context) != null;

  /// Whether [context] is directly in a dialog.
  static bool isDialog(BuildContext context) => _of(context)?._dialog ?? false;

  @override
  bool updateShouldNotify(NothingGround old) => _dialog != old._dialog;
}
