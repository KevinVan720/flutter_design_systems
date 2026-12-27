// testSwipeBack on ui_core's own page route: a design system that adds nothing
// passes.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/swipe_back.dart';

class _Fade extends PageTransitionsBuilder {
  const _Fade();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}

Route<T> _route<T>(RouteSettings? settings, WidgetBuilder builder) =>
    RawPageRoute<T>(
      settings: settings,
      transitionsBuilder: const _Fade(),
      builder: builder,
    );

void main() {
  testSwipeBack(
    app: ({navigatorKey, builder, home}) => WidgetsApp(
      color: const Color(0xFFFFFFFF),
      navigatorKey: navigatorKey,
      builder: builder,
      onGenerateRoute: (settings) => _route<void>(settings, (_) => home!),
    ),
    route: (builder) => _route<void>(null, builder),
  );
}
