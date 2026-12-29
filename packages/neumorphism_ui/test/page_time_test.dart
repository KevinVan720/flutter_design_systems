// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: NeumorphicApp.new,
    route: (builder) => NeumorphicPageRoute<void>(builder: builder),
  );

  group("a router's page:", () {
    late GlobalKey<NavigatorState> navigator;
    testPageTime(
      app: ({navigatorKey, builder, home}) {
        navigator = navigatorKey!;
        return NeumorphicApp(
          navigatorKey: navigatorKey,
          builder: builder,
          home: home,
        );
      },
      route: (builder) =>
          NeumorphicPage<void>(child: Builder(builder: builder))
              .createRoute(navigator.currentContext!),
    );
  });

  group('one that a router raises as a whole page:', () {
    late GlobalKey<NavigatorState> navigator;
    testPageTime(
      app: ({navigatorKey, builder, home}) {
        navigator = navigatorKey!;
        return NeumorphicApp(
          navigatorKey: navigatorKey,
          builder: builder,
          home: home,
        );
      },
      route: (builder) => NeumorphicSheetPage<void>(
        fullScreen: true,
        child: Builder(builder: builder),
      ).createRoute(navigator.currentContext!),
    );
  });
}
