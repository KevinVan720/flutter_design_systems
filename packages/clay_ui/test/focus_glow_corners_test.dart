// The glow round what has the focus has the corners of a style's own shape, as far
// out as it reaches, and square ones round a square part.
import 'package:clay_ui/clay_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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
    testWidgets('the glow round a $name part has its corners', (tester) async {
      final style = ClayStyle.from(shape: shape);
      await tester.pumpWidget(
        ClayApp(
          debugShowCheckedModeBanner: false,
          theme: ClayThemeData.light().copyWith(
            buttonStyle: style,
            textFieldStyle: style,
            selectStyle: style,
          ),
          home: Center(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  ClayButton(onPressed: () {}, child: const Text('Save')),
                  const ClayTextField(labelText: 'Name'),
                  ClaySelect<int>(
                    labelText: 'Days',
                    items: const [ClaySelectItem(value: 1, label: Text('One'))],
                    value: 1,
                    onChanged: (_) {},
                  ),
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
