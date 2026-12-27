// A row's handle in a hand-ordered list is its dots alone until the pointer, a
// finger or the focus comes to it.
import 'package:flutter_test/flutter_test.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui/src/material/moulding.dart';

void main() {
  setUpAll(polariscopeLoadFonts);

  testWidgets('a handle is clear at rest', (tester) async {
    await tester.pumpWidget(
      PolariscopeApp(
        home: Center(
          child: SizedBox(
            width: 360,
            child: PolariscopeReorderableList<String>(
              items: const ['Fieldwork', 'Review'],
              onReorder: (_, _) {},
              labelOf: (item) => item,
            ),
          ),
        ),
      ),
    );
    final handles = tester
        .widgetList<Moulding>(find.byType(Moulding))
        .where((part) => part.kind == PolariscopeReorderableList);
    expect(handles, hasLength(2));
    for (final handle in handles) {
      expect(handle.mould.clear, isTrue);
    }
  });
}
