// The arrow of a field that opens a list turns up while the list is open, in a select as in a combobox. With less motion
// it is there at once.
import 'package:keycap_ui/keycap_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const words = ['Draft', 'Review'];
  KeycapSelect<String> select({bool well = false}) => KeycapSelect<String>(
    items: [
      for (final word in words)
        KeycapSelectItem(value: word, label: Text(word)),
    ],
    value: 'Draft',
    onChanged: (_) {},
    well: well,
  );
  final fields = <String, Widget Function()>{
    'a select': select,
    'a select in a well': () => select(well: true),
    'a combobox': () => KeycapCombobox<String>(
      options: words,
      value: 'Draft',
      onSelected: (_) {},
    ),
  };
  for (final MapEntry(key: name, value: field) in fields.entries) {
    for (final still in [false, true]) {
      testWidgets('the arrow of $name turns up with its list'
          '${still ? ', at once with less motion' : ''}', (tester) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: const Size(800, 600),
              disableAnimations: still,
            ),
            child: KeycapApp(
              home: Align(
                alignment: Alignment.topLeft,
                child: SizedBox(width: 300, child: field()),
              ),
            ),
          ),
        );
        final arrow = find.byType(Icon).last;
        final box = tester.renderObject(arrow);
        // 1 as drawn, -1 upside down.
        double up() => box.getTransformTo(null).entry(1, 1);
        expect(up(), 1);
        await tester.tap(find.text('Draft').first);
        await tester.pump();
        await tester.pump();
        if (!still) {
          expect(up(), greaterThan(-1));
          await tester.pump(const Duration(seconds: 1));
          await tester.pump(const Duration(seconds: 1));
        }
        expect(up(), moreOrLessEquals(-1, epsilon: .01));
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 1));
      });
    }
  }
}
