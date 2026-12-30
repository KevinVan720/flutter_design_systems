// The status bar's signs stand out from the page under them, whatever the phone's own mode, and a tap on an iPhone's
// leads the page to its top.
import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_expressive_ui/material_expressive_ui.dart';
import 'package:ui_core_test/status_bar.dart';

void main() {
  testStatusBar(
    app: (brightness, home) =>
        ExpressiveApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const ExpressiveScaffold(
        topBar: ExpressiveAppBar(title: Text('Today')),
        body: SizedBox(height: 200),
      ),
    },
  );
  testStatusBarTap(
    app: (brightness, home) =>
        ExpressiveApp(brightness: brightness, home: home),
    pages: {
      'a page': (context) => const ExpressiveScaffold(
        topBar: ExpressiveAppBar(title: Text('Today')),
        body: SizedBox(height: 2000),
      ),
    },
  );

  testWidgets('with a sheet open a tap leads what is in it to its top, and not '
      'the page', (tester) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(390, 844)
      ..padding = const FakeViewPadding(top: 48)
      ..viewPadding = const FakeViewPadding(top: 48);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ExpressiveApp(
        home: ExpressiveScaffold(
          topBar: ExpressiveAppBar.none,
          body: const SizedBox(height: 3000, child: Text('Page')),
        ),
      ),
    );
    ScrollPosition of(String words) => Scrollable.of(
      tester.element(find.text(words)),
      axis: Axis.vertical,
    ).position;
    final page = of('Page')..jumpTo(300);
    unawaited(
      showExpressiveBottomSheet<void>(
        tester.element(find.text('Page')),
        builder: (context) => ListView(
          children: const [SizedBox(height: 3000, child: Text('Sheet'))],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final sheet = of('Sheet')..jumpTo(200);
    await tester.pump();
    tester.simulateStatusBarTap();
    await tester.pumpAndSettle();
    expect(sheet.pixels, 0);
    expect(page.pixels, 300);
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
