// Suggested text: the grey words after the caret, the keys that take them, and
// a field that is otherwise as it was.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core/ui_core.dart';

import 'behaviour_harness.dart';

void main() {
  late TextEditingController text;
  late ValueNotifier<String?> guess;
  late List<String> changes;
  // The words the field told its drawing about.
  String? told;
  setUp(() {
    told = null;
    text = TextEditingController();
    guess = ValueNotifier(null);
    changes = [];
    addTearDown(text.dispose);
    addTearDown(guess.dispose);
  });

  Widget field({
    int? maxLines,
    bool button = false,
    bool readOnly = false,
    double width = 300,
    int? maxLength,
    List<TextInputFormatter>? formatters,
    TextDirection direction = TextDirection.ltr,
  }) => harness(
    textDirection: direction,
    Column(
      children: [
        SizedBox(
          width: width,
          child: ValueListenableBuilder(
            valueListenable: guess,
            builder: (context, guess, _) => RawTextField(
              controller: text,
              maxLines: maxLines,
              maxLength: maxLength,
              inputFormatters: formatters,
              readOnly: readOnly,
              hintText: 'Reply',
              onChanged: changes.add,
              suggestion: guess,
              suggestionButtonBuilder: button
                  ? (context, take) => GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: take,
                      child: const SizedBox(
                        key: ValueKey('take'),
                        width: 30,
                        height: 14,
                      ),
                    )
                  : null,
              builder: (context, field) {
                told = field.suggested;
                return RawTextFieldHint(
                  field: field,
                  hint: Text(field.hintText!),
                );
              },
            ),
          ),
        ),
        Focus(
          child: Builder(
            builder: (context) =>
                Text(Focus.of(context).hasFocus ? 'after: focused' : 'after'),
          ),
        ),
      ],
    ),
  );

  final editable = find.byType(EditableText);
  RenderEditable render(WidgetTester tester) =>
      tester.state<EditableTextState>(editable).renderEditable;
  // What stands on the screen after the text.
  String grey(WidgetTester tester) => render(tester).text!
      .toPlainText(includeSemanticsLabels: false, includePlaceholders: false)
      .substring(text.text.length);

  Future<void> type(WidgetTester tester, String value, {String? then}) async {
    await tester.showKeyboard(editable);
    guess.value = then;
    tester.testTextInput.enterText(value);
    await tester.pump();
  }

  testWidgets('shows what the suggestion adds, and nothing where it does not '
      'fit', (tester) async {
    await tester.pumpWidget(field());
    await type(tester, 'See', then: 'See you on Monday');
    expect(grey(tester), ' you on Monday');
    // The same letters eat it.
    await type(tester, 'See yo', then: 'See you on Monday');
    expect(grey(tester), 'u on Monday');
    // Other letters: gone, though the app has not answered yet.
    await type(tester, 'See yes', then: 'See you on Monday');
    expect(grey(tester), '');
    expect(text.text, 'See yes');
  });

  testWidgets('tells the drawing the words that stand there', (tester) async {
    await tester.pumpWidget(field());
    expect(told, isNull);
    await type(tester, 'See', then: 'See you on Monday');
    await tester.pump();
    expect(told, ' you on Monday');
    text.selection = const TextSelection.collapsed(offset: 1);
    await tester.pump();
    expect(told, isNull);
    text.selection = const TextSelection.collapsed(offset: 3);
    await tester.pump();
    expect(told, ' you on Monday');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(told, isNull);
  });

  testWidgets('shows only with the caret at the end of a field in use', (
    tester,
  ) async {
    await tester.pumpWidget(field());
    await type(tester, 'See', then: 'See you');
    text.selection = const TextSelection.collapsed(offset: 1);
    await tester.pump();
    expect(grey(tester), '');
    text.selection = const TextSelection(baseOffset: 0, extentOffset: 3);
    await tester.pump();
    expect(grey(tester), '');
    text.selection = const TextSelection.collapsed(offset: 3);
    await tester.pump();
    expect(grey(tester), ' you');
    FocusManager.instance.primaryFocus!.unfocus();
    await tester.pump();
    expect(grey(tester), '');
  });

  testWidgets('Tab takes it all; with nothing to take it leaves the field', (
    tester,
  ) async {
    await tester.pumpWidget(field());
    await type(tester, 'See', then: 'See you on Monday');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(text.text, 'See you on Monday');
    expect(text.selection, const TextSelection.collapsed(offset: 17));
    expect(changes.last, 'See you on Monday');
    expect(find.text('after'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(find.text('after: focused'), findsOneWidget);
  });

  testWidgets('Shift and Tab leave the field as always', (tester) async {
    await tester.pumpWidget(field());
    await type(tester, 'See', then: 'See you');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pump();
    expect(text.text, 'See');
    expect(find.text('after: focused'), findsOneWidget);
  });

  testWidgets(
    'the platform\'s key for a word takes one word',
    (tester) async {
      await tester.pumpWidget(field());
      await type(tester, 'See yo', then: 'See you on Monday');
      final held = defaultTargetPlatform == TargetPlatform.macOS
          ? LogicalKeyboardKey.altLeft
          : LogicalKeyboardKey.controlLeft;
      Future<void> word() async {
        await tester.sendKeyDownEvent(held);
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.sendKeyUpEvent(held);
        await tester.pump();
      }

      await word();
      expect(text.text, 'See you');
      expect(grey(tester), ' on Monday');
      await word();
      expect(text.text, 'See you on');
      await word();
      expect(text.text, 'See you on Monday');
      // The arrow alone stays where it is.
      await type(tester, 'See', then: 'See you');
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pump();
      expect(text.text, 'See');
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
      TargetPlatform.linux,
    }),
  );

  testWidgets('in a right-to-left text the word lies to the left', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await tester.pumpWidget(field(direction: TextDirection.rtl));
    await type(tester, 'אבג', then: 'אבג דהו זחט');
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(text.text, 'אבג דהו');
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('Escape hides it until the text changes, and is then the '
      'page\'s again', (tester) async {
    await tester.pumpWidget(field());
    await type(tester, 'See', then: 'See you on Monday');
    expect(await tester.sendKeyEvent(LogicalKeyboardKey.escape), isTrue);
    await tester.pump();
    expect(grey(tester), '');
    expect(text.text, 'See');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(text.text, 'See');
    await type(tester, 'See ', then: 'See you on Monday');
    expect(grey(tester), 'you on Monday');
  });

  testWidgets('the words are no part of the text: the End key, deleting on '
      'and selecting all stop at its end', (tester) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    await tester.pumpWidget(field(width: 120));
    await type(tester, 'See', then: 'See you on Monday, or on Tuesday');
    for (final key in [
      LogicalKeyboardKey.end,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.delete,
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(text.value.text, 'See');
      expect(text.selection, const TextSelection.collapsed(offset: 3));
    }
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    expect(text.selection, const TextSelection.collapsed(offset: 3));
    await tester.sendKeyEvent(LogicalKeyboardKey.delete);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(text.text, 'See');
    expect(text.selection.end, 3);
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a click in the words puts the caret at the text\'s end', (
    tester,
  ) async {
    await tester.pumpWidget(field());
    await type(tester, 'See', then: 'See you on Monday');
    await tester.tapAt(
      tester.getTopLeft(editable) + const Offset(120, 7),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(text.selection.isCollapsed, isTrue);
    expect(text.selection.extentOffset, 3);
  });

  testWidgets('wraps like the text, and the field grows with it', (
    tester,
  ) async {
    await tester.pumpWidget(field(width: 150));
    await type(tester, 'See');
    final before = tester.getSize(editable).height;
    await type(tester, 'See', then: 'See you on Monday');
    expect(tester.getSize(editable).height, greaterThan(before));
    await type(tester, 'Other', then: 'See you on Monday');
    expect(tester.getSize(editable).height, before);
  });

  testWidgets('the first suggestion leaves the keyboard, the caret and the '
      'undo steps alone', (tester) async {
    await tester.pumpWidget(field());
    await type(tester, 'See');
    final state = tester.state(editable);
    // Past the time in which typed letters are one step.
    await tester.pump(const Duration(seconds: 1));
    tester.testTextInput.log.clear();
    await type(tester, 'See you', then: 'See you on Monday');
    expect(tester.state(editable), same(state));
    expect(tester.testTextInput.isVisible, isTrue);
    expect(
      tester.testTextInput.log.map((call) => call.method),
      isNot(contains('TextInput.clearClient')),
    );
    await tester.pump(const Duration(seconds: 1));
    final undo = tester.state<UndoHistoryState<TextEditingValue>>(
      find.byType(UndoHistory<TextEditingValue>),
    );
    undo.undo();
    await tester.pump();
    expect(text.text, 'See');
  });

  testWidgets('an input method that composes keeps its keys on a computer', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await tester.pumpWidget(field());
    await tester.showKeyboard(editable);
    guess.value = 'ni hao';
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'ni',
        selection: TextSelection.collapsed(offset: 2),
        composing: TextRange(start: 0, end: 2),
      ),
    );
    await tester.pump();
    expect(grey(tester), '');
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets('a phone\'s keyboard composes every word, and it shows', (
    tester,
  ) async {
    await tester.pumpWidget(field());
    await tester.showKeyboard(editable);
    guess.value = 'See you';
    tester.testTextInput.updateEditingValue(
      const TextEditingValue(
        text: 'See',
        selection: TextSelection.collapsed(offset: 3),
        composing: TextRange(start: 0, end: 3),
      ),
    );
    await tester.pump();
    expect(grey(tester), ' you');
  });

  testWidgets('no suggestion in a text nobody can change', (tester) async {
    text.text = 'See';
    guess.value = 'See you';
    await tester.pumpWidget(field(readOnly: true));
    await tester.tap(editable);
    await tester.pumpAndSettle();
    expect(grey(tester), '');
  });

  testWidgets('taking it keeps to the field\'s length', (tester) async {
    await tester.pumpWidget(field(maxLength: 6));
    await type(tester, 'See', then: 'See you on Monday');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(text.text, 'See yo');
  });

  testWidgets('a full field shows no suggestion, and Tab leaves it', (
    tester,
  ) async {
    await tester.pumpWidget(field(maxLength: 10, button: true));
    await tester.enterText(find.byType(EditableText), 'See you on');
    guess.value = 'See you on Monday';
    await tester.pumpAndSettle();
    expect(told, isNull);
    expect(find.byKey(const ValueKey('take')), findsNothing);
    final focused = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isNot(focused));
    expect(text.text, 'See you on');
  });

  testWidgets('Tab leaves a field whose formatters take none of the words', (
    tester,
  ) async {
    await tester.pumpWidget(
      field(
        formatters: [
          TextInputFormatter.withFunction(
            (old, value) => value.text.length > 6 ? old : value,
          ),
        ],
      ),
    );
    await tester.enterText(find.byType(EditableText), 'See yo');
    guess.value = 'See you on Monday';
    await tester.pumpAndSettle();
    final focused = FocusManager.instance.primaryFocus;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus, isNot(focused));
    expect(text.text, 'See yo');
  });

  for (final direction in TextDirection.values) {
    testWidgets('the end of a long text stays in view when the button comes, '
        '${direction.name}', (tester) async {
      final words = direction == TextDirection.ltr
          ? 'Dear Ada, we will see you there on'
          : 'عزيزتي آدا سوف نراكم جميعا هناك في يوم';
      await tester.pumpWidget(
        field(button: true, maxLines: 1, direction: direction),
      );
      await tester.enterText(find.byType(EditableText), words);
      await tester.pumpAndSettle();
      Rect caret() => tester
          .state<EditableTextState>(find.byType(EditableText))
          .renderEditable
          .getLocalRectForCaret(TextPosition(offset: words.length));
      double width() => tester.getSize(find.byType(EditableText)).width;
      final before = width();
      expect(caret().left, greaterThanOrEqualTo(0));
      expect(caret().right, lessThanOrEqualTo(before));
      guess.value = '$words Monday';
      await tester.pumpAndSettle();
      expect(width(), before - 30);
      expect(caret().left, greaterThanOrEqualTo(0));
      expect(caret().right, lessThanOrEqualTo(width()));
    });
  }

  testWidgets('an empty field shows the suggestion in place of its hint', (
    tester,
  ) async {
    await tester.pumpWidget(field());
    await tester.showKeyboard(editable);
    double hint() => tester
        .widget<AnimatedOpacity>(
          find.ancestor(
            of: find.text('Reply'),
            matching: find.byType(AnimatedOpacity),
          ),
        )
        .opacity;
    expect(hint(), 1);
    guess.value = 'Hello there';
    await tester.pump();
    expect(grey(tester), 'Hello there');
    expect(hint(), 0);
  });

  group('the button', () {
    final take = find.byKey(const ValueKey('take'));

    testWidgets('stands behind the words and takes them all', (tester) async {
      await tester.pumpWidget(field(button: true));
      expect(take, findsNothing);
      await type(tester, 'See', then: 'See you');
      final words = render(tester)
          .getLocalRectForCaret(const TextPosition(offset: 7));
      expect(
        tester.getTopLeft(take).dx,
        closeTo(tester.getTopLeft(editable).dx + words.left, 1),
      );
      await tester.tap(take);
      await tester.pump();
      expect(text.text, 'See you');
      expect(take, findsNothing);
      // The field keeps the keyboard.
      expect(tester.testTextInput.isVisible, isTrue);
    });

    for (final direction in TextDirection.values) {
      testWidgets('of a one-line field stays in it however long the words are '
          '(${direction.name})', (tester) async {
        await tester.pumpWidget(
          field(button: true, maxLines: 1, width: 150, direction: direction),
        );
        await type(tester, 'See');
        final rtl = direction == TextDirection.rtl;
        final line = tester.getRect(editable);
        await type(tester, 'See', then: 'See you');
        // Right behind the short words…
        final words = tester.getRect(editable);
        final caret = render(tester)
            .getLocalRectForCaret(const TextPosition(offset: 7));
        expect(
          rtl ? tester.getRect(take).right : tester.getRect(take).left,
          closeTo(words.left + (rtl ? caret.right : caret.left), 1),
        );
        // …and at the edge for long ones.
        await type(tester, 'See', then: 'See you on Monday morning at ten');
        expect(
          rtl ? tester.getRect(take).left : tester.getRect(take).right,
          closeTo(rtl ? line.left : line.right, .1),
        );
        expect(tester.getSize(editable).height, line.height);
        await tester.tap(take);
        await tester.pump();
        expect(text.text, 'See you on Monday morning at ten');
      });
    }

    testWidgets('of a one-line field finds its place in a page laid out for '
        'the first time', (tester) async {
      final page = KeyedSubtree(
        key: GlobalKey(),
        child: field(button: true, maxLines: 1),
      );
      await tester.pumpWidget(page);
      await type(tester, 'See', then: 'See you');
      await tester.pumpWidget(
        FractionalTranslation(translation: const Offset(.1, 0), child: page),
      );
      expect(tester.takeException(), isNull);
      expect(take, findsOneWidget);
    });
  });

  testWidgets('a screen reader hears it once the typing rests, never in the '
      'field\'s value, and has an action for it', (tester) async {
    final semantics = tester.ensureSemantics();
    final said = <String>[];
    tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(
      SystemChannels.accessibility,
      (message) async {
        final event = message as Map<Object?, Object?>;
        if (event['type'] == 'announce') {
          said.add(
            (event['data']! as Map<Object?, Object?>)['message']! as String,
          );
        }
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger
          .setMockDecodedMessageHandler<dynamic>(
            SystemChannels.accessibility,
            null,
          ),
    );
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(supportsAnnounce: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(field(button: true));
    await type(tester, 'See', then: 'See you on Monday');
    expect(said, isEmpty);
    await tester.pump(const Duration(milliseconds: 500));
    await type(tester, 'See yo', then: 'See you on Monday');
    await tester.pump(const Duration(milliseconds: 500));
    expect(said, isEmpty, reason: 'still typing');
    await tester.pump(const Duration(milliseconds: 300));
    expect(said, ['Suggestion: u on Monday']);
    await type(tester, 'See you', then: 'See you on Monday');
    await tester.pump(const Duration(seconds: 2));
    expect(said, hasLength(1), reason: 'the same one, once');
    final node = textFieldNode();
    expect(node.value, 'See you');
    expect(node.hint, 'Suggestion: on Monday');
    final ids = node.getSemanticsData().customSemanticsActionIds!;
    final action = ids
        .map(CustomSemanticsAction.getAction)
        .firstWhere((a) => a!.label == 'Use suggestion');
    semanticsOwner().performAction(
      node.id,
      SemanticsAction.customAction,
      CustomSemanticsAction.getIdentifier(action!),
    );
    await tester.pump();
    expect(text.text, 'See you on Monday');
    semantics.dispose();
  });
}
