import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/studio.dart';

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a menu ends with a key in the end half of the window, '
        '${direction.name}', (tester) async {
      const first = Key('first'), last = Key('last');
      Widget sign(Key key) => SizedBox.square(key: key, dimension: 32);
      await tester.pumpWidget(
        WidgetsApp(
          color: const Color(0xFFFFFFFF),
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          home: Directionality(
            textDirection: direction,
            child: Row(children: [sign(first), const Spacer(), sign(last)]),
          ),
        ),
      );
      expect(standsAtEnd(tester.element(find.byKey(first))), isFalse);
      expect(standsAtEnd(tester.element(find.byKey(last))), isTrue);
    });
  }
}
