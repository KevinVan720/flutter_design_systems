// A combobox's list stands as far from its field as a select's, under it and over it.
import 'package:appliance_ui/appliance_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _words = ['Draft', 'Review', 'Final'];

Future<double> _gap(
  WidgetTester tester,
  Widget field, {
  required bool over,
}) async {
  await tester.pumpWidget(
    ApplianceApp(
      home: Align(
        alignment: over ? Alignment.bottomCenter : Alignment.topCenter,
        child: SizedBox(width: 320, child: field),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final at = tester.getRect(find.byWidget(field));
  await tester.tapAt(at.center);
  await tester.pumpAndSettle();
  // The panel: the outermost sheet round a row of the list.
  final list = tester.getRect(
    find
        .ancestor(
          of: find.text('Final'),
          matching: find.byType(ApplianceMenuPlate),
        )
        .last,
  );
  return over ? at.top - list.bottom : list.top - at.bottom;
}

void main() {
  for (final over in [false, true]) {
    testWidgets('the list keeps clear of its field, ${over ? 'over' : 'under'} '
        'it', (tester) async {
      final select = await _gap(
        tester,
        ApplianceSelect<String>(
          items: [
            for (final o in _words)
              ApplianceSelectItem(value: o, label: Text(o)),
          ],
          value: 'Draft',
          onChanged: (_) {},
        ),
        over: over,
      );
      final combobox = await _gap(
        tester,
        ApplianceCombobox<String>(
          options: _words,
          value: 'Draft',
          onSelected: (_) {},
        ),
        over: over,
      );
      expect(combobox, closeTo(select, .5));
      expect(combobox, ApplianceSpacing.tight + 2);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
  }
}
