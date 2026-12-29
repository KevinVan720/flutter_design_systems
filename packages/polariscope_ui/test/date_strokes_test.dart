// The strokes of a date stand in the middle between its parts: "11 / 20 / 2026",
// on a phone, where a part has more room round it than its figures take, and on
// a computer.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';

void main() {
  setUpAll(polariscopeLoadFonts);

  testWidgets(
    'a date has its strokes in the middle',
    (tester) async {
      await tester.pumpWidget(
        PolariscopeApp(
          home: Center(
            child: SizedBox(
              width: 340,
              child: PolariscopeDateField(
                value: DateTime(2026, 11, 20),
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final strokes = find.text('/');
      expect(strokes, findsNWidgets(2));
      final gaps = <double>[
        for (final (i, (before, after)) in [
          ('11', '20'),
          ('20', '2026'),
        ].indexed) ...[
          tester.getRect(strokes.at(i)).left -
              tester.getRect(find.text(before)).right,
          tester.getRect(find.text(after)).left -
              tester.getRect(strokes.at(i)).right,
        ],
      ];
      for (final gap in gaps) {
        expect(gap, closeTo(gaps.first, 1), reason: '$gaps');
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );
}
