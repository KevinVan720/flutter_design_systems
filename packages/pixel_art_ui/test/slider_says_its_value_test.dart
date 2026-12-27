import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';

// A slider over hours says hours, and the hours a step up and down would make.
void main() {
  testWidgets('a slider says its value in the words it is given', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Widget slider(String Function(double value)? say) => PixelApp(
      home: Center(
        child: SizedBox(
          width: 200,
          child: PixelSlider(
            semanticLabel: 'Weekly target',
            value: 20,
            min: 10,
            max: 30,
            divisions: 20,
            semanticFormatterCallback: say,
            onChanged: (_) {},
          ),
        ),
      ),
    );
    SemanticsData heard() => find.semantics
        .byLabel('Weekly target')
        .evaluate()
        .single
        .getSemanticsData();

    await tester.pumpWidget(slider((hours) => '${hours.round()} hours'));
    expect(heard().value, '20 hours');
    expect(heard().increasedValue, '21 hours');
    expect(heard().decreasedValue, '19 hours');

    await tester.pumpWidget(slider(null));
    expect(heard().value, '50%');
    semantics.dispose();
  });
}
