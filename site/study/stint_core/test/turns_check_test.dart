// The check of the way from page to page finds a page between the two, and takes a
// list that grows as its page does for no other.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/turns.dart';

void main() {
  Widget page(String name, {double height = 300}) => Align(
    key: ValueKey(name),
    alignment: Alignment.topLeft,
    child: SizedBox(
      width: 300,
      height: height,
      child: ListView.builder(
        itemExtent: 100,
        itemBuilder: (_, i) => Text('$name ${'abcdefghijklmnopqrstuvwxyz'[i]}'),
        itemCount: 26,
      ),
    ),
  );

  Future<Set<String>> between(WidgetTester tester, List<Widget> pages) async {
    Future<void> show(Widget page) => tester.pumpWidget(
      Directionality(textDirection: TextDirection.ltr, child: page),
    );
    await show(pages.first);
    final before = pageWords(tester, all: true);
    final frames = <PageWords>[];
    for (final page in pages.skip(1)) {
      await show(page);
      frames.add(pageWords(tester));
    }
    return wordsBetween(before, frames, pageWords(tester, all: true));
  }

  testWidgets('a board between two pages is found, for one frame', (
    tester,
  ) async {
    final found = await between(tester, [
      page('project'),
      page('board'),
      page('task'),
    ]);
    expect(found, containsAll(['board a', 'board b', 'board c']));
  });

  testWidgets('the page one leaves may grow', (tester) async {
    final found = await between(tester, [
      page('project', height: 200),
      page('project', height: 600),
      page('task'),
    ]);
    expect(found, isEmpty);
  });
}
