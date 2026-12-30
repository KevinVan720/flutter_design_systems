import 'package:flutter_test/flutter_test.dart';
import 'package:appliance_ui/appliance_parts.dart';

/// In a form, what every field holds begins on one line.
void main() {
  for (final direction in TextDirection.values) {
    testWidgets('one line, ${direction.name}', (tester) async {
      final name = TextEditingController(text: 'Studio map');
      addTearDown(name.dispose);
      await tester.pumpWidget(
        ApplianceApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: direction,
            child: Center(
              child: SizedBox(
                width: 320,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ApplianceTextField(semanticLabel: 'Name', controller: name),
                    ApplianceSelect<int>(
                      semanticLabel: 'Stage',
                      value: 1,
                      onChanged: (_) {},
                      items: const [
                        ApplianceSelectItem(value: 1, label: Text('In work')),
                      ],
                    ),
                    ApplianceDatePicker(
                      semanticLabel: 'Due',
                      value: DateTime(2026, 11, 20),
                      firstDate: DateTime(2026),
                      lastDate: DateTime(2027),
                      onChanged: (_) {},
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      double start(Finder words) {
        final box = tester.getRect(words);
        return direction == TextDirection.ltr ? box.left : box.right;
      }

      // The words themselves: right to left the editor is wider than they are, by
      // the caret's room.
      final typed = tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable;
      final words = typed
          .getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: name.text.length),
          )
          .map((box) => box.toRect())
          .reduce((a, b) => a.expandToInclude(b));
      final line = typed
          .localToGlobal(
            direction == TextDirection.ltr ? words.topLeft : words.topRight,
          )
          .dx;
      expect(start(find.text('In work')), closeTo(line, .6));
      expect(start(find.textContaining('2026').first), closeTo(line, .6));
    });
  }
}
