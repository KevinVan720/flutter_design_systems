// A hover card with a controller opens by a press on its child, and a press
// elsewhere shuts it.
import 'dart:ui' show PointerDeviceKind;

import 'package:terminal_ui/terminal_ui.dart';
import 'package:flutter_test/flutter_test.dart';

const _style = TextStyle(fontSize: 16, height: 1.5);

Widget _app(Widget child, {double scale = 1}) => TermApp(
  home: Builder(
    builder: (context) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(scale)),
      child: Align(alignment: Alignment.topLeft, child: child),
    ),
  ),
);

Widget _sentence(Widget mark) => SizedBox(
  width: 600,
  child: Text.rich(
    TextSpan(
      children: [
        const TextSpan(text: 'A photo that is 4,800 pixels wide'),
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: mark,
        ),
        const TextSpan(text: ', and a phone shows it at 390.'),
      ],
    ),
    key: const ValueKey('sentence'),
    style: _style,
  ),
);

class _Marked extends StatefulWidget {
  const _Marked();

  @override
  State<_Marked> createState() => _MarkedState();
}

class _MarkedState extends State<_Marked> {
  final card = MenuController();

  @override
  Widget build(BuildContext context) => _sentence(
    TermHoverCard(
      controller: card,
      builder: (context) => const Text('Change 4182'),
      child: TermLink(label: const Text('[3]'), onPressed: card.open),
    ),
  );
}

void main() {
  setUpAll(termLoadFonts);

  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('a ${kind.name} press on the mark opens its card, one outside '
        'closes it', (tester) async {
      await tester.pumpWidget(_app(const _Marked()));
      await tester.pumpAndSettle();
      expect(find.text('Change 4182'), findsNothing);
      await tester.tap(find.byType(TermLink), kind: kind);
      await tester.pumpAndSettle();
      expect(find.text('Change 4182'), findsOneWidget);
      await tester.tapAt(const Offset(400, 560), kind: kind);
      await tester.pumpAndSettle();
      expect(find.text('Change 4182'), findsNothing);
    });
  }
}
