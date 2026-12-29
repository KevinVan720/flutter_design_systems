// What a pointer, a finger and the focus bring to a field has the shape its style
// gives it: a text field, a select and a date field.
import 'package:frosted_ui/frosted_ui.dart';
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
    testWidgets('a $name field keeps its shape in every state', (tester) async {
      final style = FrostedStyle.from(shape: shape);
      await tester.pumpWidget(
        FrostedApp(
          debugShowCheckedModeBanner: false,
          theme: FrostedThemeData.opal().copyWith(
            components: FrostedComponentThemes(textField: style),
          ),
          home: Center(
            child: SizedBox(
              width: 320,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 24,
                children: [
                  const FrostedTextField(labelText: 'Name'),
                  FrostedSelect<String>(
                    labelText: 'Room',
                    options: const [FrostedSelectOption('k', Text('Kitchen'))],
                    value: 'k',
                    onChanged: (_) {},
                  ),
                  FrostedDateField(
                    labelText: 'Finished',
                    value: null,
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
