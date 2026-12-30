// testStatusBarTap passes for a screen with ui_core's RawStatusBarScrollToTop, with a list on it or scrolling as a whole.
import 'package:flutter/widgets.dart';
import 'package:ui_core/ui_core.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBarTap(
    app: (brightness, home) => WidgetsApp(
      color: const Color(0xFF000000),
      pageRouteBuilder: <T>(settings, builder) => RawPageRoute<T>(
        settings: settings,
        transitionsBuilder: const FadeUpwardsPageTransitionsBuilder(),
        builder: builder,
      ),
      home: home,
    ),
    pages: {
      'a page that scrolls': (context) => const RawStatusBarScrollToTop(
        child: SingleChildScrollView(child: SizedBox(height: 2000)),
      ),
      'a list under a bar': (context) => RawStatusBarScrollToTop(
        child: Column(
          children: [
            const SizedBox(height: 56),
            Expanded(child: ListView(children: const [SizedBox(height: 2000)])),
          ],
        ),
      ),
    },
  );
}
