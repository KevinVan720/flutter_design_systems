import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

/// Chinese has no spaces to break a line at: in a narrow row it breaks between
/// its letters, none is cut, and no line begins with a mark that ends a phrase.
void main() {
  testWidgets('a long line of Chinese wraps in a narrow row', (tester) async {
    const facts = '先问你再做：往计划里加任务、提醒同事、把文件发给印刷厂';
    await tester.pumpWidget(
      const TermApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 270,
            child: TermListTile(title: Text('Pin'), subtitle: Text(facts)),
          ),
        ),
      ),
    );
    final lines = [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        if (text.data case final words? when facts.contains(words)) words,
    ];
    expect(lines.length, greaterThan(1));
    expect(lines.join(), facts);
    for (final line in lines.skip(1)) {
      expect('，。、：'.contains(line.characters.first), isFalse, reason: line);
    }
  });

  // Its letters are drawn as wide in a face of their own, and joined: a line
  // breaks between words alone.
  testWidgets('a long line of Arabic keeps its words whole', (tester) async {
    const facts = 'اسألني أولًا قبل إضافة المهام وتذكير الزملاء وإرسال الملفات';
    const face = TermFont(family: 'ProportionalStandIn', advance: 0.6);
    await tester.pumpWidget(
      TermApp(
        theme: TermThemeData.dark(font: face),
        home: const Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 270,
            child: TermListTile(title: Text('Pin'), subtitle: Text(facts)),
          ),
        ),
      ),
    );
    final lines = [
      for (final text in tester.widgetList<Text>(find.byType(Text)))
        if (text.data case final words? when facts.contains(words)) words,
    ];
    expect(lines.length, greaterThan(1));
    expect(lines.join(' '), facts);
  });
}
