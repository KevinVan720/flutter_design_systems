import 'package:flutter/widgets.dart';

/// Whether the page round a piece is the one in use: false under another
/// page, a dialog or a sheet, so that nothing there moves by itself. Not
/// exported.
///
/// A route puts one round its page, and a route inside a navigator of its own
/// hears of what covers that navigator too.
class AuroraSight extends StatelessWidget {
  /// Tells [child] whether it is in use.
  const AuroraSight({super.key, required this.child});

  /// The page.
  final Widget child;

  /// Whether the page round [context] is in use.
  static bool of(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<_Sight>()?.current ?? true) &&
      (ModalRoute.isCurrentOf(context) ?? true);

  @override
  Widget build(BuildContext context) =>
      _Sight(current: of(context), child: child);
}

class _Sight extends InheritedWidget {
  const _Sight({required this.current, required super.child});

  final bool current;

  @override
  bool updateShouldNotify(_Sight old) => old.current != current;
}
