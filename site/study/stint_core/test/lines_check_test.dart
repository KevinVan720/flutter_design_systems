// The check of lines finds a word that is broken or cut off, a head that is cut
// short, places in two rows and names of two sizes, and takes a key that is pressed
// in for no second row.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/lines.dart';

void main() {
  const names = ['Today', 'Tasks', 'Projects', 'Chats', 'Time'];

  Future<void> show(WidgetTester tester, Widget page) async {
    tester.view
      ..physicalSize = const Size(360, 740)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: page),
    );
  }

  Widget words(String said, {double width = 60, TextOverflow? overflow}) =>
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: width,
          child: Text(
            said,
            maxLines: overflow == null ? null : 1,
            softWrap: overflow == null,
            overflow: overflow,
          ),
        ),
      );

  testWidgets('a key that is pressed in stands in its row', (tester) async {
    await show(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: Row(
          children: [
            for (final name in names)
              Expanded(
                child: Transform.translate(
                  offset: Offset(0, name == 'Today' ? 1.5 : 0),
                  child: Text(name, style: const TextStyle(fontSize: 10)),
                ),
              ),
          ],
        ),
      ),
    );
    expect(footFaults(tester, names, 740), isEmpty);
  });

  testWidgets('places that wrap stand in two rows', (tester) async {
    await show(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: Wrap(
          children: [
            for (final name in names)
              SizedBox(
                width: 100,
                child: Text(name, style: const TextStyle(fontSize: 10)),
              ),
          ],
        ),
      ),
    );
    expect(footFaults(tester, names, 740), ['the places stand in 2 rows']);
  });

  testWidgets('a name shrunk to fit is another size, and no other row', (
    tester,
  ) async {
    await show(
      tester,
      Align(
        alignment: Alignment.bottomCenter,
        child: Row(
          children: [
            for (final name in names)
              SizedBox(
                width: 60,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(name, style: const TextStyle(fontSize: 10)),
                ),
              ),
          ],
        ),
      ),
    );
    expect(footFaults(tester, names, 740), [
      startsWith('the names of a bar have 2 sizes'),
    ]);
  });

  testWidgets('a word that is broken or cut off is found', (tester) async {
    await show(tester, words('celandine'));
    expect(
      lineFaults(tester, phone: false),
      contains(contains('ends inside "celandine"')),
    );
    await show(tester, words('Workshop series', overflow: TextOverflow.clip));
    expect(lineFaults(tester, phone: false), contains(contains('is cut off')));
    await show(tester, words('Workshop series', width: 300));
    expect(lineFaults(tester, phone: false), isEmpty);
  });

  testWidgets('a head cut short is found', (tester) async {
    await show(
      tester,
      words('Good morning, Maya', width: 80, overflow: TextOverflow.ellipsis),
    );
    expect(
      lineFaults(tester, phone: true),
      contains(contains('cut short in the head')),
    );
  });
}
