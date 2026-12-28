import 'package:flutter_test/flutter_test.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_core/studio.dart';

import 'screen.dart';
import 'words_on.dart';

// A figure on the page goes on by itself.
String _said(String words) => words.replaceAll(RegExp(r'\d'), '#');

Set<String> _words(WidgetTester tester, {bool all = false}) => {
  for (final said in wordsOn(tester, all: all).keys) _said(said),
};

/// From one page to the next there is no third: a task, a chat or a project opened
/// from any page, closed again, and a place chosen while one is open. In every
/// frame only the page one leaves and the page one goes to are drawn, and one of
/// them always is. On a computer, a tablet and a phone, with the board and with the
/// list.
///
/// [unless] holds what a look does otherwise on purpose: a piece of the line that
/// says it, and the reason.
void checkTurns(StudioTester studio, {Map<String, String> unless = const {}}) {
  for (final (width, height) in [
    (1440.0, 1000.0),
    (834.0, 1194.0),
    (402.0, 874.0),
  ]) {
    for (final layout in Arrangement.values) {
      if (width < 600 && layout == Arrangement.list) continue;
      testWidgets('between two pages there is no third at '
          '${width.round()}, ${layout.name}', (tester) async {
        final faults = <String>{};
        await mouseOn(tester, width);
        StudioHost host() => tester
            .widget<StudioScope>(find.byType(StudioScope).first)
            .host
            .currentState!;
        Task task(int i) => host().c.openTasks
            .where((task) => task.project == 'guide')
            .elementAt(i);

        Future<void> go(String way, void Function() press) async {
          final before = _words(tester, all: true);
          press();
          final frames = <Set<String>>[];
          for (var frame = 0; frame < 45; frame++) {
            await tester.pump(const Duration(milliseconds: 16));
            frames.add(_words(tester));
          }
          await settle(tester);
          final after = _words(tester, all: true);
          final between = {
            for (final frame in frames)
              ...frame.difference(before).difference(after),
          };
          void found(String fault) {
            final whole = '$way: $fault';
            if (!unless.keys.any(whole.contains)) faults.add(whole);
          }

          if (between.isNotEmpty) {
            found(between.take(4).map((said) => '"$said"').join(', '));
          }
          if (frames.any((frame) => frame.isEmpty)) {
            found('a page with nothing');
          }
        }

        void shows(String way, Place place, {bool opened = false}) {
          final now = host();
          if (now.c.place != place || now.opened != opened) {
            faults.add(
              '$way leads to ${now.c.place.name}, '
              '${now.opened ? 'something' : 'nothing'} open',
            );
          }
        }

        Future<void> start(String page) => studio.open(
          tester,
          'page=$page&layout=${layout.name}',
          width: width,
          height: height,
        );

        for (final (name, page) in [
          ('Today', 'today'),
          ('a chat', 'chat&id=quill'),
          ('the time', 'time'),
        ]) {
          await start(page);
          await go('$name to a task', () => host().open(task(0)));
          await go('a task to another', () => host().open(task(1)));
          await go('$name to a task and out', () => host().leaveTask());
        }
        for (final (name, leave, place, opened)
            in <(String, void Function(), Place, bool)>[
              ('back', () => host().leaveTask(), Place.projects, true),
              ('Today', () => host().go(Place.today), Place.today, false),
              ('Tasks', () => host().go(Place.tasks), Place.tasks, false),
              (
                'Projects',
                () => host().go(Place.projects),
                Place.projects,
                false,
              ),
              ('a chat', () => host().openTalk('quill'), Place.chats, true),
              (
                'a project',
                () => host().openRoom('studio'),
                Place.projects,
                true,
              ),
            ]) {
          await start('project&id=guide');
          host().roomViews['guide'] = RoomView.tasks;
          await go(
            'a project to a task',
            () => host().open(task(0), from: 'guide'),
          );
          await go('a task of a project to $name', leave);
          shows('A task of a project to $name', place, opened: opened);
        }
        await start('today');
        await go('Today to a chat', () => host().openTalk('quill'));
        await go('a chat to another', () => host().openTalk('noor'));
        await go('a chat to a project', () => host().openRoom('guide'));
        await go('a project to another', () => host().openRoom('studio'));
        await go('a project to a chat', () => host().openTalk('quill'));
        await go('a chat to Tasks', () => host().go(Place.tasks));
        await go('Tasks to a project', () => host().openRoom('guide'));
        await go('a project to Chats', () => host().go(Place.chats));
        await go('Chats to an agent', () => host().showAgent('pin'));
        await go('an agent to Today', () => host().go(Place.today));
        expect(faults, isEmpty, reason: faults.join('\n'));
      }, variant: deviceAt(width));
    }
  }
}
