// The lamps of a donut in a dark panel glow by one picture kept with it, so
// that a page scrolled with one blurs nothing anew.
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_ui/studio_ui.dart';

void main() {
  testWidgets("a donut's sixty lamps glow by one picture", (tester) async {
    final kept = _pictures();
    await tester.pumpWidget(
      const StudioApp(
        brightness: Brightness.dark,
        home: Center(
          child: SizedBox(
            width: 360,
            child: StudioPieChart(
              semanticLabel: 'Hours by project',
              slices: [StudioSlice('Mixing', 6), StudioSlice('Recording', 3)],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final before = kept.length;
    var arcs = 0, blurred = 0, pictures = 0;
    expect(
      find.byType(StudioPieChart),
      paints..everything((method, arguments) {
        if (method == #drawArc) {
          arcs++;
          if ((arguments.last as Paint).maskFilter != null) blurred++;
        }
        if (method == #drawImageRect) pictures++;
        return true;
      }),
    );
    expect((arcs, blurred, pictures), (60, 0, 60));
    expect(kept, hasLength(before), reason: 'painted again, nothing is made');
    await tester.pumpWidget(const SizedBox());
    expect(kept, isEmpty, reason: 'it goes with the donut');
  });
}

/// The pictures there are, from now on.
Set<ui.Image> _pictures() {
  final there = <ui.Image>{};
  void hear(ObjectEvent event) {
    if (event.object case final ui.Image image) {
      event is ObjectCreated ? there.add(image) : there.remove(image);
    }
  }

  FlutterMemoryAllocations.instance.addListener(hear);
  addTearDown(() => FlutterMemoryAllocations.instance.removeListener(hear));
  return there;
}
