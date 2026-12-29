// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:flutter_test/flutter_test.dart';
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: CyberdeckApp.new,
    route: (builder) => CyberdeckPageRoute<void>(builder: builder),
  );

  group("a router's page:", () {
    late GlobalKey<NavigatorState> navigator;
    testPageTime(
      app: ({navigatorKey, builder, home}) {
        navigator = navigatorKey!;
        return CyberdeckApp(
          navigatorKey: navigatorKey,
          builder: builder,
          home: home,
        );
      },
      route: (builder) =>
          CyberdeckPage<void>(child: Builder(builder: builder))
              .createRoute(navigator.currentContext!),
    );
  });
}
