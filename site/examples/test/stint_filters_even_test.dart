// The fields of Filters stand in one column, or in two of which neither is half
// as high as the other: where people and labels are closed fields, Assignee
// alone stood beside a column of projects and labels, with a hole under it.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show PointerDeviceKind;

import 'package:design_system_examples/generated/studies.dart' as studies;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/src/studio/filters.dart';

final looks = (jsonDecode(File('../looks.json').readAsStringSync()) as Map).keys
    .cast<String>()
    .toList();

void main() {
  for (final look in looks) {
    testWidgets('$look: Filters has no hole', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final size in const [Size(834, 1112), Size(1024, 1000)]) {
        for (final arrangement in Arrangement.values) {
          tester.view.physicalSize = size;
          final app = await tester.runAsync(
            () => studies.openStudy(
              look,
              StintLaunch(place: Place.tasks, arrangement: arrangement),
            ),
          );
          await tester.pumpWidget(KeyedSubtree(key: UniqueKey(), child: app!));
          Future<void> rest() async {
            for (var i = 0; i < 5; i++) {
              await tester.pump(const Duration(milliseconds: 400));
            }
          }

          await rest();
          final press = await tester.startGesture(
            tester.getCenter(find.byType(FiltersKey).first),
            kind: PointerDeviceKind.mouse,
          );
          await tester.pump(const Duration(milliseconds: 80));
          await press.up();
          await rest();
          final where = '${size.width.round()} wide, ${arrangement.name}';
          expect(find.byType(FilterFields), findsOneWidget, reason: where);
          final columns = find.byKey(FilterFields.columns);
          if (columns.evaluate().isNotEmpty) {
            final [one, other] = [
              for (final column in tester.widget<Row>(columns).children)
                tester.getSize(find.byWidget(column)).height,
            ];
            expect(
              one < other ? one / other : other / one,
              greaterThan(.5),
              reason: '$where: $one and $other',
            );
          }
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 1));
        }
      }
      expect(tester.takeException(), isNull);
      debugDefaultTargetPlatformOverride = null;
    });
  }
}
