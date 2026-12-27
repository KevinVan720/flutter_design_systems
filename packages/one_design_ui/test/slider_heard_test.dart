import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';

// A screen reader heard a slider's share of the whole alone: "38 %" for 20
// hours.
void main() {
  testWidgets('a slider says its value in the words of the app', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      OneApp(
        home: Center(
          child: OneSlider(
            value: 20,
            min: 5,
            max: 45,
            divisions: 40,
            semanticLabel: 'Weekly target',
            semanticFormatterCallback: (value) => '${value.round()}h',
            onChanged: (_) {},
          ),
        ),
      ),
    );
    final node = tester.getSemantics(find.bySemanticsLabel('Weekly target'));
    expect(node.value, '20h');
    expect(node.increasedValue, '21h');
    expect(node.decreasedValue, '19h');
    semantics.dispose();
  });
}
