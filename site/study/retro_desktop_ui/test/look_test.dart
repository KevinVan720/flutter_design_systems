import 'dart:ui' show PointerDeviceKind;

import 'package:flutter_test/flutter_test.dart';
import 'package:retro_desktop_ui/retro_desktop_ui.dart';
import 'package:stint_core/stint_core.dart';
import 'package:stint_retro_desktop/design/theme.dart';
import 'package:stint_retro_desktop/stint_retro_desktop.dart';

import '../../stint_core/test/support/ends.dart';
import '../../stint_core/test/support/screen.dart';

// What is Retro Desktop's own: a page and a talk stand on the desk at once, each
// in a window that is pulled by its title, and the styles the look can wear.
void main() {
  const w = StintWords();
  final studio = StudioTester(
    (launch, repository) =>
        StintRetroDesktop(launch: launch, repository: repository),
    loadFonts: retroDesktopLoadFonts,
  );

  checkFacesAtEnds(studio);

  for (final style in siteStyles.keys) {
    testWidgets('every page fits in $style', (tester) async {
      for (final width in [402.0, 834.0, 1440.0]) {
        for (final page in [
          'today',
          'tasks',
          'tasks&layout=list',
          'detail',
          'time',
          'report',
          'projects',
          'team',
          'project&id=guide',
          'chats',
          'chat&id=tally',
          'chat&id=new',
          'settings',
        ]) {
          await studio.open(tester, 'page=$page&preset=$style', width: width);
          fits(tester, '$page in $style at ${width.round()}');
        }
      }
    });
  }

  Finder window(String title) => find.byWidgetPredicate(
    (widget) =>
        widget is RetroDesktopWindow &&
        widget.title is Text &&
        (widget.title as Text).data == title,
  );
  bool front(WidgetTester tester, String title) =>
      RetroDesktopWindowScope.maybeOf(tester.element(window(title).first))!
          .active;

  testWidgets('a talk opens over the page, which stays on the desk', (
    tester,
  ) async {
    await studio.open(tester, 'page=tasks', width: 1440);
    await press(tester, 'Noor Haddad');
    expect(front(tester, 'Noor Haddad'), isTrue);
    expect(front(tester, w.tasks), isFalse);
    // Only the window in front is heard and gone through with Tab.
    expect(control(w.newTask), findsNothing);

    // A press on the page brings it to the front, and the talk stays open.
    await tester.tapAt(
      tester.getTopLeft(window(w.tasks).first) + const Offset(60, 300),
    );
    await settle(tester);
    expect(front(tester, w.tasks), isTrue);
    expect(front(tester, 'Noor Haddad'), isFalse);
    expect(control(w.newTask), findsOne);

    // Closed, it is gone, and the page is in front.
    await press(tester, 'Noor Haddad');
    await press(tester, 'Close');
    expect(window('Noor Haddad'), findsNothing);
    expect(front(tester, w.tasks), isTrue);
  });

  testWidgets('a title takes a second line as its words come to it', (
    tester,
  ) async {
    await studio.open(tester, 'page=detail', width: 360);
    final field = find.byType(RetroDesktopTextField).first;
    final one = tester.getSize(field).height;
    await tester.showKeyboard(
      find.descendant(of: field, matching: find.byType(EditableText)),
    );
    tester.testTextInput.enterText(
      'Proof the studio map and the walking route with Sam',
    );
    await tester.pump();
    expect(tester.getSize(field).height, greaterThan(one + 12));
    // The keyboard stays with it.
    expect(tester.testTextInput.hasAnyClients, isTrue);
    expect(
      tester
          .state<EditableTextState>(
            find.descendant(of: field, matching: find.byType(EditableText)),
          )
          .widget
          .focusNode
          .hasFocus,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a talk opens beside the page on a wide desk', (tester) async {
    await studio.open(tester, 'page=tasks', width: 2560, height: 1300);
    await press(tester, 'Noor Haddad');
    final page = tester.getRect(window(w.tasks).first);
    final talk = tester.getRect(window('Noor Haddad').first);
    expect(talk.left - page.right, 12);
    expect(talk.top, page.top);
  });

  for (final language in ['en', 'ar']) {
    testWidgets('a window goes where its title is pulled, $language', (
      tester,
    ) async {
      await studio.open(
        tester,
        'page=chat&id=quill&lang=$language',
        width: 1440,
      );
      Rect at() => tester.getRect(window('Quill').first);
      final was = at();
      Future<void> pull(Offset from, Offset by) async {
        final mouse = await tester.startGesture(
          from,
          kind: PointerDeviceKind.mouse,
        );
        for (var step = 0; step < 10; step++) {
          await mouse.moveBy(by / 10);
          await tester.pump(const Duration(milliseconds: 16));
        }
        await mouse.up();
        await settle(tester);
      }

      final title = Offset(was.center.dx + 90, was.top + 12);
      await pull(title, const Offset(-200, -60));
      expect(at().size, was.size);
      expect(at().left, closeTo(was.left - 200, 24));
      expect(at().top, closeTo(was.top - 60, 24));
      // It can't be lost: its title stays in reach.
      await pull(
        Offset(at().center.dx + 90, at().top + 12),
        const Offset(0, -900),
      );
      expect(at().top, greaterThanOrEqualTo(40));
      expect(tester.takeException(), isNull);
    });
  }
}
