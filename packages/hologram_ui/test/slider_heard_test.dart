// A slider says its value in the app's own words, not only as a share of the
// whole.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

void main() {
  testWidgets('a slider is heard in the words an app gives', (tester) async {
    final semantics = tester.ensureSemantics();
    Future<String> heard(String Function(double value)? say) async {
      await tester.pumpWidget(
        HologramApp(
          home: Center(
            child: SizedBox(
              width: 300,
              child: HologramSlider(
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
