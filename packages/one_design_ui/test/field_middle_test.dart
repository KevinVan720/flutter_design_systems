// Every field with words in it: one line of them stands in the field's middle, what
// stands beside it too, and a button beside several lines keeps to the last.
import 'package:flutter_test/flutter_test.dart';
import 'package:one_design_ui/one_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';

// [mark] in the button that a field has at its end.
Widget _button(Widget mark) =>
    OneFieldButton(icon: mark, semanticLabel: 'Clear', onPressed: () {});

final Map<String, FieldOfWords> _fields = {
  'text field': (words, mark) =>
      OneTextField(controller: words, trailing: _button(mark)),
  'text field without a button': (words, _) => OneTextField(controller: words),
  'search field': (words, _) => OneSearchField(controller: words),
  'combobox': (words, _) => OneCombobox<String>(
    controller: words,
    options: [words.text],
    displayStringForOption: (words) => words,
    onSelected: (_) {},
  ),
  'tag input': (words, _) => OneTagInput<String>(
    controller: words,
    values: const [],
    onChanged: (_) {},
  ),
  'select': (words, _) => OneSelect<String>(
    items: [OneSelectItem(value: words.text, label: words.text)],
    value: words.text,
    onChanged: (_) {},
  ),
};

final Map<String, FieldOfWords> _messageFields = {
  'message field': (words, mark) => OneTextField(
    controller: words,
    isFloating: true,
    minLines: 1,
    maxLines: 6,
    trailing: _button(mark),
  ),
  'field of several lines': (words, mark) => OneTextField(
    controller: words,
    minLines: 1,
    maxLines: 4,
    trailing: _button(mark),
  ),
  'message field with an icon at its end': (words, mark) =>
      OneTextField(controller: words, minLines: 1, maxLines: 6, trailing: mark),
};

final Map<String, Widget Function()> _oneLine = {
  'text field': () => const OneTextField(labelText: 'A'),
  'text field with a button': () => const OneTextField(
    labelText: 'A',
    trailing: OneFieldButton(
      icon: OneIcon(OneIcons.close),
      semanticLabel: 'Clear',
      onPressed: null,
    ),
  ),
  'password field': () => const OnePasswordField(labelText: 'A'),
  'number field': () =>
      OneNumberField(labelText: 'A', value: 2, onChanged: (_) {}),
  'select': () => OneSelect<String>(
    labelText: 'A',
    items: const [OneSelectItem(value: 'B', label: 'B')],
    value: 'B',
    onChanged: (_) {},
  ),
  'combobox': () => OneCombobox<String>(
    labelText: 'A',
    options: const ['B'],
    displayStringForOption: (words) => words,
    onSelected: (_) {},
  ),
  'tag input': () =>
      OneTagInput<String>(labelText: 'A', values: const [], onChanged: (_) {}),
  'date field': () => OneDateField(
    labelText: 'A',
    value: DateTime(2026, 6, 18),
    onChanged: (_) {},
  ),
  'time field': () => OneTimeField(
    labelText: 'A',
    value: const OneTimeOfDay(hour: 9, minute: 30),
    onChanged: (_) {},
  ),
  'date picker': () => OneDatePicker(
    labelText: 'A',
    value: DateTime(2026, 6, 18),
    firstDate: DateTime(2020),
    lastDate: DateTime(2030),
    onChanged: (_) {},
  ),
};

void main() {
  group('with a finger,', () {
    testFieldLine(
      loadFonts: oneLoadFonts,
      app: (child) => OneApp(home: child),
      fields: _fields,
      messageFields: _messageFields,
    );
    testFieldHeight(
      loadFonts: oneLoadFonts,
      app: (child) => OneApp(home: child),
      fields: {
        'text field': () => OneTextField(controller: _words('')),
        'text field with a sign': () =>
            OneTextField(controller: _words('Hall'), trailing: _sign),
        'text field with a button': () => OneTextField(
          controller: _words('Hall'),
          trailing: OneIconButton(
            icon: _sign,
            semanticLabel: 'Send',
            onPressed: () {},
          ),
        ),
        'message field': () =>
            OneTextField(controller: _words('Hall'), minLines: 1, maxLines: 6),
        'message field with a button': () => OneTextField(
          controller: _words('Hall'),
          minLines: 1,
          maxLines: 6,
          trailing: OneIconButton(
            icon: _sign,
            semanticLabel: 'Send',
            onPressed: () {},
          ),
        ),
        'password field': () => OnePasswordField(controller: _words('Hall')),
        'number field': () => OneNumberField(value: 2, onChanged: (_) {}),
        'date field': () =>
            OneDateField(value: DateTime(2026, 6, 18), onChanged: (_) {}),
        'date picker': () => OneDatePicker(
          value: DateTime(2026, 6, 18),
          onChanged: (_) {},
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
        'date range picker': () => OneDateRangePicker(
          value: null,
          onChanged: (_) {},
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
        'date and time field': () => OneDateTimePicker(
          value: DateTime(2026, 6, 18),
          onChanged: (_) {},
          firstDate: DateTime(2020),
          lastDate: DateTime(2030),
        ),
        'time field': () => OneTimeField(value: null, onChanged: (_) {}),
        'tag input': () =>
            OneTagInput<String>(values: const [], onChanged: (_) {}),
        'tag input with a tag': () =>
            OneTagInput<String>(values: const ['Hall'], onChanged: (_) {}),
        'combobox': () => OneCombobox<String>(
          options: const ['Hall'],
          onSelected: (_) {},
          displayStringForOption: (o) => o,
        ),
        'combobox with a value': () => OneCombobox<String>(
          options: const ['Hall'],
          value: 'Hall',
          onSelected: (_) {},
          displayStringForOption: (o) => o,
        ),
        'select': () => OneSelect<String>(
          items: [const OneSelectItem(value: 'Hall', label: 'Hall')],
          value: 'Hall',
          onChanged: (_) {},
        ),
        'text field with a field\'s button': () => OneTextField(
          controller: _words('Hall'),
          trailing: OneFieldButton(
            icon: _sign,
            semanticLabel: 'Send',
            onPressed: () {},
          ),
        ),
      },
    );
    // One UI draws its search bar in a height of its own.
    testFieldHeight(
      loadFonts: oneLoadFonts,
      app: (child) => OneApp(home: child),
      fields: {
        'search field': () => OneSearchField(controller: _words('')),
        'search field with words': () =>
            OneSearchField(controller: _words('Hall')),
      },
    );
  });

  group('with a mouse,', () {
    testFieldLine(
      loadFonts: oneLoadFonts,
      app: (child) => RawPlatformScope(
        platform: TargetPlatform.macOS,
        child: OneApp(home: child),
      ),
      fields: _fields,
      messageFields: _messageFields,
    );
  });

  testWidgets(
    'every field of one line is one height',
    (tester) async {
      final high = <String, double>{};
      for (final MapEntry(key: name, value: build) in _oneLine.entries) {
        await tester.pumpWidget(
          OneApp(
            home: Center(child: SizedBox(width: 320, child: build())),
          ),
        );
        high[name] = tester
            .getSize(
              find
                  .byWidgetPredicate(
                    (w) => '${w.runtimeType}'.startsWith('One') && w is! OneApp,
                  )
                  .first,
            )
            .height;
        await tester.pumpWidget(const SizedBox());
      }
      expect(high.values.toSet(), hasLength(1), reason: '$high');
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.macOS,
    }),
  );
}

TextEditingController _words(String text) {
  final words = TextEditingController(text: text);
  addTearDown(words.dispose);
  return words;
}

const Widget _sign = SizedBox.square(dimension: 16);
