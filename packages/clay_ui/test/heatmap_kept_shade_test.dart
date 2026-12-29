// A heatmap's cells take their light and shade from pictures kept with it, so
// that a page scrolled with one blurs nothing anew.
import 'dart:ui' as ui;

import 'package:clay_ui/clay_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    testWidgets("a heatmap's cells blur nothing anew (${brightness.name})", (
      tester,
    ) async {
      final kept = _pictures();
      await tester.pumpWidget(
        ClayApp(
          brightness: brightness,
          home: const Center(
            child: SizedBox(
              width: 360,
              child: ClayHeatmap(
                semanticLabel: 'Glasses by hour',
                rowLabels: ['Mon', 'Tue'],
                columnLabels: ['8 AM', '12 PM', '4 PM'],
                values: [
                  [1, 3, 2],
                  [0, 4, null],
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final drawn = <Symbol, int>{};
      expect(
        find.byType(ClayHeatmap),
        paints..everything((method, arguments) {
          final paint = arguments.whereType<Paint>().firstOrNull;
          if (paint?.maskFilter != null) {
            drawn[#blurred] = (drawn[#blurred] ?? 0) + 1;
          }
          drawn[method] = (drawn[method] ?? 0) + 1;
          return true;
        }),
      );
      expect(drawn[#blurred], isNull);
      // A light and a shade in each of six cells and five steps of the legend.
      expect(drawn[#drawImageRect], 22);
      // Of three kinds: a cell, one with no value, a step.
      expect(kept, hasLength(6));
      await tester.pumpWidget(const SizedBox());
      expect(kept, isEmpty, reason: 'they go with the heatmap');
    });
  }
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
