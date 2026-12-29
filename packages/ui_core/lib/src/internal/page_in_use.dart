/// Whether the page round a widget is the one in front, for what goes as
/// another opens over it. Inside ui_core; not exported.
library;

import 'package:flutter/widgets.dart';

/// Tells what is in [child] whether the page round this is in use: a page of a
/// `Navigator` in it stays the current one of that navigator while a menu, a
/// dialog or a page opens over them all.
class PageInUse extends StatelessWidget {
  /// Tells [child].
  const PageInUse({super.key, required this.child});

  /// What is on the page.
  final Widget child;

  /// Whether no route stands over the page round [context], nor over the page
  /// that one is in; it builds again when that changes.
  static bool of(BuildContext context) =>
      (context.dependOnInheritedWidgetOfExactType<_InUse>()?.inUse ?? true) &&
      (ModalRoute.isCurrentOf(context) ?? true);

  @override
  Widget build(BuildContext context) =>
      _InUse(inUse: of(context), child: child);
}

class _InUse extends InheritedWidget {
  const _InUse({required this.inUse, required super.child});

  final bool inUse;

  @override
  bool updateShouldNotify(_InUse old) => old.inUse != inUse;
}
