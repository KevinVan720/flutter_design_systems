// On a phone a sheet and an action sheet cover the navigation bar.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';
import 'package:ui_core_test/sheet.dart';

const _places = [
  HologramDestination(icon: SizedBox.square(dimension: 20), label: 'Books'),
  HologramDestination(icon: SizedBox.square(dimension: 20), label: 'Settings'),
];

void main() {
  testSheetOverBar(
    app: (home) => HologramApp(home: home),
    overBar: (body) => HologramScaffold(
      destinations: _places,
      selectedIndex: 0,
      onDestinationSelected: (_) {},
      body: body,
    ),
    open: (context, builder) => showHologramBottomSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showHologramActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows)
          HologramSheetAction(Text(row), onPressed: () {}),
      ],
    ),
  );

  // A widget test draws the light without its shader, whole at any time: this
  // reads how much of it has appeared.
  for (final (name, show) in [
    (
      'a sheet',
      (BuildContext context) => showHologramBottomSheet<void>(
        context: context,
        title: const Text('New task'),
        builder: (_) => const SizedBox(height: 300),
      ),
    ),
    (
      'an action sheet',
      (BuildContext context) => showHologramActionSheet(
        context: context,
        title: const Text('Move to'),
        actions: [
          for (final row in ['Books', 'Letters', 'Tools'])
            HologramSheetAction(Text(row), onPressed: () {}),
        ],
      ),
    ),
  ]) {
    for (final wide in [false, true]) {
      testWidgets(
        wide
            ? 'the light of $name in the middle of a window builds up'
            : 'the light of $name on a phone is whole, also under a finger',
        (tester) async {
          tester.view
            ..devicePixelRatio = 1
            ..physicalSize = Size(wide ? 900 : 402, 874);
          addTearDown(tester.view.reset);
          final page = GlobalKey();
          await tester.pumpWidget(HologramApp(home: SizedBox(key: page)));
          await tester.pumpAndSettle();
          unawaited(show(page.currentContext!));
          double least() => [
            for (final light in tester.widgetList<HologramSurface>(
              find.byType(HologramSurface),
            ))
              light.build?.value ?? 1,
          ].reduce(math.min);
          final coming = <double>[];
          await tester.pump();
          for (var i = 0; i < 4; i++) {
            await tester.pump(const Duration(milliseconds: 30));
            coming.add(least());
          }
          await tester.pumpAndSettle();
          expect(least(), greaterThan(.99));
          if (wide) {
            expect(coming.first, lessThan(.9));
            return;
          }
          expect(coming, everyElement(1));
          final title = find.text(name == 'a sheet' ? 'New task' : 'Move to');
          final finger = await tester.startGesture(tester.getCenter(title));
          final top = tester.getRect(title).top;
          for (var i = 0; i < 6; i++) {
            await finger.moveBy(const Offset(0, 20));
            await tester.pump(const Duration(milliseconds: 16));
          }
          expect(tester.getRect(title).top - top, greaterThan(80));
          expect(least(), 1);
          await finger.up();
          await tester.pumpAndSettle();
        },
      );
    }
  }
}
