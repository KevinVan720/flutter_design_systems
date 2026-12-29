// testPageTime on ui_core's own page route, and on a route with a transition of
// its own that takes ui_core's times.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/page_time.dart';

class _Rise extends PageTransitionsBuilder {
  const _Rise();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => ScaleTransition(scale: animation, child: child);
}

class _OwnRoute<T> extends PageRoute<T> with RawPageRouteTimes<T> {
  _OwnRoute(this.builder, {super.settings});

  final WidgetBuilder builder;

  @override
  Duration get motionDuration => const Duration(milliseconds: 400);

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get maintainState => true;

  @override
  Widget buildPage(BuildContext context, _, _) => builder(context);

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}

void main() {
  for (final (name, route) in <(String, Route<void> Function(WidgetBuilder))>[
    (
      "ui_core's own",
      (builder) =>
          RawPageRoute(transitionsBuilder: const _Rise(), builder: builder),
    ),
    ('one of its own', _OwnRoute.new),
  ]) {
    group('$name:', () {
      testPageTime(
        app: ({navigatorKey, builder, home}) => WidgetsApp(
          color: const Color(0xFFFFFFFF),
          navigatorKey: navigatorKey,
          builder: builder,
          onGenerateRoute: (_) => route((_) => home!),
        ),
        route: route,
      );
    });
  }
}
