import 'package:flutter_test/flutter_test.dart';
import 'package:keycap_ui/keycap_ui.dart';

/// Every step's name stands in the middle under its key.
void main() {
  setUpAll(keycapLoadFonts);
  const names = ['Fieldwork', 'Writing up', 'Field guide', 'Review'];
  for (final width in const [1000.0, 700.0]) {
    for (final scale in const [1.0, 2.0]) {
      for (final direction in TextDirection.values) {
        testWidgets(
          'the names stand under their keys, ${width.round()} wide, text $scale, ${direction.name}',
          (t) async {
            t.view
              ..devicePixelRatio = 1
              ..physicalSize = const Size(1200, 400);
            addTearDown(t.view.reset);
            await t.pumpWidget(
              KeycapApp(
                debugShowCheckedModeBanner: false,
                home: Builder(
                  builder: (context) => MediaQuery(
                    data: MediaQuery.of(context)
                        .copyWith(textScaler: TextScaler.linear(scale)),
                    child: Directionality(
                      textDirection: direction,
                      child: Center(
                        child: SizedBox(
                          width: width,
                          child: KeycapStepProgress(
                            currentStep: 0,
                            steps: [for (final n in names) Text(n)],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await t.pumpAndSettle();
            for (final (i, name) in names.indexed) {
              expect(
                t.getCenter(find.text(name)).dx,
                closeTo(t.getCenter(find.text('${i + 1}')).dx, 1),
                reason: name,
              );
            }
          },
        );
      }
    }
  }
}
