// A press on a multi-select or a code field stays on it. What lay behind the
// field heard it, too, and what stands round it did not.
import 'package:comic_ui/comic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<int> pressOver(
    WidgetTester tester,
    Widget control,
    Finder what,
  ) async {
    var heard = 0;
    await tester.pumpWidget(
      ComicApp(
        home: Stack(
          children: [
            Positioned.fill(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (_) => heard++,
              ),
            ),
            Center(child: SizedBox(width: 320, child: control)),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(4, 4));
    expect(heard, 1, reason: 'beside the control it is heard');
    await tester.tap(what);
    await tester.pumpAndSettle();
    return heard - 1;
  }

  testWidgets('a multi-select', (tester) async {
    expect(
      await pressOver(
        tester,
        ComicMultiSelect<String>(
          values: const ['Ink'],
          options: const ['Ink', 'Wash'],
          onChanged: (_) {},
        ),
        find.byType(EditableText),
      ),
      0,
    );
  });

  testWidgets('a code field', (tester) async {
    expect(
      await pressOver(
        tester,
        const ComicInputOtp(labelText: 'Code', length: 4),
        find.byType(ComicInputOtp),
      ),
      0,
    );
  });

  testWidgets('what stands round it hears the press', (tester) async {
    var heard = 0;
    await tester.pumpWidget(
      ComicApp(
        home: Center(
          child: Listener(
            onPointerDown: (_) => heard++,
            child: ComicMultiSelect<String>(
              values: const [],
              options: const ['Ink', 'Wash'],
              onChanged: (_) {},
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(heard, 1);
  });
}
