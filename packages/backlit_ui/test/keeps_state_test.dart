// What a piece holds goes on as its lamp does: it is built once, and a field in
// it keeps its words and the keyboard.
import 'package:flutter_test/flutter_test.dart';
import 'package:backlit_ui/backlit_ui.dart';

import 'support.dart';

class _Counts extends StatefulWidget {
  const _Counts({required this.onBegin});

  final VoidCallback onBegin;

  @override
  State<_Counts> createState() => _CountsState();
}

class _CountsState extends State<_Counts> {
  @override
  void initState() {
    super.initState();
    widget.onBegin();
  }

  @override
  Widget build(BuildContext context) =>
      const BacklitTextField(semanticLabel: 'Task');
}

void main() {
  loadTheLight();

  final pieces = <String, Widget Function(Widget child, {bool on})>{
    'a card': (child, {on = false}) => BacklitCard(running: on, child: child),
    'a card to press': (child, {on = false}) =>
        BacklitCard(running: on, onTap: () {}, child: child),
    'a panel': (child, {on = false}) => BacklitSurface(
      isWall: true,
      busy: on,
      face: BacklitFace(
        fill: const Color(0xFF28262A),
        radius: 26,
        lamp: on ? const BacklitLamp(power: 0.4) : null,
      ),
      child: child,
    ),
    'a row': (child, {on = false}) =>
        BacklitListTile(selected: on, title: child),
  };

  for (final MapEntry(key: name, value: piece) in pieces.entries) {
    for (final still in [false, true]) {
      final how = still ? ' under Reduce Motion' : '';

      Future<void> page(WidgetTester tester, Widget child) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            FakeAccessibilityFeatures(disableAnimations: still);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        return tester.pumpWidget(
          BacklitApp(
            theme: BacklitThemeData.dark(),
            home: SingleChildScrollView(child: child),
          ),
        );
      }

      Future<void> typeIn(WidgetTester tester) async {
        await tester.enterText(find.byType(EditableText), 'Map');
        await tester.pump();
      }

      void expectKept(WidgetTester tester, int begun) {
        expect(begun, 1);
        final field = tester.widget<EditableText>(find.byType(EditableText));
        expect(field.controller.text, 'Map');
        expect(field.focusNode.hasFocus, isTrue);
      }

      testWidgets('$name keeps what it holds as its lamp goes on$how', (
        tester,
      ) async {
        var begun = 0;
        Widget held(bool on) => piece(_Counts(onBegin: () => begun++), on: on);
        await page(tester, held(false));
        await typeIn(tester);
        await page(tester, held(true));
        await tester.pump(const Duration(milliseconds: 900));
        expectKept(tester, begun);
      });
    }
  }
}
