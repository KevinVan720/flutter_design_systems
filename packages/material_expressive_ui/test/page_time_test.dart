// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: ExpressiveApp.new,
    route: (builder) => ExpressivePageRoute<void>(builder: builder),
  );

  group('a full-screen dialog:', () {
    late GlobalKey<NavigatorState> navigator;
    testPageTime(
      app: ({navigatorKey, builder, home}) {
        navigator = navigatorKey!;
        return ExpressiveApp(
          navigatorKey: navigatorKey,
          builder: builder,
          home: home,
        );
      },
      route: (builder) =>
          ExpressiveFullScreenDialogPage<void>(child: Builder(builder: builder))
              .createRoute(navigator.currentContext!),
    );
  });
}
