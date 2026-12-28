// A segmented button is as wide whichever segment is chosen: the chosen one's name
// is bold, and what stands beside the control would move with it.
import 'package:flutter_test/flutter_test.dart';
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

import 'gallery_support.dart';

void main() {
  setUpAll(loadFluent2TestFonts);

  testWidgets('a segmented button keeps its width as another is chosen', (
    tester,
  ) async {
    var value = 0;
    await tester.pumpWidget(
      Fluent2App(
        debugShowCheckedModeBanner: false,
        home: StatefulBuilder(
          builder: (context, setState) => Row(
            children: [
              Fluent2SegmentedButton<int>(
                semanticLabel: 'View',
                segments: const [
                  Fluent2ButtonSegment(0, 'Board'),
                  Fluent2ButtonSegment(1, 'Timeline'),
                  Fluent2ButtonSegment(2, 'Li', labelWidget: Text('List')),
                ],
                value: value,
                onChanged: (chosen) => setState(() => value = chosen),
              ),
            ],
          ),
        ),
      ),
    );
    final control = find.byType(Fluent2SegmentedButton<int>);
    final width = tester.getSize(control).width;
    for (final name in ['Timeline', 'List', 'Board']) {
      await tester.tap(find.text(name));
      for (var frame = 0; frame < 20; frame++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(tester.getSize(control).width, width, reason: name);
      }
    }
  });
}
