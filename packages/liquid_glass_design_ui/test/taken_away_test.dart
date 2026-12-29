import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// An app may take a part away while a finger is on it: a list that turns into a loading page as a pull starts a refresh, a row that is gone.
// The finger goes on telling the part where it is until it lifts, and nothing may throw then.
void main() {
  final row = GlassSwipeRow(
    endActions: [
      GlassSwipeAction(
        label: 'Archive',
        icon: const SizedBox.square(dimension: 20),
        onPressed: () {},
      ),
    ],
    child: GlassListRow(title: const Text('Row'), onTap: () {}),
  );
  final parts = <String, Widget>{
    'a row that opens a page': GlassListRow(
      title: const Text('Row'),
      accessory: GlassRowAccessory.chevron,
      onTap: () {},
    ),
    'a row with swipe actions': row,
    'a chart': SizedBox(
      height: 240,
      child: GlassBarChart(
        semanticLabel: 'Steps',
        categories: const ['Mon', 'Tue', 'Wed'],
        series: const [
          GlassChartSeries(label: 'Walk', values: [4, 8, 6]),
          GlassChartSeries(label: 'Run', values: [2, 3, 5]),
        ],
        onSelected: (_) {},
      ),
    ),
    'a rating': GlassRating(value: 3, onChanged: (_) {}),
    'a ruler': GlassRulerPicker(value: 0, min: -10, max: 10, onChanged: (_) {}),
    'a menu picker': GlassMenuPicker<int>(
      value: 1,
      options: const [1, 2],
      onChanged: (_) {},
    ),
    'a menu of plain words': GlassMenu(
      items: [GlassMenuItem(label: 'Copy', onPressed: () {})],
      child: const Text('More'),
    ),
    'a stepper': GlassStepper(value: 1, onChanged: (_) {}),
    'a slider': GlassSlider(value: .5, onChanged: (_) {}),
    'a switch': GlassSwitch(value: true, onChanged: (_) {}),
  };
  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    for (final MapEntry(key: name, value: part) in parts.entries) {
      testWidgets('$name taken away under a finger', (t) async {
        for (final (kind, lifts) in [
          (PointerDeviceKind.touch, true),
          (PointerDeviceKind.touch, false),
          (PointerDeviceKind.mouse, true),
        ]) {
          await t.pumpWidget(
            GlassApp(
              home: Center(
                child: SizedBox(width: 360, child: Center(child: part)),
              ),
            ),
          );
          await t.pump(const Duration(milliseconds: 300));
          final at = t.getRect(find.byWidget(part)).center;
          final finger = await t.startGesture(at, kind: kind);
          await t.pump(const Duration(milliseconds: 20));
          await t.pumpWidget(const SizedBox());
          await finger.moveBy(const Offset(4, 0));
          await finger.moveBy(const Offset(20, 40));
          lifts ? await finger.up() : await finger.cancel();
          await t.pump(const Duration(seconds: 1));
          expect(t.takeException(), isNull, reason: '${kind.name} $lifts');
        }
      }, variant: TargetPlatformVariant.only(platform));
    }
  }

  testWidgets(
    'a list of rows with swipe actions that turns into a loading page as it is pulled down',
    (t) async {
      var loading = false;
      late StateSetter set;
      await t.pumpWidget(
        GlassApp(
          home: StatefulBuilder(
            builder: (context, setState) {
              set = setState;
              return loading
                  ? const Center(child: GlassSpinner())
                  : GlassRefreshControl(
                      onRefresh: () async => set(() => loading = true),
                      child: ListView(
                        children: [for (var i = 0; i < 6; i++) row],
                      ),
                    );
            },
          ),
        ),
      );
      await t.pump();
      final finger = await t.startGesture(const Offset(200, 100));
      for (var i = 0; i < 44; i++) {
        await finger.moveBy(const Offset(0, 10));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(loading, isTrue);
      expect(t.takeException(), isNull);
      await finger.up();
      await t.pump(const Duration(seconds: 1));
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}
