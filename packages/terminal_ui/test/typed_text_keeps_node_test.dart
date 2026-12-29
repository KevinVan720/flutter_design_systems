// With a screen reader on, a field is an element of the page on the web, and the
// browser gives the text of an element it hasn't seen as empty: a field that
// changes its node as a letter is typed loses the text. Each part's field keeps
// its node while its buttons come and go.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:terminal_ui/terminal_ui.dart';

void main() {
  final parts = <String, Widget Function(TextEditingController text)>{
    'a text field with a label': (text) => ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => TermTextField(
        controller: text,
        labelText: 'Task',
        suffix: value.text.isEmpty ? null : _button,
      ),
    ),
    'a text field with a hint': (text) => ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => TermTextField(
        controller: text,
        hintText: 'Task',
        suffix: value.text.isEmpty ? null : _button,
      ),
    ),
    'a text field on one line': (text) => ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => TermTextField.inline(
        controller: text,
        labelText: 'Task',
        suffix: value.text.isEmpty ? null : _button,
      ),
    ),
    'a text field without a frame': (text) => ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => TermTextField(
        controller: text,
        hintText: 'Task',
        framed: false,
        suffix: value.text.isEmpty ? null : _button,
      ),
    ),
    'a text field with a prompt': (text) => ValueListenableBuilder(
      valueListenable: text,
      builder: (context, value, _) => TermTextField(
        controller: text,
        hintText: 'Task',
        prompt: const Text('/'),
        suffix: value.text.isEmpty ? null : _button,
      ),
    ),
    'a password field': (text) =>
        TermPasswordField(controller: text, labelText: 'Password'),
    'a combobox': (text) => TermCombobox<String>(
      options: const ['map', 'mast'],
      labelText: 'Place',
      controller: text,
    ),
    'a tag input': (text) => TermTagInput<String>(
      values: const ['one'],
      onChanged: (_) {},
      options: const ['map', 'mast'],
      labelText: 'Tags',
    ),
  };
  testWidgets(
    'a clear button is a node of its own beside the field, in a style '
    'that sizes it too',
    (tester) async {
      final semantics = tester.ensureSemantics();
      for (final style in [
        null,
        TermStyle.from(minimumSize: const Size(0, 60)),
        TermStyle.from(tapTargetSize: const Size(0, 90)),
      ]) {
        await tester.pumpWidget(
          TermApp(
            home: Center(
              child: SizedBox(
                width: 480,
                child: TermTextField(
                  labelText: 'Task',
                  style: style,
                  suffix: _button,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final heard = <String>[];
        void look(SemanticsNode node) {
          final data = node.getSemanticsData();
          if (data.flagsCollection.isTextField) {
            heard.add('field ${data.label}');
          }
          if (data.flagsCollection.isButton) heard.add('button ${data.label}');
          if (node.mergeAllDescendantsIntoThisNode) return;
          node.visitChildren((child) {
            look(child);
            return true;
          });
        }

        look(
          tester
              .binding
              .renderViews
              .single
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );
        expect(heard, ['field Task', 'button Clear'], reason: '$style');
      }
      semantics.dispose();
    },
  );

  for (final MapEntry(key: name, value: part) in parts.entries) {
    testWidgets('$name keeps its node as it is typed in', (tester) async {
      final semantics = tester.ensureSemantics();
      final text = TextEditingController();
      addTearDown(text.dispose);
      await tester.pumpWidget(
        TermApp(
          home: Center(child: SizedBox(width: 480, child: part(text))),
        ),
      );
      await tester.pumpAndSettle();
      SemanticsNode node() {
        final fields = <SemanticsNode>[];
        void look(SemanticsNode node) {
          if (node.getSemanticsData().flagsCollection.isTextField) {
            fields.add(node);
          }
          // What is merged into a node is not the platform's to see.
          if (node.mergeAllDescendantsIntoThisNode) return;
          node.visitChildren((child) {
            look(child);
            return true;
          });
        }

        look(
          tester
              .binding
              .renderViews
              .single
              .owner!
              .semanticsOwner!
              .rootSemanticsNode!,
        );
        return fields.single;
      }

      final field = find.byType(EditableText);
      await tester.tap(field);
      await tester.pumpAndSettle();
      final first = node().id;
      for (final typed in ['m', 'ma', 'map', '']) {
        await tester.enterText(field, typed);
        await tester.pump(const Duration(milliseconds: 400));
        expect(node().id, first, reason: 'with "$typed"');
        final data = node().getSemanticsData();
        // A password is heard as so many marks.
        if (!data.flagsCollection.isObscured) expect(data.value, typed);
        expect(data.value.length, typed.length);
      }
      semantics.dispose();
    });
  }
}

Widget get _button => TermIconButton(
  glyph: const Text('×'),
  semanticLabel: 'Clear',
  onPressed: () {},
);
