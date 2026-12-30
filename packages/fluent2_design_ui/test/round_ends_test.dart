// A scale's fullMaxRadius is the most a round end reaches: a circular button's,
// tag's and badge's, a floating button's, a day's and a finger's segments. A
// person's picture, a switch and a slider stay as they are.
import 'package:fluent2_design_ui/fluent2_design_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/round_ends.dart';

const _full = Fluent2Style(
  corners: WidgetStatePropertyAll(RawCorners.all(RawCorner.full)),
);

void _tap() {}

Widget _app(double? most, Widget home) => Fluent2App(
  key: UniqueKey(),
  platform: TargetPlatform.iOS,
  customize: (theme) => theme.copyWith(
    shapeScheme: theme.shapeScheme.copyWith(
      corners: theme.shapeScheme.corners.copyWith(fullMaxRadius: most),
    ),
  ),
  home: Align(alignment: Alignment.topLeft, child: home),
);

void main() {
  testRoundEnds(
    app: _app,
    ends: {
      'a circular button': () => const Fluent2Button(
        shape: Fluent2ButtonShape.circular,
        onPressed: _tap,
        child: Text('Save'),
      ),
      'a button with full corners': () => const Fluent2Button(
        style: _full,
        onPressed: _tap,
        child: Text('Save'),
      ),
      'a floating button': () => const Fluent2FloatingActionButton(
        icon: Icon(Fluent2Icons.add),
        semanticLabel: 'New',
        onPressed: _tap,
      ),
      'a floating button with words': () => const Fluent2FloatingActionButton(
        icon: Icon(Fluent2Icons.add),
        label: Text('New'),
        onPressed: _tap,
      ),
      'segments under a finger': () => Fluent2SegmentedButton<String>(
        segments: const [
          Fluent2ButtonSegment('Week', 'Week'),
          Fluent2ButtonSegment('Month', 'Month'),
        ],
        semanticLabel: 'Period',
        value: 'Week',
        onChanged: (_) {},
      ),
      'a circular tag': () =>
          const Fluent2Tag(Text('Draft'), shape: Fluent2TagShape.circular),
      'a badge': () => const Fluent2Badge(3, semanticLabel: '3 unread'),
    },
    always: {
      'a switch': () => Fluent2Switch(
        value: true,
        semanticLabel: 'Reminders',
        onChanged: (_) {},
      ),
      'a slider': () =>
          Fluent2Slider(value: .5, semanticLabel: 'Volume', onChanged: (_) {}),
      "a person's picture": () => const Fluent2Avatar(name: 'Ana Ruiz'),
    },
  );

  testWidgets("a calendar's day goes along with the round ends", (
    tester,
  ) async {
    for (final (most, corner) in [(null, null), (6.0, 6.0), (0.0, 0.0)]) {
      await tester.pumpWidget(
        _app(
          most,
          Fluent2Calendar(
            firstDate: DateTime(2026, 11),
            lastDate: DateTime(2026, 11, 30),
            today: DateTime(2026, 11, 12),
            value: DateTime(2026, 11, 20),
            onChanged: (_) {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      final day = tester.widget<Container>(
        find
            .ancestor(of: find.text('20'), matching: find.byType(Container))
            .first,
      );
      expect(
        (day.decoration! as BoxDecoration).borderRadius,
        corner == null ? isNull : BorderRadius.circular(corner),
      );
    }
  });
}
