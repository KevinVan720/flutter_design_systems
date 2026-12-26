import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core/ui_core.dart';

const double _keyboard = 336;
const Key _tall = ValueKey('tall');

void _window(WidgetTester tester, {double keyboard = 0}) {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(402, 874)
    ..viewInsets = FakeViewPadding(bottom: keyboard);
  addTearDown(tester.view.reset);
}

double _over(WidgetTester tester) =>
    tester.view.physicalSize.height - _keyboard;

void main() {
  testWidgets('what it holds stands over the keyboard, and is told of none', (
    tester,
  ) async {
    _window(tester);
    var told = -1.0;
    await tester.pumpWidget(
      MaterialApp(
        home: RawAboveKeyboard(
          child: Center(
            child: Builder(
              builder: (context) {
                told = MediaQuery.viewInsetsOf(context).bottom;
                return const SizedBox(
                  width: 200,
                  height: 100,
                  child: Text('A'),
                );
              },
            ),
          ),
        ),
      ),
    );
    final middle = tester.getCenter(find.byType(SizedBox).last);
    expect(middle.dy, 874 / 2);

    _window(tester, keyboard: _keyboard);
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.byType(SizedBox).last).dy, _over(tester) / 2);
    expect(told, 0);

    _window(tester);
    await tester.pumpAndSettle();
    expect(tester.getCenter(find.byType(SizedBox).last), middle);
  });

  testWidgets('a command palette stands over the keyboard', (tester) async {
    _window(tester, keyboard: _keyboard);
    late BuildContext page;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      ),
    );
    unawaited(
      showRawCommandPalette(
        context: page,
        palette: (run) => RawCommandPalette(
          commands: [
            for (var i = 0; i < 30; i++) RawCommand(label: 'Command $i'),
          ],
          onSelected: run,
          maxHeight: 700,
          fieldBuilder: (context, field) => TextField(
            controller: field.controller,
            focusNode: field.focusNode,
            onEditingComplete: field.submit,
          ),
          itemBuilder: (context, command, states) =>
              SizedBox(height: 40, child: Text(command.label)),
        ),
        surfaceBuilder: (context, palette) => Material(child: palette),
      ),
    );
    await tester.pumpAndSettle();
    final list = tester.getRect(find.byType(ListView));
    expect(list.bottom, lessThanOrEqualTo(_over(tester)));
    await tester.dragUntilVisible(
      find.text('Command 29'),
      find.byType(ListView),
      const Offset(0, -200),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Command 29')).bottom,
      lessThanOrEqualTo(_over(tester)),
    );
  });

  testWidgets('a popover whose button went behind the keyboard stands on it', (
    tester,
  ) async {
    _window(tester);
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: const Alignment(0, 0.9),
          child: RawPopover(
            anchorBuilder: (context, anchor) =>
                TextButton(onPressed: anchor.toggle, child: const Text('Open')),
            overlayBuilder: (context, info) => const Material(
              child: SizedBox(width: 200, height: 160, child: TextField()),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    _window(tester, keyboard: _keyboard);
    await tester.pumpAndSettle();
    final panel = tester.getRect(
      find
          .ancestor(of: find.byType(TextField), matching: find.byType(Material))
          .first,
    );
    expect(panel.height, 160);
    expect(panel.top, greaterThanOrEqualTo(0));
    expect(panel.bottom, lessThanOrEqualTo(_over(tester)));
  });

  testWidgets('a tall popover is no taller than the room over the keyboard', (
    tester,
  ) async {
    _window(tester);
    var most = Size.zero;
    await tester.pumpWidget(
      MaterialApp(
        home: Align(
          alignment: const Alignment(0, 0.9),
          child: RawPopover(
            anchorBuilder: (context, anchor) =>
                TextButton(onPressed: anchor.toggle, child: const Text('Open')),
            overlayBuilder: (context, info) {
              most = info.maxSize;
              return const Material(
                child: SizedBox(key: _tall, width: 200, height: 2000),
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    _window(tester, keyboard: _keyboard);
    await tester.pumpAndSettle();
    expect(most.height, lessThanOrEqualTo(_over(tester)));
    final panel = tester.getRect(find.byKey(_tall));
    expect(panel.top, greaterThanOrEqualTo(0));
    expect(panel.bottom, lessThanOrEqualTo(_over(tester)));
  });

  testWidgets('the list of a combobox in it stays over the keyboard', (
    tester,
  ) async {
    _window(tester, keyboard: _keyboard);
    await tester.pumpWidget(
      MaterialApp(
        home: RawAboveKeyboard(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Material(
              child: SizedBox(
                width: 300,
                child: RawCombobox<String>(
                  options: [for (var i = 0; i < 12; i++) 'Option $i'],
                  onSelected: (_) {},
                  fieldBuilder: (context, field) => TextField(
                    controller: field.controller,
                    focusNode: field.focusNode,
                    onEditingComplete: field.submit,
                  ),
                  optionBuilder: (context, option, states) =>
                      SizedBox(height: 40, child: Text(option)),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Option');
    await tester.pumpAndSettle();
    final field = tester.getRect(find.byType(TextField));
    final first = tester.getRect(find.text('Option 0'));
    expect(first.bottom, lessThanOrEqualTo(field.top));
  });
}
