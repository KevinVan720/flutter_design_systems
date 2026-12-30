// The arrow of a select and a combobox points up while its list is open, as
// IBM's own dropdown and combo box turn theirs.
import 'package:carbon_ui/carbon_ui.dart';
import 'package:flutter_test/flutter_test.dart';

double _turns(WidgetTester tester, Finder field) => tester
    .widget<AnimatedRotation>(
      find.descendant(of: field, matching: find.byType(AnimatedRotation)),
    )
    .turns;

Widget _app(Widget field) => CarbonApp(
  debugShowCheckedModeBanner: false,
  home: Center(child: SizedBox(width: 320, child: field)),
);

void main() {
  testWidgets('a select', (tester) async {
    await tester.pumpWidget(
      _app(
        CarbonSelect<String>(
          labelText: 'Room',
          value: 'Hall',
          items: const [
            CarbonSelectItem(value: 'Hall', label: 'Hall'),
            CarbonSelectItem(value: 'Attic', label: 'Attic'),
          ],
          onChanged: (_) {},
        ),
      ),
    );
    final field = find.byType(CarbonSelect<String>);
    expect(_turns(tester, field), 0);
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(_turns(tester, field), .5);
    await tester.tap(find.text('Attic'));
    await tester.pumpAndSettle();
    expect(_turns(tester, field), 0);
  });

  testWidgets('a combobox', (tester) async {
    await tester.pumpWidget(
      _app(
        CarbonCombobox<String>(
          labelText: 'Room',
          options: const ['Hall', 'Attic'],
          onSelected: (_) {},
        ),
      ),
    );
    final field = find.byType(CarbonCombobox<String>);
    expect(_turns(tester, field), 0);
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(_turns(tester, field), .5);
  });
}
