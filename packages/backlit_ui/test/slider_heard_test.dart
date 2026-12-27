// A slider says its value in the app's own words, not only as a share of the
// whole.
import 'package:backlit_ui/backlit_ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('a slider is heard in the words an app gives', (tester) async {
    final semantics = tester.ensureSemantics();
    Future<String> heard(String Function(double value)? say) async {
      await tester.pumpWidget(
        BacklitApp(
          home: Center(
            child: SizedBox(
              width: 300,
              child: BacklitSlider(
                semanticLabel: 'Weekly target',
                semanticFormatterCallback: say,
                value: 20,
                min: 5,
                max: 45,
                onChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return find.semantics
          .byLabel('Weekly target')
          .evaluate()
          .single
          .getSemanticsData()
          .value;
    }

    expect(await heard((value) => '${value.round()} hours'), '20 hours');
    expect(await heard(null), '38%');
    semantics.dispose();
  });
}
