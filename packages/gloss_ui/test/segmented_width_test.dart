// A segmented control's slots are as wide as the words it shows, not as those a
// screen reader hears.
// ignore_for_file: avoid_relative_lib_imports
import 'package:flutter_test/flutter_test.dart';
import 'package:gloss_ui/gloss_ui.dart';

import '../example/lib/kit_gallery/kit.dart';

void main() {
  setUpAll(glossLoadFonts);

  testWidgets('what is heard takes no room', (tester) async {
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    Future<double> wide(String? heard) async {
      await tester.pumpWidget(
        kitApp(
          brightness: Brightness.light,
          home: Center(
            child: GlossSegmentedButton<int>(
              segments: [
                const GlossSegment(value: 0, label: Text('Talk')),
                GlossSegment(
                  value: 1,
                  label: const Text('Tasks 2'),
                  semanticLabel: heard,
                ),
              ],
              selected: 0,
              onChanged: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return tester.getSize(find.byType(GlossSegmentedButton<int>)).width;
    }

    final plain = await wide(null);
    expect(await wide('Tasks, 2 of them wait for you'), plain);
  });
}
