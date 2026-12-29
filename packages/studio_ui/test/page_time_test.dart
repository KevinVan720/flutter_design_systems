// With less motion a page is there, and gone, within 100 ms, also with an iPhone's setting, which leaves the route's own
// times as they are.
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';
import 'package:ui_core_test/page_time.dart';

void main() {
  testPageTime(
    app: StudioApp.new,
    route: (builder) => StudioPageRoute<void>(builder: builder),
  );

  group('one that a router raises as a whole page:', () {
    late GlobalKey<NavigatorState> navigator;
    testPageTime(
      app: ({navigatorKey, builder, home}) {
        navigator = navigatorKey!;
        return StudioApp(
          navigatorKey: navigatorKey,
          builder: builder,
          home: home,
        );
      },
      route: (builder) => StudioSheetPage<void>(
        fullScreen: true,
        child: Builder(builder: builder),
      ).createRoute(navigator.currentContext!),
    );
  });
}
