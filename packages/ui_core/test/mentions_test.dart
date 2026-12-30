// Mentions and commands in a text field: the list at the sign, what is chosen
// as one piece, and the pieces through every kind of edit.
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';
import 'flutter_test_config.dart' show longWalkLeakTesting;

const _people = [
  RawMentionOption('@Ada Lovelace', title: 'Ada Lovelace', value: 1),
  RawMentionOption('@Alan Turing', title: 'Alan Turing', value: 2),
  RawMentionOption('@Grace Hopper', title: 'Grace Hopper', value: 3),
];

void main() {
  late RawMentionsController text;
  late FocusNode focus;
  setUp(() {
    text = RawMentionsController();
    focus = FocusNode();
    addTearDown(() {
      text.dispose();
      focus.dispose();
    });
  });

  Widget page({
    List<RawMentionTrigger> triggers = const [
      RawMentionTrigger('@', label: 'People', options: _people),
    ],
    TextEditingController? controller,
    Alignment alignment = Alignment.topLeft,
    bool states = false,
    int? maxLines,
    ValueChanged<String>? onChanged,
    TextDirection direction = TextDirection.ltr,
    String? suggestion,
    VoidCallback? onEnter,
    EdgeInsetsGeometry optionsPadding = EdgeInsets.zero,
    bool readOnly = false,
    ValueListenable<double>? above,
  }) => harness(
    textDirection: direction,
    Align(
      alignment: alignment,
      child: SizedBox(
        width: 300,
        child: CallbackShortcuts(
          bindings: {const SingleActivator(LogicalKeyboardKey.enter): ?onEnter},
          child: RawMentions(
            triggers: triggers,
            optionsPadding: optionsPadding,
            optionBuilder: (context, option, states) => SizedBox(
              height: 30,
              child: Text(
                states.contains(WidgetState.focused)
                    ? '> ${option.title}'
                    : option.title,
              ),
            ),
            headerBuilder: (context, label) => Text('[$label]'),
            surfaceBuilder: (context, list) =>
                SizedBox(key: const ValueKey('list'), width: 200, child: list),
            loadingBuilder: states ? (context) => const Text('Loading') : null,
            errorBuilder: states
                ? (context, error) =>
                      Text(error.focused ? '> Try again' : 'Try again')
                : null,
            pieceStyle: (mention) =>
                const TextStyle(color: Color(0xFF0000FF), fontSize: 14),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (above != null)
                  ValueListenableBuilder(
                    valueListenable: above,
                    builder: (context, height, _) => SizedBox(height: height),
                  ),
                RawTextField(
                  controller: controller ?? text,
                  focusNode: focus,
                  maxLines: maxLines,
                  readOnly: readOnly,
                  onChanged: onChanged,
                  suggestion: suggestion,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  final field = find.byType(EditableText);
  final list = find.byKey(const ValueKey('list'));

  Future<void> type(WidgetTester tester, String value) async {
    await tester.showKeyboard(field);
    tester.testTextInput.enterText(value);
    await tester.pump();
    await tester.pump();
  }

  Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
    await tester.sendKeyEvent(key);
    await tester.pump();
    await tester.pump();
  }

  Rect signAt(WidgetTester tester, int offset) {
    final editable = tester.state<EditableTextState>(field).renderEditable;
    final box = editable
        .getBoxesForSelection(
          TextSelection(baseOffset: offset, extentOffset: offset + 1),
        )
        .first
        .toRect();
    return box.shift(editable.localToGlobal(Offset.zero));
  }

  group('the list', () {
    testWidgets('opens at the sign, narrows as one types, and closes when '
        'nothing matches', (tester) async {
      await tester.pumpWidget(page());
      await type(tester, 'Ask @');
      expect(find.text('[People]'), findsOneWidget);
      expect(find.text('> Ada Lovelace'), findsOneWidget);
      expect(find.text('Grace Hopper'), findsOneWidget);
      final sign = signAt(tester, 4);
      expect(tester.getTopLeft(list).dx, closeTo(sign.left, 1));
      expect(tester.getTopLeft(list).dy, closeTo(sign.bottom + 6, 1));
      // The start of any word, in any case.
      await type(tester, 'Ask @ho');
      expect(find.text('> Grace Hopper'), findsOneWidget);
      expect(find.text('Ada Lovelace'), findsNothing);
      await type(tester, 'Ask @hox');
      expect(list, findsNothing);
      await type(tester, 'Ask @h');
      expect(list, findsOneWidget);
      await type(tester, 'Ask @h ');
      expect(list, findsNothing);
    });

    testWidgets('has room round its lines, inside what scrolls', (
      tester,
    ) async {
      await tester.pumpWidget(
        page(
          optionsPadding: const EdgeInsetsDirectional.fromSTEB(6, 4, 2, 4),
          direction: TextDirection.rtl,
        ),
      );
      await type(tester, '@');
      final scrolls = tester.getRect(find.byType(ListView));
      final first = tester.getRect(
        find
            .ancestor(
              of: find.text('> Ada Lovelace'),
              matching: find.byType(SizedBox),
            )
            .first,
      );
      expect(first.topRight, scrolls.topRight + const Offset(-6, 4));
      expect(first.left, scrolls.left + 2);
      expect(scrolls.height, 3 * 30 + 8);
    });

    testWidgets('stands above the line where there is no room below', (
      tester,
    ) async {
      await tester.pumpWidget(page(alignment: Alignment.bottomLeft));
      await type(tester, 'Ask @');
      expect(
        tester.getBottomLeft(list).dy,
        closeTo(signAt(tester, 4).top - 6, 1),
      );
    });

    testWidgets('stands above an on-screen keyboard', (tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 1200);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(page(alignment: Alignment.center));
      await type(tester, 'Ask @');
      expect(tester.getBottomLeft(list).dy, lessThan(200));
    });

    testWidgets('starts from the right in a right-to-left text', (
      tester,
    ) async {
      await tester.pumpWidget(page(direction: TextDirection.rtl));
      await type(tester, 'שלום @');
      expect(tester.getTopRight(list).dx, closeTo(signAt(tester, 5).right, 1));
    });

    for (final (before, opens) in [
      ('', true),
      ('(', true),
      ('one\n', true),
      ('me', false),
      ('me.', false),
      ('4', false),
      ('田中', true),
    ]) {
      testWidgets('a sign after "${before.replaceAll('\n', '⏎')}" '
          '${opens ? 'opens it' : 'is a sign'}', (tester) async {
        await tester.pumpWidget(page());
        await type(tester, '$before@a');
        expect(list, opens ? findsOneWidget : findsNothing);
      });
    }

    testWidgets('the full-width sign of a Japanese keyboard opens it', (
      tester,
    ) async {
      await tester.pumpWidget(page());
      await type(tester, '＠al');
      expect(find.text('> Alan Turing'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);
      expect(text.text, '@Alan Turing ');
    });

    testWidgets('narrows while an input method composes, whose keys it '
        'leaves alone on a computer', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      await tester.pumpWidget(
        page(
          triggers: const [
            RawMentionTrigger(
              '@',
              options: [
                RawMentionOption('@田中', value: 1),
                RawMentionOption('@たなか', title: 'たなか', value: 2),
              ],
            ),
          ],
        ),
      );
      await tester.showKeyboard(field);
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '@たな',
          selection: TextSelection.collapsed(offset: 3),
          composing: TextRange(start: 1, end: 3),
        ),
      );
      await tester.pump();
      await tester.pump();
      expect(find.text('> たなか'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);
      expect(text.mentions, isEmpty);
      // Composed: now it is the list's.
      tester.testTextInput.updateEditingValue(
        const TextEditingValue(
          text: '@たな',
          selection: TextSelection.collapsed(offset: 3),
        ),
      );
      await tester.pump();
      await press(tester, LogicalKeyboardKey.enter);
      expect(text.mentions.single.value, 2);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('the arrows go round, Enter and Tab choose', (tester) async {
      await tester.pumpWidget(page());
      await type(tester, '@');
      await press(tester, LogicalKeyboardKey.arrowUp);
      expect(find.text('> Grace Hopper'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('> Alan Turing'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);
      expect(text.text, '@Alan Turing ');
      expect(text.selection, const TextSelection.collapsed(offset: 13));
      expect(list, findsNothing);
      await type(tester, '@Alan Turing @');
      await press(tester, LogicalKeyboardKey.tab);
      expect(text.text, '@Alan Turing @Ada Lovelace ');
      expect([for (final m in text.mentions) m.value], [2, 1]);
      expect(focus.hasFocus, isTrue);
    });

    testWidgets('a press chooses, and the field keeps the focus', (
      tester,
    ) async {
      String? changed;
      List<RawMention>? then;
      await tester.pumpWidget(
        page(
          onChanged: (value) {
            changed = value;
            then = text.mentions;
          },
        ),
      );
      await type(tester, 'Ask @a now');
      text.selection = const TextSelection.collapsed(offset: 6);
      await tester.pump();
      await tester.pump();
      await tester.tap(find.text('Alan Turing'));
      await tester.pump();
      await tester.pump();
      // Before a space no other is put in.
      expect(text.text, 'Ask @Alan Turing now');
      expect(changed, text.text);
      expect(then, text.mentions, reason: 'the piece is there as it is told');
      expect(
        text.mentions.single,
        const RawMention(start: 4, text: '@Alan Turing', value: 2, sign: '@'),
      );
      expect(focus.hasFocus, isTrue);
      expect(tester.testTextInput.isVisible, isTrue);
    });

    testWidgets('Escape closes it for this word', (tester) async {
      await tester.pumpWidget(page());
      await type(tester, '@a');
      await press(tester, LogicalKeyboardKey.escape);
      expect(list, findsNothing);
      await type(tester, '@al');
      expect(list, findsNothing);
      await type(tester, '@al @a');
      expect(list, findsOneWidget);
    });

    testWidgets('closes as the field loses the focus', (tester) async {
      await tester.pumpWidget(page());
      await type(tester, '@a');
      focus.unfocus();
      await tester.pump();
      await tester.pump();
      expect(list, findsNothing);
    });

    testWidgets('has its keys before what stands round the field', (
      tester,
    ) async {
      var sent = 0;
      await tester.pumpWidget(page(onEnter: () => sent++));
      await type(tester, '@a');
      await press(tester, LogicalKeyboardKey.enter);
      expect(sent, 0);
      await press(tester, LogicalKeyboardKey.enter);
      expect(sent, 1);
    });

    testWidgets('while it is open a suggestion waits', (tester) async {
      await tester.pumpWidget(page(suggestion: '@adam and Eve'));
      await type(tester, '@ada');
      await press(tester, LogicalKeyboardKey.tab);
      expect(text.text, '@Ada Lovelace ');
    });

    testWidgets('a parent built anew leaves the highlight where it is', (
      tester,
    ) async {
      List<RawMentionTrigger> fresh() => [
        RawMentionTrigger(
          '@',
          options: [
            for (final name in ['Ada', 'Alan'])
              RawMentionOption('@$name', title: name),
          ],
        ),
      ];
      await tester.pumpWidget(page(triggers: fresh()));
      await type(tester, '@');
      await press(tester, LogicalKeyboardKey.arrowDown);
      await tester.pumpWidget(page(triggers: fresh()));
      await tester.pump();
      expect(find.text('> Alan'), findsOneWidget);
    });

    testWidgets('the highlight stays on its item when the app adds one before '
        'it', (tester) async {
      List<RawMentionTrigger> of(int from) => [
        RawMentionTrigger('@', options: _people.sublist(from)),
      ];
      await tester.pumpWidget(page(triggers: of(1)));
      await type(tester, '@');
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('> Grace Hopper'), findsOneWidget);
      await tester.pumpWidget(page(triggers: of(0)));
      await tester.pump();
      expect(find.text('> Grace Hopper'), findsOneWidget);
      // Typing starts at the first again.
      await type(tester, '@a');
      expect(find.text('> Ada Lovelace'), findsOneWidget);
    });

    testWidgets('a press beside it closes it for this word, also when the page '
        'is built anew', (tester) async {
      await tester.pumpWidget(page());
      await type(tester, '@a');
      expect(list, findsOneWidget);
      await tester.tapAt(const Offset(700, 500));
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      expect(list, findsNothing);
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      await type(tester, '@al');
      expect(list, findsNothing);
      await type(tester, '@al @');
      expect(list, findsOneWidget);
    });

    testWidgets('a press in its field leaves it open', (tester) async {
      await tester.pumpWidget(page());
      await type(tester, '@a');
      final finger = await tester.startGesture(tester.getCenter(field));
      await tester.pump();
      expect(list, findsOneWidget);
      await finger.up();
      await tester.pumpAndSettle();
      expect(list, findsOneWidget);
    });
  });

  for (final (how, triggers) in [
    ('', const [RawMentionTrigger('@', options: _people)]),
    (
      ' of a search',
      [RawMentionTrigger('@', search: (words) async => _people)],
    ),
  ]) {
    group('the list$how', () {
      testWidgets('closes when the field gets another text', (tester) async {
        final other = RawMentionsController();
        addTearDown(other.dispose);
        await tester.pumpWidget(page(triggers: triggers));
        await type(tester, 'I would like to ask @');
        expect(list, findsOneWidget);
        await tester.pumpWidget(page(triggers: triggers, controller: other));
        // Taken before the list has gone.
        await tester.tap(find.text('Alan Turing'), warnIfMissed: false);
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(list, findsNothing);
        expect(other.text, isEmpty);
      });

      testWidgets('shows the matches for the text of another controller', (
        tester,
      ) async {
        final other = RawMentionsController(text: 'Or @');
        other.selection = const TextSelection.collapsed(offset: 4);
        addTearDown(other.dispose);
        await tester.pumpWidget(page(triggers: triggers));
        await type(tester, 'Ask @');
        await press(tester, LogicalKeyboardKey.escape);
        await tester.pumpWidget(page(triggers: triggers, controller: other));
        await tester.pump();
        await tester.pump();
        expect(tester.getTopLeft(list).dx, closeTo(signAt(tester, 3).left, 1));
        await tester.tap(find.text('Alan Turing'));
        await tester.pump();
        expect(other.text, 'Or @Alan Turing ');
      });

      testWidgets('closes when the field is read-only', (tester) async {
        await tester.pumpWidget(page(triggers: triggers));
        await type(tester, 'Ask @');
        await tester.pumpWidget(page(triggers: triggers, readOnly: true));
        await tester.tap(find.text('Alan Turing'), warnIfMissed: false);
        await tester.pump();
        await tester.pump();
        expect(list, findsNothing);
        expect(text.text, 'Ask @');
      });

      testWidgets('follows the field as something above it grows', (
        tester,
      ) async {
        final above = ValueNotifier<double>(0);
        addTearDown(above.dispose);
        await tester.pumpWidget(page(triggers: triggers, above: above));
        await type(tester, 'Ask @');
        double apart() =>
            tester.getTopLeft(list).dy - tester.getTopLeft(field).dy;
        final before = apart();
        above.value = 80;
        await tester.pumpAndSettle();
        expect(tester.getTopLeft(field).dy, 80);
        expect(apart(), before);
      });
    });
  }

  group('commands', () {
    testWidgets('a line opens a list of its own', (tester) async {
      var attached = 0;
      await tester.pumpWidget(
        page(
          triggers: [
            RawMentionTrigger(
              '/',
              label: 'Add',
              options: [
                const RawMentionOption.list(
                  'Due date',
                  options: [
                    RawMentionOption('Today', value: 0),
                    RawMentionOption('Tomorrow', value: 1),
                  ],
                ),
                RawMentionOption.action('File', onSelected: () => attached++),
              ],
            ),
          ],
        ),
      );
      await type(tester, 'By /du');
      await press(tester, LogicalKeyboardKey.enter);
      expect(text.text, 'By /');
      expect(find.text('[Due date]'), findsOneWidget);
      await type(tester, 'By /tom');
      expect(find.text('> Tomorrow'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.enter);
      expect(text.text, 'By Tomorrow ');
      expect(text.mentions.single.sign, '/');
      // The next sign starts from the first list again.
      await type(tester, 'By Tomorrow /');
      expect(find.text('[Add]'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowDown);
      await press(tester, LogicalKeyboardKey.enter);
      expect(attached, 1);
      expect(text.text, 'By Tomorrow ');
      expect(text.mentions, hasLength(1));
    });
  });

  group('a search', () {
    testWidgets('waits, shows what it finds, and drops a late answer', (
      tester,
    ) async {
      final asked = <String, Completer<List<RawMentionOption>>>{};
      final triggers = [
        RawMentionTrigger(
          '@',
          search: (words) => (asked[words] = Completer()).future,
        ),
      ];
      await tester.pumpWidget(page(triggers: triggers, states: true));
      await type(tester, '@a');
      expect(find.text('Loading'), findsOneWidget);
      await type(tester, '@al');
      asked['al']!.complete([_people[1]]);
      await tester.pump();
      await tester.pump();
      expect(find.text('> Alan Turing'), findsOneWidget);
      asked['a']!.complete(_people);
      await tester.pump();
      await tester.pump();
      expect(find.text('Ada Lovelace'), findsNothing);
      // A parent built anew does not search again.
      await tester.pumpWidget(page(triggers: triggers, states: true));
      await tester.pump();
      expect(asked, hasLength(2));
      expect(find.text('> Alan Turing'), findsOneWidget);
    });

    testWidgets('that fails can be tried again from the keys', (tester) async {
      var works = false;
      await tester.pumpWidget(
        page(
          states: true,
          triggers: [
            RawMentionTrigger(
              '@',
              search: (words) async =>
                  works ? _people : throw StateError('offline'),
            ),
          ],
        ),
      );
      await type(tester, '@a');
      await tester.pump();
      expect(find.text('Try again'), findsOneWidget);
      await press(tester, LogicalKeyboardKey.arrowDown);
      expect(find.text('> Try again'), findsOneWidget);
      works = true;
      await press(tester, LogicalKeyboardKey.enter);
      await tester.pump();
      expect(find.text('> Ada Lovelace'), findsOneWidget);
    });
  });

  group('startMention', () {
    testWidgets('types the sign after a space and opens the list, the field '
        'focused', (tester) async {
      await tester.pumpWidget(page(maxLines: 1));
      text.text = 'Ask';
      text.startMention('@');
      await tester.pump();
      await tester.pump();
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      expect(text.text, 'Ask @');
      expect(text.selection, const TextSelection.collapsed(offset: 5));
      expect(list, findsOneWidget);
    });

    test('without a field it only types', () {
      text
        ..text = 'Ask '
        ..startMention('@');
      expect(text.text, 'Ask @');
    });
  });

  group('a piece', () {
    // "Ask @Ada Lovelace now", its piece from 4 to 17.
    const ada = RawMention(start: 4, text: '@Ada Lovelace', value: 1);
    void hold() {
      text.dispose();
      text = RawMentionsController(
        text: 'Ask @Ada Lovelace now',
        mentions: const [ada],
      );
    }

    void edit(String to, int caret) => text.value = TextEditingValue(
      text: to,
      selection: TextSelection.collapsed(offset: caret),
    );
    void caret(int at) => text.selection = TextSelection.collapsed(offset: at);

    test('goes along with what is typed round it', () {
      hold();
      caret(0);
      edit('Do Ask @Ada Lovelace now', 3);
      expect(text.mentions.single.start, 7);
      caret(24);
      edit('Do Ask @Ada Lovelace now!', 25);
      expect(text.mentions.single, ada._at(7));
      // Right against it, on both sides.
      caret(20);
      edit('Do Ask @Ada Lovelacex now!', 21);
      expect(text.mentions.single, ada._at(7));
      caret(7);
      edit('Do Ask x@Ada Lovelacex now!', 8);
      expect(text.mentions.single, ada._at(8));
    });

    test('goes at one Backspace, one Delete, and a word\'s', () {
      for (final (from, to, at) in [
        (17, 'Ask @Ada Lovelac now', 16),
        (4, 'Ask Ada Lovelace now', 4),
        (17, 'Ask @Ada  now', 9),
      ]) {
        hold();
        caret(from);
        edit(to, at);
        expect(text.text, 'Ask  now');
        expect(text.selection, const TextSelection.collapsed(offset: 4));
        expect(text.mentions, isEmpty);
      }
    });

    test('is typed over whole when it is selected', () {
      hold();
      text.selection = const TextSelection(baseOffset: 4, extentOffset: 17);
      // The same sign again: a new mention, not a cut one.
      edit('Ask @ now', 5);
      expect(text.text, 'Ask @ now');
      expect(text.mentions, isEmpty);
    });

    test('never has the caret in it', () {
      hold();
      caret(4);
      caret(5);
      expect(text.selection.extentOffset, 17);
      caret(16);
      expect(text.selection.extentOffset, 4);
      caret(0);
      caret(6);
      expect(text.selection.extentOffset, 4, reason: 'pressed near its start');
      caret(0);
      caret(15);
      expect(text.selection.extentOffset, 17, reason: 'pressed near its end');
    });

    test('is selected whole, and left whole as the selection shrinks', () {
      hold();
      TextSelection to(int base, int extent) => text.selection = TextSelection(
        baseOffset: base,
        extentOffset: extent,
      );
      caret(2);
      to(2, 5);
      expect(text.selection.extentOffset, 17);
      to(2, 16);
      expect(text.selection.extentOffset, 4);
      // From the other side.
      caret(19);
      to(19, 16);
      expect(text.selection.extentOffset, 4);
      // A double tap in it.
      caret(0);
      to(9, 17);
      expect(
        text.selection,
        const TextSelection(baseOffset: 4, extentOffset: 17),
      );
      to(5, 8);
      expect(
        text.selection,
        const TextSelection(baseOffset: 4, extentOffset: 17),
      );
    });

    test('comes back with an edit that is undone', () {
      hold();
      final before = text.value;
      caret(17);
      edit('Ask @Ada Lovelac now', 16);
      expect(text.mentions, isEmpty);
      text.value = before;
      expect(text.mentions, const [ada]);
    });

    test('is gone from another text', () {
      hold();
      text.clear();
      expect(text.mentions, isEmpty);
    });

    test('has to stand in the text it is given with', () {
      expect(
        () => RawMentionsController(
          text: 'Ask Ada',
          mentions: const [RawMention(start: 4, text: '@Ada')],
        ),
        throwsAssertionError,
      );
    });

    testWidgets('is written in its style, the letters round it in theirs', (
      tester,
    ) async {
      hold();
      await tester.pumpWidget(page());
      final spans = <(String, Color?)>[];
      tester.state<EditableTextState>(field).renderEditable.text!.visitChildren(
        (span) {
          if (span is TextSpan && span.text != null) {
            spans.add((span.text!, span.style?.color));
          }
          return true;
        },
      );
      expect(spans, const [
        ('Ask ', null),
        ('@Ada Lovelace', Color(0xFF0000FF)),
        (' now', null),
      ]);
    });

    testWidgets('one Backspace and the arrow keys, in the field', (
      tester,
    ) async {
      hold();
      await tester.pumpWidget(page());
      await tester.showKeyboard(field);
      caret(17);
      await tester.pump();
      await press(tester, LogicalKeyboardKey.arrowLeft);
      expect(text.selection.extentOffset, 4);
      await press(tester, LogicalKeyboardKey.arrowRight);
      expect(text.selection.extentOffset, 17);
      await press(tester, LogicalKeyboardKey.backspace);
      expect(text.text, 'Ask  now');
    });

    testWidgets('is copied as its text', (tester) async {
      hold();
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.pumpWidget(page());
      await tester.showKeyboard(field);
      text.selection = const TextSelection(baseOffset: 4, extentOffset: 10);
      await tester.pump();
      tester
          .state<EditableTextState>(field)
          .copySelection(SelectionChangedCause.toolbar);
      expect(copied, '@Ada Lovelace');
    });
  });

  testWidgets('what stands behind a piece is drawn on each of its lines, and '
      'not outside the field', (tester) async {
    final controller = RawMentionsController(
      text: 'Ask @Ada Lovelace',
      mentions: const [RawMention(start: 4, text: '@Ada Lovelace')],
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 140,
            child: RawMentions(
              triggers: const [],
              optionBuilder: (context, option, states) => const SizedBox(),
              piecePadding: EdgeInsets.zero,
              pieceDecoration: (mention) =>
                  const BoxDecoration(color: Color(0xFFFFFF00)),
              child: RawTextField(controller: controller, maxLines: null),
            ),
          ),
        ),
      ),
    );
    // 14 px letters: "Ask @Ada" on one line, "Lovelace" on the next.
    expect(
      find.byType(RawTextField),
      paints
        ..clipRect()
        ..rect(rect: const Rect.fromLTRB(56, 0, 112, 14))
        ..rect(rect: const Rect.fromLTRB(0, 14, 112, 28)),
    );
  });

  testWidgets('what stands behind two pieces side by side does not touch', (
    tester,
  ) async {
    final controller = RawMentionsController(
      text: '@Ada @Sam',
      mentions: const [
        RawMention(start: 0, text: '@Ada'),
        RawMention(start: 5, text: '@Sam'),
      ],
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        RawMentions(
          triggers: const [],
          optionBuilder: (context, option, states) => const SizedBox(),
          piecePadding: const EdgeInsets.symmetric(horizontal: 8),
          pieceDecoration: (mention) =>
              const BoxDecoration(color: Color(0xFFFFFF00)),
          child: RawTextField(controller: controller),
        ),
      ),
    );
    // 14 px letters, a space of 14 between: 2 of it stay free.
    final drawn = <Rect>[];
    expect(
      find.byType(RawTextField),
      paints..everything((method, arguments) {
        if (method == #drawRect) drawn.add(arguments.first as Rect);
        return true;
      }),
    );
    expect(drawn[1].left - drawn[0].right, 2);
    expect(drawn[0].width, 8 + 56 + 6);
    expect(drawn[1].width, 6 + 56 + 8);
  });

  testWidgets('from right to left it ends with the words too', (tester) async {
    final controller = RawMentionsController(
      text: 'قال @آدا لوفلايس',
      mentions: const [RawMention(start: 4, text: '@آدا لوفلايس')],
    );
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      harness(
        textDirection: TextDirection.rtl,
        Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 140,
            child: RawMentions(
              triggers: const [],
              optionBuilder: (context, option, states) => const SizedBox(),
              piecePadding: EdgeInsets.zero,
              pieceDecoration: (mention) =>
                  const BoxDecoration(color: Color(0xFFFFFF00)),
              child: RawTextField(controller: controller, maxLines: null),
            ),
          ),
        ),
      ),
    );
    final widths = <double>[];
    expect(
      find.byType(RawTextField),
      paints..everything((method, arguments) {
        if (method == #drawRect) {
          widths.add((arguments.first as Rect).width);
        }
        return true;
      }),
    );
    // Four letters on one line, seven on the next.
    expect(widths.take(2), [closeTo(56, 1), closeTo(98, 1)]);
  });

  testWidgets('its surface is told where the sign is', (tester) async {
    RawPopoverInfo? place;
    Widget app(Alignment at) => harness(
      Align(
        alignment: at,
        child: SizedBox(
          width: 300,
          child: RawMentions(
            triggers: const [RawMentionTrigger('@', options: _people)],
            optionBuilder: (context, option, states) => Text(option.title),
            surfaceBuilder: (context, list) {
              place = RawMentions.placeOf(context);
              return SizedBox(width: 200, child: list);
            },
            child: RawTextField(controller: text, focusNode: focus),
          ),
        ),
      ),
    );
    for (final (at, side) in [
      (Alignment.topLeft, RawPopoverSide.below),
      (Alignment.bottomLeft, RawPopoverSide.above),
    ]) {
      await tester.pumpWidget(app(at));
      focus.requestFocus();
      await tester.pump();
      await tester.enterText(find.byType(EditableText), 'Hello @');
      await tester.pumpAndSettle();
      expect(place!.side, side);
      final sign = place!.anchorRect, list = place!.surfaceRect.value!;
      expect(sign.left, greaterThan(0));
      expect(list.width, 200);
      expect(list.contains(Offset(sign.center.dx, list.center.dy)), isTrue);
      await tester.enterText(find.byType(EditableText), '');
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a field without a mentions controller stops with what to do', (
    tester,
  ) async {
    final plain = TextEditingController();
    addTearDown(plain.dispose);
    await tester.pumpWidget(page(controller: plain));
    expect(
      tester.takeException(),
      isFlutterError.having(
        (e) => '$e',
        'message',
        contains('RawMentionsController'),
      ),
    );
    // The field that stopped is never taken down.
  }, experimentalLeakTesting: longWalkLeakTesting);
}

extension on RawMention {
  RawMention _at(int start) =>
      RawMention(start: start, text: text, value: value, sign: sign);
}
