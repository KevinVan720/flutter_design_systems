// Tab goes on from a search field: to the round button that closes it, which is
// there while the field is in use, and past it. The button went as the focus
// came to it, gave the focus back, and Tab never left the field.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

void main() {
  testWidgets('Tab goes from a search field to its round button and on, and '
      'the field is wide again after both', (tester) async {
    await tester.pumpWidget(
      GlassApp(
        home: Center(
          child: Column(
            children: [
              GlassButton(onPressed: () {}, child: const Text('Before')),
              GlassSearchField(hintText: 'Find a task', onClose: () {}),
              GlassButton(onPressed: () {}, child: const Text('After')),
            ],
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    double wide() => tester.getSize(find.byType(EditableText)).width;
    Future<bool> tabTo(Finder part) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pumpAndSettle();
      final at = FocusManager.instance.primaryFocus?.context;
      return at != null &&
          find
              .descendant(
                of: part,
                matching: find.byElementPredicate((it) => it == at),
              )
              .evaluate()
              .isNotEmpty;
    }

    final all = wide();
    expect(await tabTo(find.widgetWithText(GlassButton, 'Before')), isTrue);
    expect(await tabTo(find.byType(EditableText)), isTrue);
    expect(wide(), lessThan(all - 20));
    final close = find.descendant(
      of: find.byType(GlassSearchField),
      matching: find.byType(GlassButton),
    );
    expect(await tabTo(close), isTrue);
    expect(wide(), lessThan(all - 20));
    expect(await tabTo(find.widgetWithText(GlassButton, 'After')), isTrue);
    expect(wide(), all);
  });
}
