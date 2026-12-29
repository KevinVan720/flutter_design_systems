// The light round a part with the focus has the part's corners, as far out as the
// light reaches: a style's own shape's too, and square ones round a square part.
import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  for (final (name, shape) in const [
    ('square', RoundedRectangleBorder()),
    (
      'rounded',
      RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    (
      'cut',
      BeveledRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
    ),
  ]) {
    testWidgets('the light round a $name part has its corners', (tester) async {
      final style = KeycapStyle.from(shape: shape);
      await tester.pumpWidget(
        KeycapApp(
          debugShowCheckedModeBanner: false,
          theme: KeycapThemeData.light().copyWith(
            buttonStyle: style,
            textFieldStyle: style,
          ),
          home: Center(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  KeycapButton(onPressed: () {}, child: const Text('Save')),
                  const KeycapTextField(labelText: 'Name'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        await tester.runDesignCheck(const DesignEdgeShapeCheck()),
        hasNoDesignProblems,
      );
    });
  }
}
