// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: FrostedApp.new,
    route: (builder) => FrostedPageRoute<void>(builder: builder),
  );

  group("a router's page:", () {
    late GlobalKey<NavigatorState> navigator;
    testPageTime(
      app: ({navigatorKey, builder, home}) {
        navigator = navigatorKey!;
        return FrostedApp(
          navigatorKey: navigatorKey,
          builder: builder,
          home: home,
        );
      },
      route: (builder) =>
          FrostedPage<void>(child: Builder(builder: builder))
              .createRoute(navigator.currentContext!),
    );
  });
}
