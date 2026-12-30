import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart' show RawPageRouteTimes;

import '../theme.dart';
import 'route_motion.dart';

/// A page for a declarative router, such as go_router, with Ledger's page transition.
///
/// ```dart
/// LedgerPage<void>(name: 'account', child: const AccountPage())
/// ```
class LedgerPage<T> extends Page<T> {
  /// A page showing [child].
  const LedgerPage({required this.child, super.key, super.name});

  /// What the page shows.
  final Widget child;

  @override
  Route<T> createRoute(BuildContext context) => _LedgerPageRoute<T>(this);
}

/// The route of a [LedgerPage].
class _LedgerPageRoute<T> extends PageRoute<T>
    with RawPageRouteTimes<T>, LedgerRouteMotion<T> {
  _LedgerPageRoute(LedgerPage<T> page) : super(settings: page);

  LedgerPage<T> get _page => settings as LedgerPage<T>;

  @override
  Widget buildContent(BuildContext context) =>
      ColoredBox(color: context.ledgerTheme.background, child: _page.child);

  @override
  bool get maintainState => true;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}
